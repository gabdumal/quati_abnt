#!/usr/bin/env python3
"""Generate the prose-citation CSL variant from the canonical ABNT style.

``bibliography_style.csl`` is the source of truth. This script changes only
style metadata and the citation-specific name/layout settings required by
Typst's ``cite(form: "prose")``. The bibliography element is copied unchanged.

Usage:
    python3 scripts/gen_prose_csl.py                 # generate once
    python3 scripts/gen_prose_csl.py --check         # verify generated file
    python3 scripts/gen_prose_csl.py --watch         # regenerate on edits

XML is parsed with Expat. Edits are applied to the byte ranges of validated
CSL elements, preserving comments, whitespace, and formatting elsewhere.
"""

from __future__ import annotations

import argparse
import os
import sys
import tempfile
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable
from xml.parsers import expat
from xml.sax.saxutils import escape, quoteattr

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = ROOT / "src" / "bibliography" / "bibliography_style.csl"
DEFAULT_OUTPUT = ROOT / "src" / "bibliography" / "bibliography_style_prose.csl"
CSL_NS = "http://purl.org/net/xbiblio/csl"


class CslTransformError(ValueError):
    """Raised when the canonical CSL is invalid or has changed unexpectedly."""


@dataclass
class ElementSpan:
    """An XML element and its source byte ranges."""

    name: str
    namespace: str
    attributes: dict[str, str]
    start: int
    open_end: int
    content_start: int
    content_end: int
    end: int
    empty: bool = False
    children: list["ElementSpan"] = field(default_factory=list)


@dataclass(frozen=True)
class CommentSpan:
    start: int
    end: int
    text: str


@dataclass
class XmlDocument:
    source: bytes
    root: ElementSpan
    comments: list[CommentSpan]


@dataclass(frozen=True)
class Edit:
    start: int
    end: int
    replacement: bytes
    description: str


def _local_name(expanded_name: str) -> str:
    return expanded_name.rsplit("}", 1)[-1]


def _tag_end(source: bytes, start: int) -> int:
    """Return the byte offset just after an XML tag's closing `>`."""
    quote: int | None = None
    for index in range(start, len(source)):
        char = source[index]
        if quote is not None:
            if char == quote:
                quote = None
        elif char in (ord('"'), ord("'")):
            quote = char
        elif char == ord(">"):
            return index + 1
    raise CslTransformError(f"unterminated XML tag at byte offset {start}")


def _parse(source: str | bytes) -> XmlDocument:
    raw = source.encode("utf-8") if isinstance(source, str) else source
    parser = expat.ParserCreate(namespace_separator="}")
    parser.buffer_text = True

    stack: list[ElementSpan] = []
    comments: list[CommentSpan] = []
    root: ElementSpan | None = None

    def start_element(name: str, attributes: dict[str, str]) -> None:
        nonlocal root
        start = parser.CurrentByteIndex
        open_end = _tag_end(raw, start)
        opening = raw[start:open_end].rstrip()
        empty = opening.endswith(b"/>")
        namespace = name.rsplit("}", 1)[0] if "}" in name else ""
        if namespace != CSL_NS:
            raise CslTransformError(
                f"element <{_local_name(name)}> is outside the CSL namespace"
            )
        span = ElementSpan(
            name=_local_name(name),
            namespace=namespace,
            attributes=dict(attributes),
            start=start,
            open_end=open_end,
            content_start=open_end,
            content_end=open_end if empty else -1,
            end=open_end if empty else -1,
            empty=empty,
        )
        if stack:
            stack[-1].children.append(span)
        elif root is None:
            root = span
        else:
            raise CslTransformError("CSL XML must contain exactly one document element")
        stack.append(span)

    def end_element(name: str) -> None:
        if not stack:
            raise CslTransformError(f"unexpected closing XML element {name!r}")
        span = stack.pop()
        if span.name != _local_name(name):
            raise CslTransformError(f"mismatched XML element: expected </{span.name}>, found </{_local_name(name)}>")
        if span.empty:
            return
        end_start = parser.CurrentByteIndex
        span.content_end = end_start
        span.end = _tag_end(raw, end_start)

    def comment(text: str) -> None:
        start = parser.CurrentByteIndex
        end_marker = raw.find(b"-->", start)
        if end_marker < 0:
            raise CslTransformError(f"unterminated XML comment at byte offset {start}")
        comments.append(CommentSpan(start, end_marker + 3, text))

    parser.StartElementHandler = start_element
    parser.EndElementHandler = end_element
    parser.CommentHandler = comment
    parser.SetParamEntityParsing(expat.XML_PARAM_ENTITY_PARSING_NEVER)

    try:
        parser.Parse(raw, True)
    except CslTransformError:
        raise
    except expat.ExpatError as error:
        raise CslTransformError(f"cannot parse CSL as XML: {error}") from error

    if root is None or stack:
        raise CslTransformError("CSL XML has no complete document element")
    if root.name != "style":
        raise CslTransformError("source document root must be a CSL <style> element")
    # The parser expands namespaced element names. Every element in this style
    # must belong to CSL; the source declares the CSL namespace as default.
    root_opening = raw[root.start:root.open_end]
    namespace_bytes = CSL_NS.encode("ascii")
    if (
        b'xmlns="' + namespace_bytes + b'"' not in root_opening
        and b"xmlns='" + namespace_bytes + b"'" not in root_opening
    ):
        raise CslTransformError(
            "source document root must declare the CSL namespace as its default namespace"
        )
    return XmlDocument(raw, root, comments)


