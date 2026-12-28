#!/usr/bin/env python3
"""Compile the quati-abnt local validation suite with a pinned Typst toolchain."""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Sequence

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "tooling" / "toolchain.json"


class TestFailure(RuntimeError):
    pass


def run(command: Sequence[object], *, capture: bool = False) -> subprocess.CompletedProcess[str]:
    printable = " ".join(str(part) for part in command)
    print(f"\n$ {printable}", flush=True)
    try:
        return subprocess.run(
            [str(part) for part in command],
            cwd=ROOT,
            check=True,
            text=True,
            stdout=subprocess.PIPE if capture else None,
            stderr=subprocess.STDOUT if capture else None,
        )
    except FileNotFoundError as error:
        raise TestFailure(f"required command not found: {command[0]}") from error
    except subprocess.CalledProcessError as error:
        details = error.stdout or ""
        raise TestFailure(
            f"command failed with exit status {error.returncode}: {printable}\n{details}"
        ) from error


def load_manifest() -> dict:
    try:
        return json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise TestFailure(f"cannot read tooling/toolchain.json: {error}") from error


def verify_python(manifest: dict) -> None:
    required = tuple(int(part) for part in manifest["python_minimum"].split("."))
    if sys.version_info[: len(required)] < required:
        required_text = ".".join(str(part) for part in required)
        raise TestFailure(f"Python {required_text} or newer is required; found {sys.version.split()[0]}")


def verify_typst(manifest: dict) -> str:
    result = run(("typst", "--version"), capture=True)
    output = (result.stdout or "").strip()
    match = re.search(r"\b(\d+\.\d+\.\d+)\b", output)
    expected = manifest["typst_version"]
    if not match:
        raise TestFailure(f"could not parse Typst version from: {output!r}")
    actual = match.group(1)
    if actual != expected:
        raise TestFailure(
            f"Typst {expected} is required by tooling/toolchain.json; found {actual}. "
            "Install the pinned release before running the validation suite."
        )
    print(f"Using pinned Typst compiler {actual}.")
    return actual


def verify_fonts(manifest: dict) -> list[str]:
    result = run(("typst", "fonts"), capture=True)
    available = (result.stdout or "").casefold()
    required = manifest["fonts"].get("required_system", [])
    missing = [family for family in required if family.casefold() not in available]
    if missing:
        hint = (
            "Install the missing open fonts using your operating system's package manager, "
            "or make them visible to Typst through TYPST_FONT_PATHS."
        )
        raise TestFailure(f"Required project fonts were not found: {', '.join(missing)}. {hint}")
    print(f"Found all required system font families: {', '.join(required)}.")
    return list(required)


def stage_local_package(package_path: Path, package_version: str) -> None:
    package_root = package_path / "preview" / "quati-abnt" / package_version
    package_root.mkdir(parents=True, exist_ok=True)
    for name in ("src", "template"):
        shutil.copytree(ROOT / name, package_root / name, dirs_exist_ok=True)
    for name in ("typst.toml", "README.md", "LICENSE", "thumbnail.png"):
        source = ROOT / name
        if source.exists():
            shutil.copy2(source, package_root / name)


def compile_fixture(
    typst: str,
    package_path: Path,
    source: Path,
    output: Path,
    creation_timestamp: int,
) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    run(
        (
            typst,
            "compile",
            "--package-path",
            package_path,
            "--creation-timestamp",
            str(creation_timestamp),
            source,
            output,
        )
    )
    if not output.is_file() or output.stat().st_size == 0:
        raise TestFailure(f"Typst completed without producing a non-empty PDF: {output}")
    try:
        display_path = output.relative_to(ROOT)
    except ValueError:
        display_path = output
    print(f"Created {display_path} ({output.stat().st_size:,} bytes).")



def verify_editorial_notes_contract() -> None:
    """Keep editorial-note configuration local and contextual typography inherited."""
    source = (ROOT / "src" / "editorial_notes" / "main.typ").read_text(encoding="utf-8")
    match = re.search(
        r"#let\s+validate_note_prefixes\s*\(.*?\)\s*=\s*\{(.*?)\n\}",
        source,
        re.S,
    )
    if not match:
        raise TestFailure("could not find the validate_note_prefixes implementation")
    body = match.group(1)
    if "state(" in source:
        raise TestFailure("editorial notes must not use state to transport module configuration")
    if "common/style.typ" in source or "font_size" in source or "simple_spacing" in source:
        raise TestFailure("editorial notes must inherit typography other than the optional font-family override")
    if "set par(" in source:
        raise TestFailure("editorial notes must inherit paragraph defaults from their surrounding context")
    note_renderer = re.search(
        r"#let\s+block_of_note\s*\(.*?\n\s*\)\s*=\s*\{(.*?)\n\}\n\n\n// ## Configuration",
        source,
        re.S,
    )
    if not note_renderer:
        raise TestFailure("could not find the block_of_note content scope")
    if not re.search(
        r"^\s*set\s+text\(font:\s*font_family\)\s+if\s+font_family\s*!=\s*none\s*$",
        note_renderer.group(1),
        re.M,
    ):
        raise TestFailure(
            "font_family must use a set-if rule in the same content scope as the note body"
        )
    if re.search(
        r"if\s+font_family\s*!=\s*none\s*\{\s*set\s+text\(font:\s*font_family\)",
        note_renderer.group(1),
        re.S,
    ):
        raise TestFailure("font_family must not be scoped to an empty conditional branch")
    if "options:" in source or "validate_options" in source:
        raise TestFailure("editorial-notes configure must accept direct named parameters, not an options dictionary")
    configure_signature = re.search(r"#let\s+configure\s*\((.*?)\)\s*=", source, re.S)
    if not configure_signature or not re.search(r"font_family\s*:\s*none", configure_signature.group(1)) or not re.search(r"display\s*:\s*true", configure_signature.group(1)):
        raise TestFailure("configure must expose font_family and display as direct parameters")
    if "default_components" in source:
        raise TestFailure("editorial-notes must not create implicit default constructors")
    public_module = (ROOT / "src" / "editorial_notes" / "lib.typ").read_text(encoding="utf-8")
    if not re.search(r'#import\s+"main\.typ":\s*configure\s*$', public_module.strip()):
        raise TestFailure("the public editorial_notes namespace must export only configure")
    if "if prefixes == none { return none }" not in body:
        raise TestFailure("validate_note_prefixes must return `none` when prefixes are omitted")
    if not re.search(r"\n\s*none\s*$", body):
        raise TestFailure("validate_note_prefixes must return `none` after validating a prefix array")
    if re.search(r"\n\s*prefixes\s*$", body):
        raise TestFailure(
            "validate_note_prefixes must not return the validated array; standalone validator calls "
            "would join it with the component's content result"
        )

    # Every call is a standalone assertion. If this validator returned an array, Typst would
    # attempt to join that array with the content returned by the note component.
    calls = len(re.findall(r"validate_note_prefixes\(", source)) - 1
    if calls < 2:
        raise TestFailure("expected note-prefix validation in editorial_note and create_status_note")
    print("Editorial-note validation is assertion-only; configuration is state-free, font-family overrides scope over note content, and other typography is inherited.")


