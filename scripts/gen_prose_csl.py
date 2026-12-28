#!/usr/bin/env python3
"""Generate the prose-citation style from the canonical author-date CSL."""

from __future__ import annotations

import argparse
import copy
import sys
import tempfile
import time
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SOURCE = ROOT / "src" / "bibliography" / "bibliography_style.csl"
DEFAULT_OUTPUT = ROOT / "src" / "bibliography" / "bibliography_style_prose.csl"
CSL_NS = "http://purl.org/net/xbiblio/csl"
CSL = f"{{{CSL_NS}}}"
ET.register_namespace("", CSL_NS)


class CslStyleError(ValueError):
    """Raised when the canonical CSL no longer matches the generator contract."""


def _children(element: ET.Element, name: str | None = None) -> list[ET.Element]:
    return [
        child for child in list(element)
        if isinstance(child.tag, str)
        and (name is None or child.tag == CSL + name)
    ]


def _one(elements: list[ET.Element], description: str) -> ET.Element:
    if len(elements) != 1:
        raise CslStyleError(
            f"expected exactly one {description}; found {len(elements)}"
        )
    return elements[0]


def _direct(parent: ET.Element, name: str) -> ET.Element:
    return _one(_children(parent, name), f"direct <{name}> child")


def _descendants(parent: ET.Element, name: str) -> list[ET.Element]:
    return [element for element in parent.iter(CSL + name)]


def _parse(source: str | bytes) -> ET.Element:
    try:
        root = ET.fromstring(source)
    except ET.ParseError as error:
        raise CslStyleError(f"cannot parse CSL XML: {error}") from error
    if root.tag != CSL + "style":
        raise CslStyleError("CSL document root must be <style> in the CSL namespace")
    return root


def _validate(root: ET.Element, *, prose: bool = False) -> None:
    info = _direct(root, "info")
    citation = _direct(root, "citation")
    bibliography = _direct(root, "bibliography")
    for name in ("title", "title-short", "id", "summary", "updated"):
        _direct(info, name)
    _one(
        [link for link in _children(info, "link") if link.get("rel") == "self"],
        "CSL self link",
    )

    citation_layout = _direct(citation, "layout")
    outer_group = _direct(citation_layout, "group")
    group_children = _children(outer_group)
    if prose:
        if citation_layout.get("prefix") or citation_layout.get("suffix"):
            raise CslStyleError("prose citation layout must not wrap the whole citation in parentheses")
        if len(group_children) != 2 or group_children[0].tag != CSL + "names":
            raise CslStyleError("prose layout must contain author names followed by a date group")
        names = group_children[0]
        date_group = group_children[1]
        if date_group.tag != CSL + "group":
            raise CslStyleError("prose date group must be a CSL group")
        if date_group.get("prefix") is not None or date_group.get("suffix") is not None:
            raise CslStyleError(
                "prose date group must not add parentheses; Typst/Hayagriva's prose form supplies them"
            )
        if len(_children(date_group)) != 2:
            raise CslStyleError("prose date group must contain year and locator groups")
        if names.get("variable") != "author":
            raise CslStyleError("prose citation must start with author names")
        if outer_group.get("delimiter") != " ":
            raise CslStyleError("prose author/title and date must be separated by one space")
        citation_name = _one(_descendants(names, "name"), "prose citation name")
        if citation_name.get("and") != "text" or citation_name.get("delimiter") != ", ":
            raise CslStyleError("prose names must use comma delimiters and the textual conjunction")
    else:
        if citation_layout.get("prefix") != "(" or citation_layout.get("suffix") != ")":
            raise CslStyleError("parenthetical citation layout must use surrounding parentheses")
        if len(group_children) != 3:
            raise CslStyleError("parenthetical layout must contain names, year, and locator groups")
        names, year_group, locator_group = group_children
        if names.tag != CSL + "names" or names.get("variable") != "author":
            raise CslStyleError("parenthetical layout must begin with author names")
        if year_group.tag != CSL + "group" or locator_group.tag != CSL + "group":
            raise CslStyleError("parenthetical layout must group year and locator separately")
        citation_name = _one(_descendants(names, "name"), "citation name")
        if citation_name.get("and") is not None or citation_name.get("delimiter") != "; ":
            raise CslStyleError(
                "parenthetical names must use semicolon delimiters; omit the unsupported "
                'and="none" value (CSL applies the delimiter when "and" is omitted)'
            )

    # CSL 1.0.2 permits only "text" and "symbol" for the name-level
    # `and` option. There is no `and="none"` value: omit the attribute when
    # the configured delimiter should separate every name.
    for name_element in _descendants(root, "name"):
        and_value = name_element.get("and")
        if and_value not in (None, "text", "symbol"):
            raise CslStyleError(
                f"unsupported name and={and_value!r}; CSL permits only 'text' or "
                "'symbol'. Omit the attribute to use the name delimiter throughout."
            )

    if citation_name.get("form") != "short":
        raise CslStyleError('citation name must use form="short"')
    if citation_name.get("initialize") != "true" or citation_name.get("initialize-with") != ". ":
        raise CslStyleError("citation names must retain initials for given-name disambiguation")
    if citation_name.get("et-al-min") != "4" or citation_name.get("et-al-use-first") != "1":
        raise CslStyleError("citation names must use first-author plus et al. for four or more authors")
    if citation_name.get("delimiter-precedes-et-al") != "never":
        raise CslStyleError('citation names must use delimiter-precedes-et-al="never"')
    et_al = _one(_descendants(names, "et-al"), "citation et-al term")
    if et_al.get("font-style") != "italic":
        raise CslStyleError("the citation et-al term must be italicized")

    if citation.get("disambiguate-add-givenname") != "true":
        raise CslStyleError('citation must enable disambiguate-add-givenname="true"')
    if citation.get("givenname-disambiguation-rule") != "by-cite":
        raise CslStyleError('citation must use givenname-disambiguation-rule="by-cite"')
    if citation.get("disambiguate-add-year-suffix") != "true":
        raise CslStyleError('citation must enable disambiguate-add-year-suffix="true"')
    if citation.get("collapse") != "year":
        raise CslStyleError('citation must use collapse="year" for grouped works by the same author')

    for names_element in _descendants(bibliography, "names"):
        if names_element.get("variable") == "author":
            for name in _descendants(names_element, "name"):
                if name.get("and") is not None:
                    raise CslStyleError(
                        "bibliography author names must omit the 'and' option so the "
                        "semicolon delimiter separates every author"
                    )
                if any(key.startswith("et-al-") for key in name.attrib):
                    raise CslStyleError("bibliography names must never truncate the author list")
            et_al = _one(
                _descendants(names_element, "et-al"),
                "bibliography et-al formatting term",
            )
            if et_al.get("font-style") != "italic":
                raise CslStyleError("bibliography et-al term must be italicized")