def _children(parent: ElementSpan, name: str | None = None) -> list[ElementSpan]:
    return [child for child in parent.children if name is None or child.name == name]


def _one(elements: Iterable[ElementSpan], description: str) -> ElementSpan:
    matches = list(elements)
    if len(matches) != 1:
        raise CslTransformError(
            f"expected exactly one {description}; found {len(matches)}. "
            "Update the generator deliberately if the canonical CSL structure changed."
        )
    return matches[0]


def _direct(parent: ElementSpan, name: str) -> ElementSpan:
    return _one(_children(parent, name), f"direct <{name}> child")


def _descendants(parent: ElementSpan, name: str) -> list[ElementSpan]:
    result: list[ElementSpan] = []
    for child in parent.children:
        if child.name == name:
            result.append(child)
        result.extend(_descendants(child, name))
    return result


def _all_elements(parent: ElementSpan) -> list[ElementSpan]:
    """Return every descendant element, in document order."""
    result: list[ElementSpan] = []
    for child in parent.children:
        result.append(child)
        result.extend(_all_elements(child))
    return result


def _style_parts(document: XmlDocument) -> tuple[ElementSpan, ElementSpan, ElementSpan]:
    info = _direct(document.root, "info")
    citation = _direct(document.root, "citation")
    bibliography = _direct(document.root, "bibliography")
    return info, citation, bibliography


def _element_text(document: XmlDocument, element: ElementSpan) -> str:
    from html import unescape

    return unescape(document.source[element.content_start:element.content_end].decode("utf-8")).strip()


def _macro(document: XmlDocument, name: str) -> ElementSpan:
    return _one(
        [item for item in _descendants(document.root, "macro") if item.attributes.get("name") == name],
        f"{name} macro",
    )


def _author_names(macro: ElementSpan, description: str) -> tuple[ElementSpan, ElementSpan]:
    names = _one(
        [item for item in _descendants(macro, "names") if item.attributes.get("variable") == "author"],
        f"author names in {description}",
    )
    name = _one(_children(names, "name"), f"name element in {description}")
    return names, name