def verify_links_contract() -> None:
    """Keep links configure-only and expose a document transformation, not a template API."""
    source = (ROOT / "src" / "links" / "main.typ").read_text(encoding="utf-8")
    public_module = (ROOT / "src" / "links" / "lib.typ").read_text(encoding="utf-8")
    if not re.search(r"#let\s+configure\s*\(\s*color_of_links:\s*none,?\s*\)\s*=\s*\{", source):
        raise TestFailure("links.configure must expose color_of_links as a direct optional named parameter")
    if "doc => {" not in source:
        raise TestFailure("links.configure must return a document transformation function")
    for element in ("link", "cite", "ref", "footnote"):
        if not re.search(rf"show\s+{element}:", source):
            raise TestFailure(f"links.configure must preserve formatting support for {element} elements")
    if "#let template" in source or "template" in public_module:
        raise TestFailure("the public links module must not expose a separate template API")
    if not re.search(r'#import\s+"main\.typ":\s*configure\s*$', public_module.strip()):
        raise TestFailure("the public links namespace must export only configure")
    if "color_of_links: oklch" in source:
        raise TestFailure("links must inherit the surrounding text color by default")
    root_module = (ROOT / "src" / "lib.typ").read_text(encoding="utf-8")
    if '#import "links/lib.typ" as links' not in root_module or '"link/lib.typ"' in root_module:
        raise TestFailure("the package root must export the renamed `links` namespace")
    for profile in ("template/article/main.typ", "template/academic_work/main.typ"):
        profile_source = (ROOT / profile).read_text(encoding="utf-8")
        if "quati-abnt.links.configure()" not in profile_source:
            raise TestFailure(f"{profile} must initialize links through the public configure function")
        if "quati-abnt.link." in profile_source:
            raise TestFailure(f"{profile} contains an obsolete singular link namespace")
    print("Links module exports only configure, returns a show-rule transformation, and leaves color unchanged by default.")


def verify_dictionary_membership_contract() -> None:
    """Reject Dictionary.has usage; Typst dictionaries use the `in` operator."""
    allowed_content_checks = {
        'if value.has("children") {',
        '} else if value.has("text") {',
        '} else if value.has("body") {',
    }
    violations: list[str] = []
    for source_path in sorted((ROOT / "src").rglob("*.typ")):
        for line_number, line in enumerate(source_path.read_text(encoding="utf-8").splitlines(), 1):
            if ".has(" in line and line.strip() not in allowed_content_checks:
                violations.append(f"{source_path.relative_to(ROOT)}:{line_number}: {line.strip()}")
    if violations:
        details = "\n".join(violations)
        raise TestFailure(
            "Typst dictionaries do not provide a `.has()` method; use `\"key\" in dictionary` instead. "
            "The only permitted `.has()` calls inspect content fields.\n" + details
        )
    print("Dictionary membership checks use Typst's `in` operator.")


def verify_document_metadata_validator_contract() -> None:
    """Ensure metadata validation is assertion-only and does not leak a dictionary into content."""
    source = (ROOT / "src" / "common" / "components" / "document_metadata.typ").read_text(encoding="utf-8")
    match = re.search(
        r"#let\s+validate_document_metadata\s*\(.*?\)\s*=\s*\{(.*?)\n\}\n\n#let\s+get_abstract_for_language",
        source,
        re.S,
    )
    if not match:
        raise TestFailure("could not find the validate_document_metadata implementation")
    body = match.group(1)
    if not re.search(r"\n\s*none\s*$", body):
        raise TestFailure("validate_document_metadata must return `none` after validation")
    if re.search(r"\n\s*document_metadata\s*$", body):
        raise TestFailure(
            "validate_document_metadata must not return its input dictionary; standalone calls "
            "would join it with subsequent state-update or document content"
        )
    print("Document metadata validation is assertion-only and cannot leak dictionaries into document content.")


def verify_metadata_title_contract() -> None:
    """Check canonical metadata and the single language-aware visible title renderer."""
    common_template = (ROOT / "src" / "common" / "template.typ").read_text(encoding="utf-8")
    article_opening = (ROOT / "src" / "article" / "components" / "opening.typ").read_text(encoding="utf-8")
    academic_title_page = (
        ROOT / "src" / "academic_work" / "pages" / "pre_textual" / "title_page.typ"
    ).read_text(encoding="utf-8")
    article_profile = (ROOT / "src" / "article" / "template.typ").read_text(encoding="utf-8")
    academic_profile = (ROOT / "src" / "academic_work" / "template.typ").read_text(encoding="utf-8")

    canonical_set = "set document(title: get_title_content(title_language_metadata: document_metadata.main_language))"
    if common_template.count(canonical_set) != 1:
        raise TestFailure("the common template must set the canonical document title exactly once")
    if "document_metadata.main_language.language" not in common_template:
        raise TestFailure("the document's base language must come from document_metadata.main_language")
    metadata_source = (ROOT / "src" / "common" / "components" / "document_metadata.typ").read_text(encoding="utf-8")
    if '("language", "document_title", "abstract")' not in metadata_source:
        raise TestFailure("each language bundle must contain language, document_title, and abstract")
    if '"main_language", "foreign_languages"' not in metadata_source:
        raise TestFailure("document_metadata must expose only main_language and foreign_languages")
    if "let canonical = lower(language_tag)" not in metadata_source:
        raise TestFailure("canonical language tags must lowercase the complete tag, including its region")

    for label, source in (("article opening", article_opening), ("academic-work title page", academic_title_page)):
        if "#title()" in source:
            raise TestFailure(f"{label} must render visible titles through the shared print_title function")
        if "set document(" in source:
            raise TestFailure(f"{label} must not set or overwrite document metadata")
        required_title_calls = (
            "title_language_metadata: document_metadata.main_language",
            "title_language_metadata: foreign_language",
            "main_language: document_metadata.main_language",
        )
        for fragment in required_title_calls:
            if fragment not in source:
                raise TestFailure(f"{label} must pass `{fragment}` to the shared title renderer")
        if "document_metadata.foreign_languages" not in source:
            raise TestFailure(f"{label} must render titles from foreign-language bundles")
        if "print_title_entry" in source:
            raise TestFailure(f"{label} must not use a separate foreign-title renderer")

    for label, source in (("article profile", article_profile), ("academic-work profile", academic_profile)):
        if "show heading.where(level:" in source:
            raise TestFailure(f"{label} must not define profile-specific Seção/Subseção semantics")

    if "show heading.where(level:" not in common_template:
        raise TestFailure("the common template must own the shared Seção/Subseção heading semantics")
    print("Canonical document title metadata, unified main/foreign title rendering, and shared heading contracts passed.")