def _serialize(root: ET.Element) -> str:
    ET.indent(root, space="    ")
    return ET.tostring(root, encoding="unicode", xml_declaration=True) + "\n"


def transform(source: str) -> str:
    root = _parse(source)
    _validate(root)
    prose = copy.deepcopy(root)

    info = _direct(prose, "info")
    title = _direct(info, "title")
    short_title = _direct(info, "title-short")
    style_id = _direct(info, "id")
    summary = _direct(info, "summary")
    self_link = _one(
        [link for link in _children(info, "link") if link.get("rel") == "self"],
        "CSL self link",
    )

    source_title = title.text or ""
    source_id = style_id.text or ""
    if "— Prosa" in source_title or source_id.endswith("-prose"):
        raise CslStyleError("the input already appears to be a generated prose style")
    if not source_id:
        raise CslStyleError("canonical style id must not be empty")

    title.text = source_title + " — Prosa"
    short_title.text = "ABNT Prosa"
    style_id.text = source_id + "-prose"
    summary.text = (
        'Variante para citações em prosa da ABNT NBR 10520:2023. '
        'Use com cite(form: "prose") no Typst. A lista de referências '
        'é idêntica à do estilo canônico.'
    )
    self_link.set("href", source_id + "-prose")

    citation = _direct(prose, "citation")
    layout = _direct(citation, "layout")
    outer_group = _direct(layout, "group")
    names, year_group, locator_group = _children(outer_group)
    name = _one(_descendants(names, "name"), "citation name")

    layout.attrib.pop("prefix", None)
    layout.attrib.pop("suffix", None)
    outer_group.set("delimiter", " ")
    name.set("and", "text")
    name.set("delimiter", ", ")
    name.set("delimiter-precedes-last", "never")

    # Typst/Hayagriva's cite(form: "prose") wraps the date and locator in
    # parentheses itself. Adding CSL affixes here produces "Author ((2023)".
    date_group = ET.Element(CSL + "group", {"delimiter": ", "})
    outer_group.remove(year_group)
    outer_group.remove(locator_group)
    date_group.extend((year_group, locator_group))
    outer_group.append(date_group)

    _validate(prose, prose=True)
    return _serialize(prose)


def check(source_path: Path = DEFAULT_SOURCE, output_path: Path = DEFAULT_OUTPUT) -> bool:
    expected = transform(source_path.read_text(encoding="utf-8"))
    return output_path.exists() and output_path.read_text(encoding="utf-8") == expected


def write(source_path: Path = DEFAULT_SOURCE, output_path: Path = DEFAULT_OUTPUT) -> None:
    generated = transform(source_path.read_text(encoding="utf-8"))
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        "w", encoding="utf-8", dir=output_path.parent, delete=False
    ) as temporary:
        temporary.write(generated)
        temporary_path = Path(temporary.name)
    temporary_path.replace(output_path)


def watch(source_path: Path, output_path: Path, interval: float) -> None:
    previous: tuple[int, int] | None = None
    while True:
        stat = source_path.stat()
        current = (stat.st_mtime_ns, stat.st_size)
        if current != previous:
            try:
                write(source_path, output_path)
                print(f"Generated {output_path}")
            except (OSError, CslStyleError) as error:
                print(f"Generation failed: {error}", file=sys.stderr)
            previous = current
        time.sleep(interval)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--check", action="store_true", help="fail if the generated file is stale")
    parser.add_argument("--watch", action="store_true", help="regenerate when the source file changes")
    parser.add_argument("--interval", type=float, default=0.5, help="watch polling interval in seconds")
    args = parser.parse_args()

    try:
        if args.watch:
            watch(args.source, args.output, args.interval)
            return 0
        if args.check:
            if not check(args.source, args.output):
                print(f"Generated CSL is stale: {args.output}", file=sys.stderr)
                return 1
            print(f"Generated CSL is current: {args.output}")
            return 0
        write(args.source, args.output)
        print(f"Generated {args.output}")
        return 0
    except (OSError, CslStyleError) as error:
        print(f"CSL generation failed: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