def _validate_name_truncation(document: XmlDocument) -> None:
    """Allow et-al abbreviation only in citations; references must list everyone."""
    citation_macro = _macro(document, "names-citation")
    bibliography_macro = _macro(document, "names-bibliography")
    citation_names, citation_name = _author_names(citation_macro, "names-citation")
    bibliography_names, bibliography_name = _author_names(
        bibliography_macro, "names-bibliography"
    )

    if citation_name.attributes.get("et-al-min") != "4":
        raise CslTransformError(
            'names-citation must use et-al-min="4" so citations with four or more authors '
            "are abbreviated"
        )
    if citation_name.attributes.get("et-al-use-first") != "1":
        raise CslTransformError(
            'names-citation must use et-al-use-first="1" to retain only the first author'
        )
    if citation_name.attributes.get("delimiter-precedes-et-al") != "never":
        raise CslTransformError(
            'names-citation must use delimiter-precedes-et-al="never" for "Author et al."'
        )
    unexpected_et_al_attributes = {
        key for key in citation_name.attributes
        if key.startswith("et-al-") and key not in {"et-al-min", "et-al-use-first"}
    }
    if unexpected_et_al_attributes:
        raise CslTransformError(
            "names-citation must use only et-al-min and et-al-use-first; unexpected "
            + ", ".join(sorted(unexpected_et_al_attributes))
        )
    citation_et_al = _children(citation_names, "et-al")
    if len(citation_et_al) != 1 or citation_et_al[0].attributes.get("term", "et-al") != "et-al":
        raise CslTransformError(
            'names-citation must contain exactly one <et-al term="et-al" /> element'
        )

    if bibliography_name.attributes.get("et-al-min") or bibliography_name.attributes.get("et-al-use-first"):
        raise CslTransformError(
            "names-bibliography must list every author; citation et-al settings must not truncate references"
        )
    if _children(bibliography_names, "et-al"):
        raise CslTransformError(
            "names-bibliography must list every author and must not contain an <et-al> element"
        )

    # No abbreviation controls may appear outside the citation-name element.
    for element in [document.root, *_all_elements(document.root)]:
        for attribute in element.attributes:
            if attribute.startswith("et-al-") and element.start != citation_name.start:
                raise CslTransformError(
                    f"{attribute!r} is only permitted on the names-citation name element; "
                    "the reference list must retain all authors"
                )
    all_et_al = _descendants(document.root, "et-al")
    if len(all_et_al) != 1 or all_et_al[0].start != citation_et_al[0].start:
        raise CslTransformError(
            "<et-al> is only permitted inside names-citation; references must list all authors"
        )


def _validate_names_citation(document: XmlDocument) -> tuple[ElementSpan, ElementSpan]:
    macro = _macro(document, "names-citation")
    name = _one(_descendants(macro, "name"), "name element inside names-citation")
    parts = _descendants(name, "name-part")
    part_names = [part.attributes.get("name", "") for part in parts]
    if "family" not in part_names:
        raise CslTransformError("names-citation must include a family name part")
    if "given" not in part_names:
        raise CslTransformError("names-citation must retain given names for ABNT disambiguation")
    if name.attributes.get("initialize") != "true":
        raise CslTransformError('names-citation must use initialize="true" for disambiguation initials')
    if name.attributes.get("initialize-with") != ". ":
        raise CslTransformError('names-citation must use initialize-with=". "')
    return macro, name


def _validate_citation(document: XmlDocument, *, prose: bool) -> None:
    citation = _direct(document.root, "citation")
    if citation.attributes.get("disambiguate-add-givenname") != "true":
        raise CslTransformError('citation must enable disambiguate-add-givenname="true"')
    if citation.attributes.get("givenname-disambiguation-rule") != "by-cite":
        raise CslTransformError('citation must use givenname-disambiguation-rule="by-cite"')

    layout = _direct(citation, "layout")
    group = _direct(layout, "group")
    elements = _children(group)

    if prose:
        if len(elements) != 2 or elements[0].name != "text":
            raise CslTransformError("prose citation layout must contain author names followed by a date group")
        if elements[0].attributes.get("macro") != "names-citation":
            raise CslTransformError("prose citation layout must begin with names-citation")
        if "suffix" in elements[0].attributes:
            raise CslTransformError("prose names-citation element must not append a parenthetical delimiter")
        date_group = elements[1]
        if date_group.name != "group" or date_group.attributes.get("prefix") != "(" or date_group.attributes.get("suffix") != ")":
            raise CslTransformError("prose citation date group must be enclosed in parentheses")
        actual = _children(date_group)
        expected = (("text", "macro", "date-year"), ("text", "variable", "year-suffix"), ("text", "macro", "citation-locator"))
    else:
        actual = elements
        expected = (
            ("text", "macro", "names-citation"),
            ("text", "macro", "date-year"),
            ("text", "variable", "year-suffix"),
            ("text", "macro", "citation-locator"),
        )

    if len(actual) != len(expected):
        raise CslTransformError("citation layout must contain names, date, year suffix, and locator in the expected order")
    for element, (tag, attribute, value) in zip(actual, expected):
        if element.name != tag or element.attributes.get(attribute) != value:
            raise CslTransformError("citation layout contains an unexpected name/date/year/locator element")

    if not prose and actual[0].attributes.get("suffix") != ", ":
        raise CslTransformError("parenthetical names-citation must be followed by a comma and space")