def verify_pdf_navigation_contract() -> None:
    """Protect PDF bookmarks and the shared supplementary-material layout."""
    cover = (ROOT / "src" / "academic_work" / "pages" / "external" / "cover.typ").read_text(encoding="utf-8")
    article_opening = (ROOT / "src" / "article" / "components" / "opening.typ").read_text(encoding="utf-8")
    expected_bookmark = "#hide[#heading(numbering: none, outlined: false, bookmarked: true)[#get_title_content(title_language_metadata: document_metadata.main_language)]]"
    if expected_bookmark not in cover:
        raise TestFailure("the cover bookmark must use the main title without adding indentation to its PDF label")
    if expected_bookmark not in article_opening:
        raise TestFailure("the article title must be included in PDF navigation without entering the printed outline")

    academic_heading = (ROOT / "src" / "academic_work" / "components" / "heading.typ").read_text(encoding="utf-8")
    if "if body.level == 1 and body.outlined and not is_supplementary_heading" not in academic_heading:
        raise TestFailure("hidden PDF-only and supplementary headings must not trigger a nested page break")

    shared_source = (ROOT / "src" / "common" / "components" / "supplementary_material.typ").read_text(encoding="utf-8")
    if "#block(sticky: true)[#heading(" not in shared_source:
        raise TestFailure("supplementary headings must stick to the following body block")
    page_break_context = shared_source.find("#context {")
    odd_page_condition = shared_source.find(
        "if should_insert_odd_page_break_before_supplementary_material.get()"
    )
    odd_page_break = shared_source.find('pagebreak(weak: true, to: "odd")')
    sticky_heading = shared_source.find("#block(sticky: true)[#heading(")
    if min(page_break_context, odd_page_condition, odd_page_break, sticky_heading) < 0:
        raise TestFailure("supplementary material must define an odd-page break before its sticky heading")
    if not page_break_context < odd_page_condition < odd_page_break < sticky_heading:
        raise TestFailure("the supplementary page break must be emitted before the sticky heading container")
    if shared_source.find("pagebreak(") < 0 or shared_source.find("pagebreak(") > shared_source.find("#block(sticky: true)"):
        raise TestFailure("the supplementary-material page break must precede the sticky heading container")
    academic_template = (ROOT / "src" / "academic_work" / "template.typ").read_text(encoding="utf-8")
    if "should_start_supplementary_material_on_new_page.update(true)" not in academic_template:
        raise TestFailure("academic-work supplementary material must start on a new page")
    article_template = (ROOT / "src" / "article" / "template.typ").read_text(encoding="utf-8")
    if "should_start_supplementary_material_on_new_page.update(false)" not in article_template:
        raise TestFailure("article supplementary material must preserve its in-flow page placement")
    if 'bookmarked: false' not in shared_source or not re.search(
        r"outlined:\s*false,\s*bookmarked:\s*true", shared_source
    ):
        raise TestFailure("supplementary material must use a visible heading and a separate PDF-only bookmark")
    if not re.search(r"\)\[#upper\(\s*heading_supplement\s*,", shared_source):
        raise TestFailure("supplementary PDF bookmark content must start inline, without indentation whitespace")

    for relative_path, function_name, heading_supplement in (
        ("src/common/components/appendix.typ", "include_appendix", '"Apêndice"'),
        ("src/common/components/annex.typ", "include_annex", '"Anexo"'),
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        if '"supplementary_material.typ": include_supplementary_material' not in source:
            raise TestFailure(f"{function_name} must delegate to the shared supplementary-material abstraction")
        if f"heading_supplement: {heading_supplement}" not in source:
            raise TestFailure(f"{function_name} must provide its own heading supplement")
        if f"#let {function_name}(" not in source or "body," not in source:
            raise TestFailure(f"{function_name} must remain a public function with a trailing content-block parameter")
        if "#heading(" in source or "#block(" in source:
            raise TestFailure(f"{function_name} must not duplicate the shared heading implementation")

    for relative_path in (
        "template/academic_work/content/post_textual.typ",
        "template/article/content/post_textual.typ",
        "docs/design_0_3_0.md",
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        if "<apendice:" in source:
            raise TestFailure(f"{relative_path} must preserve the Unicode spelling in appendix labels")
        if "<apêndice:" not in source:
            raise TestFailure(f"{relative_path} must demonstrate the Unicode appendix label")
    print("PDF navigation, Unicode labels, shared supplementary material, and sticky heading contracts passed.")


def verify_validation_helper_order_contract() -> None:
    """Keep helper definitions before functions that invoke them in Typst modules."""
    source = (ROOT / "src" / "common" / "components" / "validation.typ").read_text(encoding="utf-8")
    positions = {
        name: source.find(f"#let {name}(")
        for name in ("require_dictionary_fields", "require_one_of", "require_dash_pattern", "require_stroke")
    }
    if any(position < 0 for position in positions.values()):
        raise TestFailure("validation helper definitions required by stroke validation are missing")
    if positions["require_dictionary_fields"] > positions["require_stroke"]:
        raise TestFailure("require_dictionary_fields must be defined before require_stroke uses it")
    if positions["require_one_of"] > min(positions["require_dash_pattern"], positions["require_stroke"]):
        raise TestFailure("require_one_of must be defined before dash-pattern and stroke validators use it")
    print("Validation helper definitions precede their Typst call sites.")


def verify_prose_citation_contract() -> None:
    """Match cite_prose's positional key type to Typst's native cite(label) API."""
    bibliography = (ROOT / "src" / "bibliography" / "main.typ").read_text(encoding="utf-8")
    match = re.search(r"#let\s+cite_prose\s*\((.*?)\)\s*=", bibliography, re.S)
    if not match:
        raise TestFailure("could not find the public cite_prose signature")
    parameters = [part.strip() for part in match.group(1).split(",") if part.strip()]
    if not parameters or parameters[0] != "key":
        raise TestFailure("cite_prose must take `key` as its first positional parameter")
    if not re.search(r'require_label\(key, "key"\)', bibliography):
        raise TestFailure("cite_prose must validate `key` as a single Typst label")
    validation = (ROOT / "src" / "common" / "components" / "validation.typ").read_text(encoding="utf-8")
    validator_start = validation.find("#let require_label(")
    validator_end = validation.find("#let require_label_or_none(", validator_start)
    label_validator = validation[validator_start:validator_end] if validator_start >= 0 and validator_end > validator_start else ""
    if not re.search(r"require_type\(\s*value,\s*argument_name,\s*label,", label_validator, re.S):
        raise TestFailure("require_label must assert the native Typst `label` type")
    call = re.search(r"\bcite\s*\((.*?)\n\s*\)", bibliography, re.S)
    if not call:
        raise TestFailure("cite_prose must delegate to Typst's native cite function")
    call_arguments = call.group(1).strip()
    if not re.match(r"key\s*,", call_arguments):
        raise TestFailure("cite_prose must pass its label as the native cite function's positional key")
    for obsolete in ("require_array(key", "require_string(key", "citation key string or an array"):
        if obsolete in bibliography:
            raise TestFailure(f"cite_prose still contains obsolete key validation: {obsolete}")
    print("Prose citation key is a positional Typst label, matching native #cite(label).")


def verify_public_api_argument_contract() -> None:
    """Guard the named-argument sentinel and foreign-language API contracts."""
    checks = (
        ("src/article/components/opening.typ", "include_opening", ("authors: none", "document_metadata: none")),
        ("src/article/components/abstract.typ", "include_abstracts", ("document_metadata: none",)),
        ("src/article/template.typ", "template", ("document_metadata: none",)),
        ("src/academic_work/template.typ", "template", ("document_metadata: none",)),
        ("src/common/components/abstract.typ", "include_abstract", ("language_entry: none", "main_language: none")),
        ("src/common/components/foreign_text.typ", "foreign_text", ("language_tag: \"en-US\"",)),
    )
    for relative_path, function_name, required_fragments in checks:
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        match = re.search(
            rf"#let\s+{re.escape(function_name)}\s*(?:=\s*)?\(",
            source,
        )
        if not match:
            raise TestFailure(f"could not find public API {function_name} in {relative_path}")
        opening = source.find("(", match.start())
        depth = 0
        closing = None
        for index in range(opening, len(source)):
            if source[index] == "(":
                depth += 1
            elif source[index] == ")":
                depth -= 1
                if depth == 0:
                    closing = index
                    break
        if closing is None:
            raise TestFailure(f"could not parse {function_name} parameter list in {relative_path}")
        signature = source[opening + 1 : closing]
        for fragment in required_fragments:
            if fragment not in signature:
                raise TestFailure(
                    f"{function_name} in {relative_path} must declare `{fragment}`; "
                    "required configuration arguments must be named and use a `none` sentinel"
                )

    foreign_source = (ROOT / "src" / "common" / "components" / "foreign_text.typ").read_text(encoding="utf-8")
    abstract_source = (ROOT / "src" / "common" / "components" / "abstract.typ").read_text(encoding="utf-8")
    if 'language_tag: "en-US"' not in foreign_source:
        raise TestFailure("foreign_text must default language_tag to \"en-US\"")
    if '"document_metadata.typ": with_language' not in foreign_source:
        raise TestFailure("foreign_text must delegate language tagging to with_language")
    if "parse_language_tag" in foreign_source or "text(" in foreign_source:
        raise TestFailure("foreign_text must not duplicate language parsing or text-language assignment")
    if "emph(" not in foreign_source or "with_language(" not in foreign_source:
        raise TestFailure("foreign_text must combine emphasis with the shared language wrapper")
    foreign_signature = re.search(r"#let\s+foreign_text\s*=\s*\((.*?)\)\s*=>", foreign_source, re.S)
    if not foreign_signature or not re.match(r"\s*it\s*,", foreign_signature.group(1)):
        raise TestFailure("foreign_text must receive its content block as the first positional parameter")
    if "foreign_text(" not in abstract_source or "language_tag: language_entry.language" not in abstract_source:
        raise TestFailure("abstract rendering must apply foreign-language emphasis and language internally")
    if "body: [" in abstract_source:
        raise TestFailure("abstract rendering must not wrap foreign_text in a duplicate outer language wrapper")
    title_source = (ROOT / "src" / "common" / "components" / "title.typ").read_text(encoding="utf-8")
    title_signature = re.search(r"#let\s+print_title\s*\((.*?)\)\s*=", title_source, re.S)
    if not title_signature:
        raise TestFailure("could not find the shared print_title signature")
    title_content_signature = re.search(r"#let\s+get_title_content\s*\((.*?)\)\s*=", title_source, re.S)
    if not title_content_signature or "title_language_metadata: none" not in title_content_signature.group(1):
        raise TestFailure("get_title_content must accept the descriptive `title_language_metadata` bundle")
    for required_parameter in ("title_language_metadata: none", "main_language: none"):
        if required_parameter not in title_signature.group(1):
            raise TestFailure(f"print_title must declare the named parameter `{required_parameter}`")
    if "print_title_entry" in title_source or "emphasize" in title_source:
        raise TestFailure("title rendering must not expose a separate entry helper or an emphasis switch")
    if not re.search(
        r"title_language\.canonical\s*==\s*document_main_language\.canonical",
        title_source,
    ):
        raise TestFailure("print_title must compare canonical title and document language tags")
    if not re.search(
        r"else\s*\{\s*foreign_text\(",
        title_source,
        re.S,
    ):
        raise TestFailure("print_title must apply foreign_text only when the title language differs")
    if "get_title_body(title_language_metadata: title_language_metadata)" not in title_source:
        raise TestFailure("the shared title renderer must use the same validated title body helper")

    for relative_path in (
        "src/article/components/opening.typ",
        "src/academic_work/pages/pre_textual/title_page.typ",
        "src/academic_work/pages/external/cover.typ",
        "src/academic_work/pages/pre_textual/approval_page.typ",
        "src/academic_work/pages/pre_textual/cataloging_in_publication.typ",
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        if "print_title_entry" in source:
            raise TestFailure(f"{relative_path} must use only the shared print_title function")
        if "title_language_metadata: document_metadata.main_language" not in source:
            raise TestFailure(f"{relative_path} must pass the main-language bundle to print_title")
        if "main_language: document_metadata.main_language" not in source:
            raise TestFailure(f"{relative_path} must give print_title the document's main-language bundle")
        if "main_title:" in source or "subtitle: document_metadata.main_language" in source:
            raise TestFailure(f"{relative_path} must use the metadata-bundle title API")

    terms_source = (ROOT / "src" / "common" / "components" / "terms.typ").read_text(encoding="utf-8")
    if "terms_entries: none" not in terms_source:
        raise TestFailure("get_term_in_list must use a `none` sentinel for the required named `terms_entries` argument")
    if "require_array(terms_entries, \"terms_entries\", allow_empty: false)" not in terms_source:
        raise TestFailure("get_term_in_list must reject missing or empty term-entry arrays explicitly")

    for relative_path in ("template/article/data/data.typ", "template/academic_work/data/data.typ"):
        data_source = (ROOT / relative_path).read_text(encoding="utf-8")
        if not data_source.startswith("// # Academic Work Metadata. Metadados para Trabalho Acadêmico."):
            raise TestFailure(f"{relative_path} must start with its file-heading comment")
        if "#emph[" in data_source or "#emph(" in data_source:
            raise TestFailure(
                f"{relative_path} must not manually emphasize abstract passages; "
                "the abstract component handles foreign-language emphasis"
            )

    default_language_fixture = ROOT / "tests" / "fixtures" / "api" / "foreign_text_default_language.typ"
    if not default_language_fixture.is_file():
        raise TestFailure("the default-language foreign_text fixture is missing")
    print("Named-argument sentinels and internal foreign-language rendering contracts passed.")



def verify_public_named_argument_contract() -> None:
    """Ensure public configuration parameters are named; only content blocks stay positional."""
    public_functions = {
        "src/academic_work/template.typ": ("template",),
        "src/academic_work/components/epigraph.typ": ("include_epigraph",),
        "src/academic_work/components/people.typ": ("print_person", "print_people"),
        "src/academic_work/components/nature.typ": ("print_nature",),
        "src/academic_work/components/institutional_information.typ": ("print_institutional_information",),
        "src/academic_work/components/advisors.typ": ("get_advisor_role", "print_advisors"),
        "src/academic_work/components/examiner.typ": ("print_examiner",),
        "src/academic_work/pages/external/cover.typ": ("include_cover",),
        "src/academic_work/pages/pre_textual/abstract.typ": ("include_abstract_page",),
        "src/academic_work/pages/pre_textual/acknowledgments.typ": ("include_acknowledgments_page",),
        "src/academic_work/pages/pre_textual/approval_page.typ": ("include_approval_page",),
        "src/academic_work/pages/pre_textual/cataloging_in_publication.typ": ("include_cataloging_in_publication",),
        "src/academic_work/pages/pre_textual/custom_cataloging_in_publication.typ": ("include_custom_cataloging_in_publication",),
        "src/academic_work/pages/pre_textual/dedication.typ": ("include_dedication_page",),
        "src/academic_work/pages/pre_textual/epigraph.typ": ("include_epigraph_page",),
        "src/academic_work/pages/pre_textual/errata.typ": ("include_errata_page",),
        "src/academic_work/pages/pre_textual/list_of_abbreviations.typ": ("include_list_of_abbreviations_page",),
        "src/academic_work/pages/pre_textual/list_of_figures.typ": ("include_list_of_figures_page",),
        "src/academic_work/pages/pre_textual/list_of_symbols.typ": ("include_list_of_symbols_page",),
        "src/academic_work/pages/pre_textual/list_of_tables.typ": ("include_list_of_tables_page",),
        "src/academic_work/pages/pre_textual/outline.typ": ("include_outline_page",),
        "src/academic_work/pages/pre_textual/title_page.typ": ("include_title_page",),
        "src/academic_work/pages/post_textual/glossary.typ": ("include_glossary_page",),
        "src/article/template.typ": ("template",),
        "src/article/components/abstract.typ": ("include_abstracts",),
        "src/article/components/acknowledgements.typ": ("include_acknowledgements",),
        "src/article/components/opening.typ": ("include_opening",),
        "src/article/components/people.typ": ("print_person", "print_people"),
        "src/bibliography/main.typ": ("cite_prose", "template"),
        "src/common/template.typ": ("template",),
        "src/common/components/abstract.typ": ("include_abstract",),
        "src/common/components/annex.typ": ("include_annex",),
        "src/common/components/appendix.typ": ("include_appendix",),
        "src/common/components/document_metadata.typ": ("parse_language_tag", "with_language", "validate_document_metadata", "get_abstract_for_language"),
        "src/common/components/equation.typ": ("equation",),
        "src/common/components/figure.typ": ("describe_figure",),
        "src/common/components/foreign_text.typ": ("foreign_text",),
        "src/common/components/gender.typ": ("get_gender_ending",),
        "src/common/components/glossary.typ": ("include_glossary",),
        "src/common/components/source.typ": ("source_for_content_created_by_authors",),
        "src/common/components/table.typ": ("format_table",),
        "src/common/components/terms.typ": ("get_term_in_list",),
        "src/common/components/text.typ": ("capitalize_first_letter",),
        "src/common/components/title.typ": ("get_title_content", "print_title"),
        "src/footnote/main.typ": ("template",),
        "src/links/main.typ": ("configure",),
        "src/editorial_notes/main.typ": ("configure",),
    }
    content_block_parameters = {"body", "it"}
    positional_first_parameters = {
        "template": "doc",
        "foreign_text": "it",
        "with_language": "body",
        "cite_prose": "key",
        "capitalize_first_letter": "it",
    }

    def split_parameters(signature: str) -> list[str]:
        parts: list[str] = []
        start = 0
        depth = 0
        quote: str | None = None
        escaped = False
        for index, character in enumerate(signature):
            if quote is not None:
                if escaped:
                    escaped = False
                elif character == "\\":
                    escaped = True
                elif character == quote:
                    quote = None
                continue
            if character in ("\"", "'"):
                quote = character
            elif character in "([{":
                depth += 1
            elif character in ")]}" and depth:
                depth -= 1
            elif character == "," and depth == 0:
                part = signature[start:index].strip()
                if part:
                    parts.append(part)
                start = index + 1
        part = signature[start:].strip()
        if part:
            parts.append(part)
        return parts

    checked = 0
    for relative_path, names in public_functions.items():
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        for function_name in names:
            match = re.search(rf"^\s*#?let\s+{re.escape(function_name)}\s*(?:=\s*)?\(", source, re.MULTILINE)
            if not match:
                raise TestFailure(f"public API {function_name} is missing from {relative_path}")
            opening = source.find("(", match.start())
            depth = 0
            closing = None
            for index in range(opening, len(source)):
                if source[index] == "(":
                    depth += 1
                elif source[index] == ")":
                    depth -= 1
                    if depth == 0:
                        closing = index
                        break
            if closing is None:
                raise TestFailure(f"could not parse signature for {function_name} in {relative_path}")
            signature = re.sub(r"//[^\n]*", "", source[opening + 1:closing])
            parameters = split_parameters(signature)
            allowed_first_positional = positional_first_parameters.get(function_name)
            for parameter_index, parameter in enumerate(parameters):
                if ":" not in parameter:
                    parameter_name = parameter.strip()
                    is_allowed_first = parameter_index == 0 and parameter_name == allowed_first_positional
                    is_allowed_trailing_block = (
                        parameter_name in content_block_parameters and parameter_index == len(parameters) - 1
                    )
                    if not (is_allowed_first or is_allowed_trailing_block):
                        raise TestFailure(
                            f"{function_name} in {relative_path} has positional configuration parameter `{parameter_name}`; "
                            "only documented positional exceptions and idiomatic trailing content-block parameters "
                            "may be positional."
                        )
                elif parameter.split(":", 1)[1].strip() == "":
                    parameter_name = parameter.split(":", 1)[0].strip()
                    raise TestFailure(
                        f"{function_name} in {relative_path} has named parameter `{parameter_name}` without a default; "
                        "Typst requires a default for named parameters."
                    )
            checked += 1
    for relative_path in (
        "src/academic_work/template.typ",
        "src/article/template.typ",
        "src/bibliography/main.typ",
        "src/common/template.typ",
        "src/footnote/main.typ",
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        match = re.search(r"^#let\s+template\s*\(", source, re.MULTILINE)
        if not match:
            raise TestFailure(f"template function is missing from {relative_path}")
        opening = source.find("(", match.start())
        first_parameter = source[opening + 1:].lstrip().split(",", 1)[0].strip()
        first_parameter = re.sub(r"//[^\n]*", "", first_parameter).strip()
        if first_parameter != "doc":
            raise TestFailure(f"{relative_path} must declare `doc` as its first positional template parameter")

    print(f"Public API signature contract passed for {checked} exported functions; template `doc` and content-block parameters follow the positional API rules.")

def compile_expected_failure(
    typst: str,
    package_path: Path,
    source: Path,
    output: Path,
    creation_timestamp: int,
    expected_message: str,
) -> None:
    """Compile a negative fixture and require the intended validation error."""
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        output.unlink()
    command = (
        typst,
        "compile",
        "--package-path",
        package_path,
        "--creation-timestamp",
        str(creation_timestamp),
        source,
        output,
    )
    printable = " ".join(str(part) for part in command)
    print(f"\n$ {printable} [expected failure]", flush=True)
    try:
        result = subprocess.run(
            [str(part) for part in command],
            cwd=ROOT,
            check=False,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
    except FileNotFoundError as error:
        raise TestFailure(f"required command not found: {command[0]}") from error

    diagnostic = result.stdout or ""
    if result.returncode == 0:
        raise TestFailure(f"negative metadata fixture unexpectedly compiled: {source.relative_to(ROOT)}")
    if expected_message not in diagnostic:
        raise TestFailure(
            f"{source.relative_to(ROOT)} failed, but not with the expected diagnostic "
            f"{expected_message!r}. Actual output:\n{diagnostic}"
        )
    print(f"Rejected {source.relative_to(ROOT)} with the expected validation diagnostic.")


def verify_text_and_author_name_contract() -> None:
    """Keep Typst variable interpolation, positional helper calls, and author spacing explicit."""
    metadata_source = (ROOT / "src" / "common" / "components" / "document_metadata.typ").read_text(
        encoding="utf-8"
    )
    language_function = re.search(
        r"#let\s+with_language\s*\(.*?\)\s*=\s*\{(.*?)\n\}",
        metadata_source,
        re.S,
    )
    if not language_function:
        raise TestFailure("could not find the with_language implementation")
    if ")[#body]" not in language_function.group(1):
        raise TestFailure("with_language must interpolate the `body` variable as content with `[#body]`")
    if re.search(r"\)\[\s*body\s*\]", language_function.group(1)):
        raise TestFailure("with_language must not render the literal word `body`")
    if not re.match(r"\s*body\s*,", language_function.group(0).split("(", 1)[1]):
        raise TestFailure("with_language must keep body as its first positional parameter")
    for relative_path in (
        "src/common/components/foreign_text.typ",
        "src/common/components/abstract.typ",
        "src/common/components/title.typ",
    ):
        call_source = (ROOT / relative_path).read_text(encoding="utf-8")
        if re.search(r"with_language\(\s*language_tag:", call_source):
            raise TestFailure(
                f"{relative_path} must pass the positional body before named language_tag to with_language"
            )
        if re.search(r"foreign_text\(\s*language_tag:", call_source):
            raise TestFailure(
                f"{relative_path} must pass the positional body before named language_tag to foreign_text"
            )

    text_source = (ROOT / "src" / "common" / "components" / "text.typ").read_text(encoding="utf-8")
    if not re.search(r"#let\s+capitalize_first_letter\s*\(\s*it\s*\)\s*=", text_source):
        raise TestFailure("capitalize_first_letter must keep `it` as its required positional parameter")
    if 'require_string(it, "it")' not in text_source:
        raise TestFailure("capitalize_first_letter must validate its `it` parameter")
    if "capitalize_first_letter(text:" in text_source:
        raise TestFailure("capitalize_first_letter must not shadow Typst's built-in `text` function")

    for relative_path in (
        "src/academic_work/components/nature.typ",
        "src/academic_work/components/advisors.typ",
        "src/academic_work/components/examiner.typ",
        "src/academic_work/pages/pre_textual/cataloging_in_publication.typ",
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        if re.search(r"capitalize_first_letter\s*\(\s*text\s*:", source):
            raise TestFailure(
                f"{relative_path} must call capitalize_first_letter with its positional `it` argument"
            )

    cataloging = (
        ROOT / "src" / "academic_work" / "pages" / "pre_textual" / "cataloging_in_publication.typ"
    ).read_text(encoding="utf-8")
    if 'get_person_name_fields(advisor,' in cataloging:
        raise TestFailure(
            "get_person_name_fields has a defaulted named `person` parameter; pass advisor as `person: advisor`"
        )

    for relative_path in (
        "src/academic_work/components/people.typ",
        "src/article/components/people.typ",
    ):
        source = (ROOT / relative_path).read_text(encoding="utf-8")
        if "name_separator" in source:
            raise TestFailure(
                f"{relative_path} must not introduce a `name_separator` variable; keep spacing explicit at the rendered name parts"
            )
        if "[#person.first_name#if middle_name != none [ #middle_name] #person.last_name]" not in source:
            raise TestFailure(
                f"{relative_path} must render author name components with a single space"
            )

    title_source = (ROOT / "src" / "common" / "components" / "title.typ").read_text(encoding="utf-8")
    if not re.search(
        r"#title_language_metadata\.document_title\.text#if\s*\("
        r"\s*title_language_metadata\.document_title\.subtitle\s*!=\s*none\s*"
        r"\)\s*\[: #title_language_metadata\.document_title\.subtitle\]",
        title_source,
        re.S,
    ):
        raise TestFailure(
            "the shared title body must place the subtitle colon directly after the main title, with one space after the colon"
        )
    print("Typst content interpolation, positional text helper, single-spaced author names, and title punctuation contracts passed.")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Validate package pins and compile both starters plus independent feature and metadata fixtures."
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=ROOT / ".build" / "phase-2",
        help="directory for generated PDFs and the verification manifest (default: .build/phase-2)",
    )
    args = parser.parse_args()

    try:
        manifest = load_manifest()
        verify_python(manifest)
        run((sys.executable, ROOT / "scripts" / "check_dependencies.py"))
        verify_dictionary_membership_contract()
        verify_editorial_notes_contract()
        verify_links_contract()
        verify_metadata_title_contract()
        verify_pdf_navigation_contract()
        verify_validation_helper_order_contract()
        verify_document_metadata_validator_contract()
        verify_prose_citation_contract()
        verify_public_api_argument_contract()
        verify_public_named_argument_contract()
        verify_text_and_author_name_contract()
        typst_version = verify_typst(manifest)
        font_families = verify_fonts(manifest)

        output_dir = (
            args.output_dir.resolve()
            if args.output_dir.is_absolute()
            else (ROOT / args.output_dir).resolve()
        )
        output_dir.mkdir(parents=True, exist_ok=True)
        creation_timestamp = int(os.environ.get("SOURCE_DATE_EPOCH", "0"))
        package_version = manifest["packages"]["@preview/quati-abnt"]

        with tempfile.TemporaryDirectory(prefix="quati-abnt-phase-2-") as temporary:
            package_path = Path(temporary) / "package-path"
            stage_local_package(package_path, package_version)

            fixtures = (
                ("public_api", ROOT / "tests" / "fixtures" / "public_api.typ"),
                ("reusable_features", ROOT / "tests" / "fixtures" / "reusable_features.typ"),
                ("api_validated_arguments", ROOT / "tests" / "fixtures" / "api" / "validated_arguments.typ"),
                ("academic_person_validation", ROOT / "tests" / "fixtures" / "api" / "academic_person_validation.typ"),
                ("glossary_entry_validation", ROOT / "tests" / "fixtures" / "api" / "glossary_entry_validation.typ"),
                ("terms_optional_none_fields", ROOT / "tests" / "fixtures" / "api" / "terms_optional_none_fields.typ"),
                ("editorial_note_prefix_validation", ROOT / "tests" / "fixtures" / "api" / "editorial_note_prefix_validation.typ"),
                ("editorial_notes_defaults", ROOT / "tests" / "modules" / "editorial_notes" / "defaults.typ"),
                ("editorial_notes_font_family", ROOT / "tests" / "modules" / "editorial_notes" / "font_family.typ"),
                ("editorial_notes_visibility", ROOT / "tests" / "modules" / "editorial_notes" / "visibility.typ"),
                ("editorial_notes_composition", ROOT / "tests" / "modules" / "editorial_notes" / "composition.typ"),
                ("links_defaults", ROOT / "tests" / "modules" / "links" / "defaults.typ"),
                ("links_color", ROOT / "tests" / "modules" / "links" / "color.typ"),
                ("foreign_text_default_language", ROOT / "tests" / "fixtures" / "api" / "foreign_text_default_language.typ"),
                ("validation_helpers_are_silent", ROOT / "tests" / "fixtures" / "api" / "validation_helpers_are_silent.typ"),
                ("document_metadata_validator_is_silent", ROOT / "tests" / "fixtures" / "api" / "document_metadata_validator_is_silent.typ"),
                ("prose_citation_label", ROOT / "tests" / "fixtures" / "api" / "prose_citation_label.typ"),
                ("metadata_single_abstract", ROOT / "tests" / "fixtures" / "metadata" / "single_abstract.typ"),
                ("metadata_multiple_languages", ROOT / "tests" / "fixtures" / "metadata" / "multiple_languages.typ"),
                ("article", ROOT / "template" / "article" / "main.typ"),
                ("academic_work", ROOT / "template" / "academic_work" / "main.typ"),
            )
            outputs: list[dict[str, object]] = []
            for name, source in fixtures:
                output = output_dir / f"{name}.pdf"
                compile_fixture(
                    "typst",
                    package_path,
                    source,
                    output,
                    creation_timestamp,
                )
                outputs.append(
                    {
                        "name": name,
                        "source": source.relative_to(ROOT).as_posix(),
                        "output": output.relative_to(ROOT).as_posix()
                        if output.is_relative_to(ROOT)
                        else str(output),
                        "size_bytes": output.stat().st_size,
                    }
                )

            expected_failures = (
                ("missing_main_language", "Invalid argument `document_metadata`: missing required field `main_language`."),
                ("empty_main_document_title", "Invalid argument `document_metadata.main_language.document_title.text`: provide non-empty content;"),
                ("duplicate_main_language", "duplicates a language already used by the main language"),
                ("empty_abstract_element_title", "Invalid argument `document_metadata.main_language.abstract.element_title`: provide non-empty content;"),
                ("empty_keyword", "Invalid argument `document_metadata.main_language.abstract.keywords[0]`: provide non-empty content;"),
                ("missing_abstract_language", "Invalid argument `document_metadata.main_language`: missing required field `language`."),
                ("invalid_language_tag", "Invalid script subtag"),
                ("numeric_region_language_tag", "Invalid script or region subtag"),
                ("duplicate_foreign_language", "duplicates a language already used"),
                ("missing_main_language_abstract", "Invalid argument `document_metadata.main_language`: missing required field `abstract`."),
                ("empty_abstract_body", "Invalid argument `document_metadata.main_language.abstract.body`: provide non-empty content;"),
                ("academic_work_missing_foreign_abstract", "requires at least one foreign-language title and abstract"),
            )
            rejected: list[dict[str, str]] = []
            for name, expected_message in expected_failures:
                source = ROOT / "tests" / "fixtures" / "invalid_metadata" / f"{name}.typ"
                output = output_dir / "expected-failures" / f"{name}.pdf"
                compile_expected_failure(
                    "typst",
                    package_path,
                    source,
                    output,
                    creation_timestamp,
                    expected_message,
                )
                rejected.append(
                    {
                        "name": name,
                        "source": source.relative_to(ROOT).as_posix(),
                        "expected_diagnostic": expected_message,
                    }
                )

            api_expected_failures = (
                ("missing_document_metadata", "Invalid argument `document_metadata`: this argument is required; provide a dictionary."),
                ("missing_authors", "Invalid argument `authors`: this argument is required; provide an array."),
                ("foreign_text_invalid_language", "invalid script or region subtag"),
                ("invalid_title_weight", "Invalid argument `with_weight`: expected type bool"),
                ("unknown_metadata_field", "unknown field `foreign_languags`"),
                ("invalid_equation_placement", "expected one of none, auto, top, bottom"),
                ("invalid_equation_width_ratio", "width ratio must be greater than zero"),
                ("invalid_equation_width_length", "width must be greater than zero"),
                ("missing_terms_entries", "Invalid argument `terms_entries`: this argument is required; provide an array."),
                ("invalid_editorial_note_stroke_field", "unknown field `unknown`"),
                ("invalid_editorial_note_stroke_cap", "expected one of"),
                ("missing_citation_key", "Invalid argument `key`: this argument is required; provide a Typst label (for example, <citation-key>)."),
                ("invalid_citation_key_string", "Invalid argument `key`: expected type label, but received str."),
                ("invalid_citation_key_array", "Invalid argument `key`: expected type label, but received array."),
                ("invalid_links_color", "expected type color"),
                ("unknown_article_person_field", "unknown field `curriculm`"),
                ("invalid_glossary_entry_field", "unknown field `shrot`"),
                ("invalid_glossary_entry_group", "Invalid argument `entries[0].group`: expected type str"),
                ("invalid_academic_person_gender", "expected one of \"m\", \"f\""),
                ("invalid_editorial_note_fill_type", "expected a color, gradient, or tiling"),
                ("invalid_editorial_note_stroke_thickness", "expected `auto` or a length"),
                ("invalid_editorial_notes_unknown_parameter", "unexpected argument"),
                ("invalid_editorial_notes_font_family", "expected a font-family string or an array of font-family strings"),
                ("invalid_editorial_notes_display", "expected type bool, but received str"),
                ("invalid_approval_date_field", "unknown field `yeer`"),
                ("missing_abbreviation_key", "missing required field `key`"),
            )
            for name, expected_message in api_expected_failures:
                source = ROOT / "tests" / "fixtures" / "invalid_api" / f"{name}.typ"
                output = output_dir / "expected-failures" / "api" / f"{name}.pdf"
                compile_expected_failure(
                    "typst",
                    package_path,
                    source,
                    output,
                    creation_timestamp,
                    expected_message,
                )
                rejected.append(
                    {
                        "name": name,
                        "source": source.relative_to(ROOT).as_posix(),
                        "expected_diagnostic": expected_message,
                    }
                )

        verification = {
            "toolchain": {
                "typst": typst_version,
                "python": sys.version.split()[0],
                "creation_timestamp": creation_timestamp,
            },
            "packages": manifest["packages"],
            "required_system_fonts": font_families,
            "outputs": outputs,
            "expected_failures": rejected,
        }
        manifest_output = output_dir / "verification.json"
        manifest_output.write_text(
            json.dumps(verification, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        print(f"\nAll validation compilations and expected-failure checks passed. Report: {manifest_output}")
        print("Review the generated PDFs before treating them as visual baselines.")
        return 0
    except (TestFailure, KeyError, ValueError) as error:
        print(f"\nVALIDATION FAILED: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
