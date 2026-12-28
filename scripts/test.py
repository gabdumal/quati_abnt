#!/usr/bin/env python3
"""Build and inspect quati-abnt PDF and compiler-diagnostic artifacts."""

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
        raise TestFailure(
            f"Python {required_text} or newer is required; found {sys.version.split()[0]}"
        )


def verify_csl_generator() -> None:
    """Run XML-generator unit tests and ensure the committed prose CSL is current."""
    run((sys.executable, "-m", "unittest", "discover", "-s", "tests", "-p", "test_gen_prose_csl.py", "-v"))
    run((sys.executable, "scripts/gen_prose_csl.py", "--check"))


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
            "Install the pinned release before running the artifact suite."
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


def require_pdf_inspector():
    try:
        import pymupdf
    except ImportError as error:
        raise TestFailure(
            "PyMuPDF is required for artifact inspection; install it with `python -m pip install pymupdf`."
        ) from error
    return pymupdf


def stage_local_package(package_path: Path, package_version: str) -> None:
    package_root = package_path / "preview" / "quati-abnt" / package_version
    package_root.mkdir(parents=True, exist_ok=True)
    for name in ("src", "template"):
        shutil.copytree(ROOT / name, package_root / name, dirs_exist_ok=True)
    for name in ("typst.toml", "README.md", "LICENSE", "thumbnail.png"):
        source = ROOT / name
        if source.exists():
            shutil.copy2(source, package_root / name)


def build_typst_compile_command(
    typst: str,
    package_path: Path,
    source: Path,
    output: Path,
    creation_timestamp: int,
) -> tuple[object, ...]:
    """Compile fixtures inside the repository project root."""
    return (
        typst,
        "compile",
        "--root",
        ROOT,
        "--package-path",
        package_path,
        "--creation-timestamp",
        str(creation_timestamp),
        source,
        output,
    )


def compile_fixture(
    typst: str,
    package_path: Path,
    source: Path,
    output: Path,
    creation_timestamp: int,
) -> dict[str, object]:
    if not source.is_file():
        try:
            display_source = source.relative_to(ROOT)
        except ValueError:
            display_source = source
        raise TestFailure(f"registered artifact fixture does not exist: {display_source}")
    output.parent.mkdir(parents=True, exist_ok=True)
    run(build_typst_compile_command(typst, package_path, source, output, creation_timestamp))
    if not output.is_file() or output.stat().st_size == 0:
        raise TestFailure(f"Typst completed without producing a non-empty PDF: {output}")
    try:
        display_path = output.relative_to(ROOT)
    except ValueError:
        display_path = output
    print(f"Created {display_path} ({output.stat().st_size:,} bytes).")
    return {
        "name": source.stem,
        "source": source.relative_to(ROOT).as_posix(),
        "output": output.relative_to(ROOT).as_posix() if output.is_relative_to(ROOT) else str(output),
        "size_bytes": output.stat().st_size,
    }