def _validate(document: XmlDocument, *, prose: bool = False) -> None:
    info, _, _ = _style_parts(document)
    for element_name in ("title", "title-short", "id", "summary"):
        _direct(info, element_name)
    _one(
        [link for link in _children(info, "link") if link.attributes.get("rel") == "self"],
        "CSL self link",
    )
    _validate_name_truncation(document)
    _validate_names_citation(document)
    _validate_citation(document, prose=prose)


def _replace_text(document: XmlDocument, element: ElementSpan, value: str, description: str) -> Edit:
    return Edit(
        element.content_start,
        element.content_end,
        escape(value).encode("utf-8"),
        description,
    )


def _opening_tag(document: XmlDocument, element: ElementSpan, *, updates: dict[str, str] | None = None, remove: Iterable[str] = ()) -> Edit:
    attributes = dict(element.attributes)
    for key in remove:
        attributes.pop(key, None)
    if updates:
        attributes.update(updates)

    original = document.source[element.start:element.open_end]
    is_multiline = b"\n" in original or b"\r" in original
    is_empty = element.empty
    closing = " />" if is_empty else ">"
    if is_multiline:
        line_start = document.source.rfind(b"\n", 0, element.start) + 1
        indent_bytes = document.source[line_start:element.start]
        indent = indent_bytes.decode("utf-8") if not indent_bytes.strip() else ""
        attr_indent = indent + "    "
        body = "\n".join(f"{attr_indent}{key}={quoteattr(value)}" for key, value in attributes.items())
        rendered = f"<{element.name}\n{body}\n{indent}{closing}"
    else:
        body = " ".join(f"{key}={quoteattr(value)}" for key, value in attributes.items())
        rendered = f"<{element.name}{(' ' + body) if body else ''}{closing}"

    return Edit(element.start, element.open_end, rendered.encode("utf-8"), f"opening tag <{element.name}>")


def _rewrite_info(document: XmlDocument) -> list[Edit]:
    info = _direct(document.root, "info")
    title = _direct(info, "title")
    short_title = _direct(info, "title-short")
    style_id = _direct(info, "id")
    summary = _direct(info, "summary")
    self_link = _one(
        [link for link in _children(info, "link") if link.attributes.get("rel") == "self"],
        "CSL self link",
    )

    current_title = _element_text(document, title)
    if "— Prosa" in current_title or current_title.endswith("Prosa"):
        raise CslTransformError("the source already appears to be the generated prose style")
    current_id = _element_text(document, style_id)
    if not current_id:
        raise CslTransformError("the canonical CSL style id must not be empty")
    if current_id.endswith("-prose"):
        raise CslTransformError("the canonical CSL style id must not already end in '-prose'")

    prose_id = f"{current_id}-prose"
    locale_suffix = " (Português - Brasil)"
    title_base = current_title.removesuffix(locale_suffix)
    summary_text = (
        'Variante do estilo ABNT para citações em prosa. Use com cite(form: "prose") '
        "no Typst. A lista de referências e suas regras são idênticas às do estilo-base."
    )
    return [
        _replace_text(document, title, f"{title_base} — Prosa{locale_suffix}", "prose style title"),
        _replace_text(document, short_title, "ABNT Prosa", "prose style short title"),
        _replace_text(document, style_id, prose_id, "prose style id"),
        _replace_text(document, summary, summary_text, "prose style summary"),
        _opening_tag(document, self_link, updates={"href": prose_id}),
    ]


def _rewrite_names_macro(document: XmlDocument) -> list[Edit]:
    _, name = _validate_names_citation(document)
    return [
        _opening_tag(
            document,
            name,
            updates={
                "form": "short",
                "name-as-sort-order": "all",
                "sort-separator": ", ",
                "initialize": "true",
                "initialize-with": ". ",
                "delimiter": ", ",
                "delimiter-precedes-last": "never",
                "and": "text",
            },
        )
    ]


def _rewrite_citation(document: XmlDocument) -> list[Edit]:
    citation = _direct(document.root, "citation")
    layout = _direct(citation, "layout")
    group = _direct(layout, "group")
    elements = _children(group)
    if len(elements) != 4:
        raise CslTransformError(f"expected four citation-layout elements before transformation; found {len(elements)}")
    names, date_year, year_suffix, locator = elements

    expected = (
        ("text", "macro", "names-citation"),
        ("text", "macro", "date-year"),
        ("text", "variable", "year-suffix"),
        ("text", "macro", "citation-locator"),
    )
    for element, (tag, attribute, value) in zip(elements, expected):
        if element.name != tag or element.attributes.get(attribute) != value:
            raise CslTransformError("cannot transform citation layout: unexpected child element or order")

    # Preserve the exact indentation used by the existing citation group.
    leading = document.source[group.content_start:names.start]
    trailing = document.source[elements[-1].end:group.content_end]
    if leading.strip() or trailing.strip():
        raise CslTransformError("citation layout formatting whitespace is not in the expected form")
    if not leading or not trailing:
        raise CslTransformError("citation layout must use whitespace between child elements")
    inner_indent = leading
    outer_indent = trailing
    deeper_indent = inner_indent + b"    "

    names_open = _opening_tag(document, names, remove=("suffix",)).replacement
    date_year_raw = document.source[date_year.start:date_year.end]
    year_suffix_raw = document.source[year_suffix.start:year_suffix.end]
    locator_raw = document.source[locator.start:locator.end]
    inner = (
        inner_indent
        + names_open
        + inner_indent
        + b'<group prefix="(" suffix=")">'
        + deeper_indent
        + date_year_raw
        + deeper_indent
        + year_suffix_raw
        + deeper_indent
        + locator_raw
        + inner_indent
        + b"</group>"
        + outer_indent
    )

    return [
        _opening_tag(document, layout, updates={"prefix": "", "suffix": ""}),
        Edit(group.content_start, group.content_end, inner, "prose citation layout"),
    ]


def _rewrite_comments(document: XmlDocument) -> list[Edit]:
    edits: list[Edit] = []
    for comment in document.comments:
        text = comment.text
        updated = text.replace(
            "Estilo CSL — ABNT",
            "Estilo CSL — ABNT (variante para citações em prosa)",
            1,
        )
        updated = updated.replace(
            'Para citações em prosa ("Silva, Souza e Oliveira (2023)"), use o arquivo\n'
            '    bibliography_style_prose.csl em conjunto com cite(form: "prose") no Typst.',
            "Para citações parentéticas, use bibliography_style.csl no Typst.",
        )
        updated = updated.replace(
            "CITAÇÃO PARENTÉTICA — NBR 10520:2023.",
            "CITAÇÃO EM PROSA — NBR 10520:2023.",
        )
        if updated != text:
            replacement = f"<!--{updated}-->".encode("utf-8")
            edits.append(Edit(comment.start, comment.end, replacement, "CSL documentation comment"))
    return edits


def _apply_edits(source: bytes, edits: list[Edit]) -> bytes:
    ordered = sorted(edits, key=lambda edit: (edit.start, edit.end), reverse=True)
    previous_start = len(source) + 1
    result = source
    for edit in ordered:
        if edit.end > previous_start:
            raise CslTransformError(f"overlapping source edits detected near {edit.description}")
        if edit.start < 0 or edit.end < edit.start or edit.end > len(source):
            raise CslTransformError(f"invalid source range for {edit.description}")
        result = result[:edit.start] + edit.replacement + result[edit.end:]
        previous_start = edit.start
    return result