def compile_expected_failure(
    typst: str,
    package_path: Path,
    source: Path,
    diagnostic_path: Path,
    creation_timestamp: int,
    expected_message: str,
) -> dict[str, str]:
    """Build an intentional failure and inspect its compiler diagnostic artifact."""
    if not source.is_file():
        try:
            display_source = source.relative_to(ROOT)
        except ValueError:
            display_source = source
        raise TestFailure(f"registered invalid-input fixture does not exist: {display_source}")

    diagnostic_path.parent.mkdir(parents=True, exist_ok=True)
    output_pdf = diagnostic_path.with_suffix(".pdf")
    diagnostic_path.unlink(missing_ok=True)
    output_pdf.unlink(missing_ok=True)
    command = build_typst_compile_command(
        typst, package_path, source, output_pdf, creation_timestamp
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
    diagnostic_path.write_text(diagnostic, encoding="utf-8")
    if result.returncode == 0:
        output_pdf.unlink(missing_ok=True)
        raise TestFailure(
            f"invalid-input fixture unexpectedly compiled: {source.relative_to(ROOT)}; "
            f"compiler output was saved to {diagnostic_path.relative_to(ROOT)}"
        )
    if expected_message not in diagnostic:
        raise TestFailure(
            f"{source.relative_to(ROOT)} produced an unexpected compiler diagnostic. "
            f"Expected fragment: {expected_message!r}. Actual output was saved to "
            f"{diagnostic_path.relative_to(ROOT)}:\n{diagnostic}"
        )
    try:
        display_path = diagnostic_path.relative_to(ROOT)
    except ValueError:
        display_path = diagnostic_path
    print(f"Inspected {display_path}.")
    return {
        "name": source.stem,
        "source": source.relative_to(ROOT).as_posix(),
        "diagnostic": diagnostic_path.relative_to(ROOT).as_posix()
        if diagnostic_path.is_relative_to(ROOT)
        else str(diagnostic_path),
        "expected_diagnostic": expected_message,
    }


def _normalize(text: str) -> str:
    return " ".join(text.split())


def _span_records(page, pymupdf) -> list[dict[str, object]]:
    spans: list[dict[str, object]] = []
    for block in page.get_text("dict").get("blocks", []):
        for line in block.get("lines", []):
            for span in line.get("spans", []):
                spans.append(
                    {
                        "text": span.get("text", ""),
                        "size": float(span.get("size", 0.0)),
                        "font": span.get("font", ""),
                        "flags": int(span.get("flags", 0)),
                        "color": int(span.get("color", 0)),
                        "bbox": tuple(float(value) for value in span.get("bbox", (0, 0, 0, 0))),
                    }
                )
    return spans


def inspect_pdf_artifacts(outputs: list[dict[str, object]]) -> dict[str, dict[str, object]]:
    """Open each generated PDF and collect inspectable output, geometry, links, and outlines."""
    pymupdf = require_pdf_inspector()
    inspected: dict[str, dict[str, object]] = {}

    for item in outputs:
        name = str(item["name"])
        path = Path(str(item["output"]))
        if not path.is_absolute():
            path = ROOT / path
        if not path.is_file():
            raise TestFailure(f"missing generated PDF artifact: {path}")

        with pymupdf.open(path) as document:
            if document.page_count < 1:
                raise TestFailure(f"generated PDF has no pages: {name}")

            pages: list[dict[str, object]] = []
            all_text: list[str] = []
            for page_number, page in enumerate(document, start=1):
                text = page.get_text("text")
                all_text.append(text)
                links = []
                for link in page.get_links():
                    rect = link.get("from")
                    links.append(
                        {
                            "uri": link.get("uri", ""),
                            "kind": int(link.get("kind", 0)),
                            "rect": tuple(float(value) for value in rect) if rect else (),
                        }
                    )
                pages.append(
                    {
                        "number": page_number,
                        "width": float(page.rect.width),
                        "height": float(page.rect.height),
                        "text": text,
                        "spans": _span_records(page, pymupdf),
                        "links": links,
                    }
                )

            extracted_text = "\n".join(all_text)
            if not extracted_text.strip():
                raise TestFailure(f"generated PDF contains no extractable text: {name}")

            inspected[name] = {
                "path": str(path),
                "page_count": document.page_count,
                "text": extracted_text,
                "pages": pages,
                "toc": document.get_toc(),
                "metadata": document.metadata or {},
            }

    print(f"Inspected {len(inspected)} generated PDFs with PyMuPDF.")
    return inspected


def require_pdf_text(
    artifacts: dict[str, dict[str, object]],
    name: str,
    *,
    contains: Sequence[str] = (),
    excludes: Sequence[str] = (),
) -> None:
    artifact = artifacts.get(name)
    if artifact is None:
        raise TestFailure(f"missing PDF artifact for content inspection: {name}")
    normalized = _normalize(str(artifact["text"]))
    missing = [value for value in contains if _normalize(value) not in normalized]
    present = [value for value in excludes if _normalize(value) in normalized]
    if missing or present:
        details = []
        if missing:
            details.append("missing text: " + ", ".join(repr(value) for value in missing))
        if present:
            details.append("unexpected text: " + ", ".join(repr(value) for value in present))
        raise TestFailure(f"PDF artifact {name} failed content inspection ({'; '.join(details)}).")


def verify_pdf_footnote_font_sizes(
    artifacts: dict[str, dict[str, object]],
) -> dict[str, object]:
    """Inspect embedded PDF text spans for relative footnote font sizes."""
    checks = (
        ("footnotes_defaults", 0, "FOOTNOTE_SIZE_CHECK_12PT", 11.0),
        ("footnotes_defaults", 1, "FOOTNOTE_SIZE_CHECK_10PT", 10.0 * 0.916667),
        ("footnotes_links_compatibility", 0, "FOOTNOTE_SIZE_CHECK_LINKS_12PT", 11.0),
        ("footnotes_slides_24pt", 0, "FOOTNOTE_SIZE_CHECK_24PT", 24.0 * 0.916667),
        ("footnotes_slides_24pt", 1, "FOOTNOTE_SIZE_CHECK_24PT_SECOND", 24.0 * 0.916667),
    )
    results: list[dict[str, object]] = []
    tolerance = 0.03

    for name, page_index, anchor, expected_size in checks:
        artifact = artifacts.get(name)
        if artifact is None:
            raise TestFailure(f"missing PDF artifact for footnote-size inspection: {name}")
        pages = artifact["pages"]
        if page_index >= len(pages):
            raise TestFailure(f"{name} has no page {page_index + 1} for {anchor}")
        page = pages[page_index]
        matches = [
            float(span["size"])
            for span in page["spans"]
            if anchor in str(span["text"])
        ]
        if not matches:
            raise TestFailure(f"could not find PDF text anchor {anchor!r} in {name}, page {page_index + 1}")
        for actual_size in matches:
            if abs(actual_size - expected_size) > tolerance:
                raise TestFailure(
                    f"{anchor} in {name}, page {page_index + 1} is {actual_size:.3f} pt; "
                    f"expected {expected_size:.3f} pt (±{tolerance:.2f} pt)"
                )
        results.append(
            {
                "fixture": name,
                "page": page_index + 1,
                "anchor": anchor,
                "expected_pt": round(expected_size, 3),
                "actual_pt": [round(size, 3) for size in matches],
            }
        )

    print("PDF footnote sizes verified: 11 pt, 9.167 pt, and 22 pt relative to their document flows.")
    return {"tolerance_pt": tolerance, "checks": results}


def verify_pdf_content_capitalization(
    artifacts: dict[str, dict[str, object]],
) -> dict[str, object]:
    """Inspect rendered text, font flags, and link destinations after capitalization."""
    artifact = artifacts.get("academic_person_validation")
    if artifact is None:
        raise TestFailure("missing academic_person_validation PDF for content inspection")

    normalized = _normalize(str(artifact["text"]))
    expected_phrases = (
        "Quati",
        "Dissertação de mestrado",
        "Mestra em Ciência da Computação",
        "Typst",
    )
    missing = [phrase for phrase in expected_phrases if _normalize(phrase) not in normalized]
    if missing:
        raise TestFailure(
            "academic-person PDF did not preserve/capitalize rich content; missing "
            + ", ".join(repr(value) for value in missing)
        )

    spans = [span for page in artifact["pages"] for span in page["spans"]]
    links = [link for page in artifact["pages"] for link in page["links"]]
    italic_preserved = any(
        "de mestrado" in str(span["text"]) and (int(span["flags"]) & 2)
        for span in spans
    )
    bold_preserved = any(
        "Mestra" in str(span["text"]) and (int(span["flags"]) & 16)
        for span in spans
    )
    link_preserved = any(
        str(link.get("uri", "")).startswith("https://typst.app") for link in links
    )
    if not italic_preserved or not bold_preserved or not link_preserved:
        raise TestFailure(
            "academic-person PDF lost a rich-content property: "
            f"italic={italic_preserved}, bold={bold_preserved}, link={link_preserved}"
        )

    print("PDF rich-content output verified: capitalization, emphasis, strong text, and link destination.")
    return {"phrases": list(expected_phrases), "italic": True, "bold": True, "link": True}


def _boxes_intersect(first: Sequence[float], second: Sequence[float]) -> bool:
    if len(first) != 4 or len(second) != 4:
        return False
    return not (
        first[2] <= second[0]
        or second[2] <= first[0]
        or first[3] <= second[1]
        or second[3] <= first[1]
    )


def _linked_span_colors(artifact: dict[str, object], url_fragment: str) -> list[int]:
    colors: list[int] = []
    for page in artifact["pages"]:
        for link in page["links"]:
            if url_fragment not in str(link.get("uri", "")):
                continue
            for span in page["spans"]:
                if _boxes_intersect(span["bbox"], link["rect"]):
                    colors.append(int(span["color"]))
    return colors


def verify_pdf_module_outputs(
    artifacts: dict[str, dict[str, object]],
) -> dict[str, object]:
    """Inspect visible module behavior, typography, link annotations, and metadata output."""
    text_expectations = {
        "api_validated_arguments": (
            "A nota pode omitir o preenchimento e o contorno explicitamente.",
            "A nota também aceita uma configuração válida de traço.",
        ),
        "terms_optional_none_fields": ("Term",),
        "editorial_note_prefix_validation": (
            "An editor note without prefixes.",
            "GABRIEL",
            "REVISAR",
            "A status note with a caller-supplied prefix.",
        ),
        "editorial_notes_defaults": (
            "This note inherits the surrounding font family and 14 pt font size.",
            "Its paragraphs also retain the surrounding first-line indentation and spacing.",
            "The status-note constructors inherit the same contextual typography.",
            "Their paragraph formatting is inherited as well.",
        ),
        "editorial_notes_visibility": (
            "This ordinary content must remain visible in both configurations.",
            "This visible note should appear in the PDF.",
        ),
        "editorial_notes_composition": (
            "A simple editorial note.",
            "A note with multiple prefixes.",
            "An outer note can contain another note.",
            "Nested note content.",
        ),
        "links_defaults": ("Links and references", "Typst"),
        "links_color": ("Links and references", "Typst"),
        "footnotes_defaults": ("FOOTNOTE_SIZE_CHECK_12PT", "FOOTNOTE_SIZE_CHECK_10PT"),
        "footnotes_links_compatibility": ("FOOTNOTE_SIZE_CHECK_LINKS_12PT", "hyperlink"),
        "bibliography_links_compatibility": ("Bibliography and links", "project documentation", "Typst Project", "p. 12", "Referências"),
        "bibliography_citation_author_rules": (
            "All authors in citations",
            "Almeida; Barros; Costa; Duarte, 2023",
            "Almeida, Barros, Costa e Duarte (2023)",
            "ALMEIDA, Alice; BARROS, Bruno; COSTA, Carla; DUARTE, Daniel",
            "Silva, A.",
            "Silva, B.",
            "SILVA, Alice Maria",
            "SILVA, Bruno Roberto",
        ),
        "footnotes_slides_24pt": ("FOOTNOTE_SIZE_CHECK_24PT", "FOOTNOTE_SIZE_CHECK_24PT_SECOND"),
        "foreign_text_default_language": ("Text without a declared language.",),
        "validation_helpers_output": (
            "VALIDATION_HELPERS_OUTPUT",
            "Parsed language tag: zh-hant-TW (zh-hant-tw).",
            "Glossary term: link",
        ),
        "document_metadata_validator_output": (
            "DOCUMENT_METADATA_VALIDATION_OUTPUT",
            "Metadata validation completed.",
        ),
        "prose_citation_label": ("Typst Project", "p. 1"),
        "api_bibliography_configure": ("API bibliography title", "Typst Project", "p. 12"),
        "bibliography_defaults": ("Referências", "Typst Project", "p. 12"),
        "bibliography_element_title": ("Works consulted", "Typst Project", "p. 12"),
        "metadata_single_abstract": (
            "Título principal",
            "RESUMO",
            "Resumo de teste com um único parágrafo.",
            "Palavras-chave",
        ),
        "metadata_multiple_languages": (
            "Guia de redação",
            "Writing guide",
            "Guía de redacción",
            "RESUMO",
            "ABSTRACT",
            "RESUMEN",
            "This is the English abstract",
            "Este es el resumen en español",
        ),
        "article": ("Guia de redação: artigo científico", "RESUMO", "1 INTRODUÇÃO", "REFERÊNCIAS"),
        "academic_work": ("Guia de redação: trabalho acadêmico", "RESUMO", "ABSTRACT", "SUMÁRIO", "REFERÊNCIAS"),
    }

    for name, phrases in text_expectations.items():
        require_pdf_text(artifacts, name, contains=phrases)

    require_pdf_text(
        artifacts,
        "bibliography_citation_author_rules",
        excludes=("et al.", "et al"),
    )

    require_pdf_text(
        artifacts,
        "editorial_notes_visibility",
        excludes=("HIDDEN NOTE: this text must not appear in the final PDF.",),
    )
    require_pdf_text(
        artifacts,
        "document_metadata_validator_output",
        excludes=("main_language", "foreign_languages", "document_title"),
    )
    require_pdf_text(
        artifacts,
        "validation_helpers_output",
        excludes=("en-US", "citation-key", "A validated content block.", "Typst"),
    )

    font_artifact = artifacts["editorial_notes_font_family"]
    sans_spans = [
        span for page in font_artifact["pages"] for span in page["spans"]
        if "This note uses" in str(span["text"])
    ]
    mono_spans = [
        span for page in font_artifact["pages"] for span in page["spans"]
        if "This independently configured note" in str(span["text"])
    ]
    def normalized_font(span: dict[str, object]) -> str:
        return re.sub(r"[^a-z]", "", str(span["font"]).casefold())
    if not any("liberationsans" in normalized_font(span) for span in sans_spans):
        raise TestFailure("editorial_notes_font_family PDF does not render its Sans note in Liberation Sans")
    if not any("liberationmono" in normalized_font(span) for span in mono_spans):
        raise TestFailure("editorial_notes_font_family PDF does not render its Mono note in Liberation Mono")

    default_link_colors = _linked_span_colors(artifacts["links_defaults"], "typst.app")
    if not default_link_colors or all(color == 0 for color in default_link_colors):
        raise TestFailure("links_defaults PDF does not show the shared non-black link color")

    override_link_colors = _linked_span_colors(artifacts["links_color"], "typst.app")
    if not override_link_colors:
        raise TestFailure("links_color PDF has no inspectable text span for its external hyperlink")
    # Typst's predefined `red` is rgb("#ff4136"), not pure #ff0000.
    # Compare against the actual configured palette value rather than an assumed
    # CSS-style red threshold.
    typst_predefined_red = 0xFF4136
    if typst_predefined_red not in override_link_colors:
        raise TestFailure(
            "links_color PDF hyperlink is not rendered in Typst's predefined red "
            "(#ff4136); "
            f"observed RGB values: {[hex(color) for color in override_link_colors]}"
        )

    compatibility_links = [
        str(link.get("uri", ""))
        for page in artifacts["footnotes_links_compatibility"]["pages"]
        for link in page["links"]
    ]
    if not any("typst.app/docs" in value for value in compatibility_links):
        raise TestFailure("footnotes/links compatibility PDF lost the hyperlink inside the footnote body")

    bibliography_links_artifact = artifacts["bibliography_links_compatibility"]
    bibliography_links = [
        str(link.get("uri", ""))
        for page in bibliography_links_artifact["pages"]
        for link in page["links"]
    ]
    if not any("typst.app/docs" in value for value in bibliography_links):
        raise TestFailure("bibliography/links compatibility PDF lost its ordinary hyperlink")
    bibliography_hyperlink_colors = _linked_span_colors(
        bibliography_links_artifact, "typst.app/docs"
    )
    if not bibliography_hyperlink_colors or all(color == 0 for color in bibliography_hyperlink_colors):
        raise TestFailure("bibliography/links compatibility PDF does not retain the links module color on its hyperlink")
    citation_spans = [
        span
        for span in bibliography_links_artifact["pages"][0]["spans"]
        if "Typst" in str(span["text"]) or "Project" in str(span["text"])
    ]
    if not citation_spans or not any(
        int(span["color"]) in bibliography_hyperlink_colors
        for span in citation_spans
    ):
        raise TestFailure("bibliography citations do not retain the links module color")

    navigation: dict[str, list[str]] = {}
    for name in ("article", "academic_work"):
        toc = artifacts[name]["toc"]
        titles = [str(item[1]) for item in toc if len(item) >= 2]
        if not titles:
            raise TestFailure(f"{name} PDF contains no PDF outline/bookmarks")
        if not any("INTRODUÇÃO" in title.upper() for title in titles):
            raise TestFailure(f"{name} PDF outline does not contain the introduction heading")
        navigation[name] = titles

    a4_width, a4_height = 595.28, 841.89
    page_geometry: dict[str, dict[str, float]] = {}
    for name in ("article", "academic_work"):
        first_page = artifacts[name]["pages"][0]
        width, height = float(first_page["width"]), float(first_page["height"])
        if abs(width - a4_width) > 1.0 or abs(height - a4_height) > 1.0:
            raise TestFailure(f"{name} first page is not A4: {width:.2f} × {height:.2f} pt")
        page_geometry[name] = {"width_pt": round(width, 2), "height_pt": round(height, 2)}

    print("PDF module outputs verified: bibliography titles and citations, visible notes, font families, link colors and targets, metadata, bookmarks, and A4 geometry.")
    return {
        "editorial_note_font_families": ["Liberation Sans", "Liberation Mono"],
        "default_link_color_span_values": default_link_colors,
        "override_link_color_span_values": override_link_colors,
        "footnote_body_links": compatibility_links,
        "bibliography_links": bibliography_links,
        "bibliography_hyperlink_colors": bibliography_hyperlink_colors,
        "bibliography_citation_colors": [int(span["color"]) for span in citation_spans],
        "navigation": navigation,
        "profile_page_geometry": page_geometry,
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Compile quati-abnt examples and inspect their PDF and compiler-diagnostic artifacts."
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=ROOT / ".build" / "phase-2",
        help="directory for generated PDFs, diagnostics, and verification manifest (default: .build/phase-2)",
    )
    args = parser.parse_args()

    try:
        manifest = load_manifest()
        verify_python(manifest)
        verify_csl_generator()
        typst_version = verify_typst(manifest)
        font_families = verify_fonts(manifest)
        require_pdf_inspector()

        output_dir = (
            args.output_dir.resolve()
            if args.output_dir.is_absolute()
            else (ROOT / args.output_dir).resolve()
        )
        output_dir.mkdir(parents=True, exist_ok=True)
        creation_timestamp = int(os.environ.get("SOURCE_DATE_EPOCH", "0"))
        package_version = manifest["packages"]["@preview/quati-abnt"]

        with tempfile.TemporaryDirectory(prefix="quati-abnt-artifacts-") as temporary:
            package_path = Path(temporary) / "package-path"
            stage_local_package(package_path, package_version)

            fixtures = (
                ("api_validated_arguments", ROOT / "tests" / "fixtures" / "api" / "validated_arguments.typ"),
                ("academic_person_validation", ROOT / "tests" / "fixtures" / "api" / "academic_person_validation.typ"),
                ("terms_optional_none_fields", ROOT / "tests" / "fixtures" / "api" / "terms_optional_none_fields.typ"),
                ("editorial_note_prefix_validation", ROOT / "tests" / "fixtures" / "api" / "editorial_note_prefix_validation.typ"),
                ("editorial_notes_defaults", ROOT / "tests" / "modules" / "editorial_notes" / "defaults.typ"),
                ("editorial_notes_font_family", ROOT / "tests" / "modules" / "editorial_notes" / "font_family.typ"),
                ("editorial_notes_visibility", ROOT / "tests" / "modules" / "editorial_notes" / "visibility.typ"),
                ("editorial_notes_composition", ROOT / "tests" / "modules" / "editorial_notes" / "composition.typ"),
                ("links_defaults", ROOT / "tests" / "modules" / "links" / "defaults.typ"),
                ("links_color", ROOT / "tests" / "modules" / "links" / "color.typ"),
                ("footnotes_defaults", ROOT / "tests" / "modules" / "footnotes" / "defaults.typ"),
                ("footnotes_links_compatibility", ROOT / "tests" / "modules" / "footnotes" / "links_compatibility.typ"),
                ("footnotes_slides_24pt", ROOT / "tests" / "modules" / "footnotes" / "slides_24pt.typ"),
                ("foreign_text_default_language", ROOT / "tests" / "fixtures" / "api" / "foreign_text_default_language.typ"),
                ("validation_helpers_output", ROOT / "tests" / "fixtures" / "api" / "validation_helpers_output.typ"),
                ("document_metadata_validator_output", ROOT / "tests" / "fixtures" / "api" / "document_metadata_validator_output.typ"),
                ("prose_citation_label", ROOT / "tests" / "fixtures" / "api" / "prose_citation_label.typ"),
                ("api_bibliography_configure", ROOT / "tests" / "fixtures" / "api" / "bibliography_configure.typ"),
                ("bibliography_defaults", ROOT / "tests" / "modules" / "bibliography" / "defaults.typ"),
                ("bibliography_element_title", ROOT / "tests" / "modules" / "bibliography" / "element_title.typ"),
                ("bibliography_links_compatibility", ROOT / "tests" / "modules" / "bibliography" / "links_compatibility.typ"),
                ("bibliography_citation_author_rules", ROOT / "tests" / "modules" / "bibliography" / "citation_author_rules.typ"),
                ("metadata_single_abstract", ROOT / "tests" / "fixtures" / "metadata" / "single_abstract.typ"),
                ("metadata_multiple_languages", ROOT / "tests" / "fixtures" / "metadata" / "multiple_languages.typ"),
                ("article", ROOT / "template" / "article" / "main.typ"),
                ("academic_work", ROOT / "template" / "academic_work" / "main.typ"),
            )

            outputs: list[dict[str, object]] = []
            for name, source in fixtures:
                output = output_dir / f"{name}.pdf"
                record = compile_fixture(
                    "typst", package_path, source, output, creation_timestamp
                )
                record["name"] = name
                outputs.append(record)

            artifacts = inspect_pdf_artifacts(outputs)
            pdf_footnote_font_sizes = verify_pdf_footnote_font_sizes(artifacts)
            pdf_content_capitalization = verify_pdf_content_capitalization(artifacts)
            pdf_module_outputs = verify_pdf_module_outputs(artifacts)

            metadata_failures = (
                ("missing_main_language", "Invalid argument `document_metadata`: missing required field `main_language`."),
                ("empty_main_document_title", "Invalid argument `document_metadata.main_language.document_title.text`: provide non-empty content;"),
                ("duplicate_main_language", "duplicates a language already used by the main language"),
                ("empty_abstract_element_title", "Invalid argument `document_metadata.main_language.abstract.element_title`: provide non-empty content;"),
                ("empty_keyword", "Invalid argument `document_metadata.main_language.abstract.keywords[0]`: provide non-empty content;"),
                ("missing_abstract_language", "Invalid argument `document_metadata.main_language`: missing required field `language`."),
                ("invalid_language_tag", "invalid script subtag in `pt-BR-x`"),
                ("numeric_region_language_tag", "invalid script or region subtag in `en-419`"),
                ("duplicate_foreign_language", "duplicates a language already used"),
                ("missing_main_language_abstract", "Invalid argument `document_metadata.main_language`: missing required field `abstract`."),
                ("empty_abstract_body", "Invalid argument `document_metadata.main_language.abstract.body`: provide non-empty content;"),
                ("academic_work_missing_foreign_abstract", "requires at least one foreign-language title and abstract"),
            )
            api_failures = (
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
                ("invalid_bibliography_element_title", "Invalid argument `element_title`: expected content or a string, but received int."),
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

            rejected: list[dict[str, str]] = []
            for name, expected_message in metadata_failures:
                source = ROOT / "tests" / "fixtures" / "invalid_metadata" / f"{name}.typ"
                diagnostic = output_dir / "expected-failures" / "metadata" / f"{name}.txt"
                rejected.append(
                    compile_expected_failure(
                        "typst", package_path, source, diagnostic, creation_timestamp, expected_message
                    )
                )
            for name, expected_message in api_failures:
                source = ROOT / "tests" / "fixtures" / "invalid_api" / f"{name}.typ"
                diagnostic = output_dir / "expected-failures" / "api" / f"{name}.txt"
                rejected.append(
                    compile_expected_failure(
                        "typst", package_path, source, diagnostic, creation_timestamp, expected_message
                    )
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
            "pdf_inspection": {
                name: {
                    "page_count": artifact["page_count"],
                    "text_characters": len(str(artifact["text"])),
                    "page_sizes_pt": [
                        {"width": round(float(page["width"]), 2), "height": round(float(page["height"]), 2)}
                        for page in artifact["pages"]
                    ],
                    "link_annotations": sum(len(page["links"]) for page in artifact["pages"]),
                    "bookmarks": len(artifact["toc"]),
                }
                for name, artifact in artifacts.items()
            },
            "pdf_footnote_font_sizes": pdf_footnote_font_sizes,
            "pdf_content_capitalization": pdf_content_capitalization,
            "pdf_module_outputs": pdf_module_outputs,
            "expected_failures": rejected,
        }
        manifest_output = output_dir / "verification.json"
        manifest_output.write_text(
            json.dumps(verification, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        print(f"\nAll PDF and compiler-diagnostic artifact inspections passed. Report: {manifest_output}")
        print("Review generated PDFs visually before treating them as accepted baselines.")
        return 0
    except (TestFailure, KeyError, ValueError) as error:
        print(f"\nVALIDATION FAILED: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