def transform(source: str) -> str:
    """Return a deterministic prose-citation CSL document from canonical CSL."""
    document = _parse(source)
    _validate(document)
    _, _, bibliography = _style_parts(document)
    original_bibliography = document.source[bibliography.start:bibliography.end]

    edits = _rewrite_info(document)
    edits.extend(_rewrite_names_macro(document))
    edits.extend(_rewrite_citation(document))
    edits.extend(_rewrite_comments(document))
    transformed_bytes = _apply_edits(document.source, edits)

    generated_document = _parse(transformed_bytes)
    _validate(generated_document, prose=True)
    _, _, generated_bibliography = _style_parts(generated_document)
    generated_bibliography_raw = generated_document.source[generated_bibliography.start:generated_bibliography.end]
    if generated_bibliography_raw != original_bibliography:
        raise CslTransformError("the generated prose style changed the bibliography section")

    return transformed_bytes.decode("utf-8").rstrip() + "\n"


def _atomic_write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary_path: Path | None = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            newline="\n",
            prefix=f".{path.name}.",
            suffix=".tmp",
            dir=path.parent,
            delete=False,
        ) as temporary:
            temporary.write(content)
            temporary.flush()
            os.fsync(temporary.fileno())
            temporary_path = Path(temporary.name)
        os.replace(temporary_path, path)
    finally:
        if temporary_path is not None:
            temporary_path.unlink(missing_ok=True)


def generate(source_path: Path, output_path: Path) -> str:
    """Generate output atomically from the canonical CSL file."""
    source_path = source_path.resolve()
    output_path = output_path.resolve()
    if source_path == output_path:
        raise CslTransformError("source and output paths must be different")
    try:
        source = source_path.read_text(encoding="utf-8")
    except OSError as error:
        raise CslTransformError(f"cannot read source CSL {source_path}: {error}") from error
    generated = transform(source)
    try:
        current = output_path.read_text(encoding="utf-8")
    except FileNotFoundError:
        current = None
    except OSError as error:
        raise CslTransformError(f"cannot read generated CSL {output_path}: {error}") from error
    if current != generated:
        _atomic_write(output_path, generated)
    return generated


def check(source_path: Path, output_path: Path) -> bool:
    """Return whether output exactly matches the current canonical source."""
    try:
        source = source_path.read_text(encoding="utf-8")
    except OSError as error:
        raise CslTransformError(f"cannot read source CSL {source_path}: {error}") from error
    expected = transform(source)
    try:
        actual = output_path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return False
    except OSError as error:
        raise CslTransformError(f"cannot read generated CSL {output_path}: {error}") from error
    return actual == expected


def _watch(source_path: Path, output_path: Path, interval: float) -> int:
    last_signature: tuple[int, int] | None = None
    print(f"Watching {source_path} (output: {output_path}; interval: {interval:g}s).", flush=True)
    try:
        while True:
            try:
                stat = source_path.stat()
                signature = (stat.st_mtime_ns, stat.st_size)
            except OSError as error:
                signature = None
                if last_signature is not None:
                    print(f"Source unavailable: {error}", file=sys.stderr, flush=True)

            if signature is not None and signature != last_signature:
                try:
                    generate(source_path, output_path)
                    print(f"Generated {output_path}.", flush=True)
                    last_signature = signature
                except (OSError, CslTransformError) as error:
                    print(f"Generation failed: {error}", file=sys.stderr, flush=True)
                    last_signature = signature
            elif signature is None:
                last_signature = None

            time.sleep(interval)
    except KeyboardInterrupt:
        print("Stopped watching.", flush=True)
        return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE, help="canonical CSL source")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="generated prose CSL path")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--check", action="store_true", help="fail if the generated file is stale")
    modes.add_argument("--watch", action="store_true", help="watch the source and regenerate on changes")
    parser.add_argument("--interval", type=float, default=1.0, help="watch polling interval in seconds")
    args = parser.parse_args(argv)

    if args.interval <= 0:
        parser.error("--interval must be greater than zero")

    try:
        if args.watch:
            return _watch(args.source, args.output, args.interval)
        if args.check:
            if not check(args.source, args.output):
                print(
                    f"{args.output} is missing or out of date; run "
                    "python3 scripts/gen_prose_csl.py to regenerate it.",
                    file=sys.stderr,
                )
                return 1
            print(f"Generated prose CSL is up to date: {args.output}")
            return 0

        generate(args.source, args.output)
        print(f"Generated {args.output}")
        return 0
    except (OSError, CslTransformError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
