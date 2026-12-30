#!/usr/bin/env python3
"""Compile API fixtures and document templates; validate generated artifacts."""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Optional, Sequence

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "tooling" / "toolchain.json"


class TestFailure(RuntimeError):
    pass


@dataclass(frozen=True)
class ExpectedDiagnostic:
    """Stable, user-facing expectations for an intentional compiler failure."""

    fragments: tuple[str, ...]
    kind: str = "validation"
    validation_path: Optional[str] = None

    def __post_init__(self) -> None:
        if self.kind not in {"validation", "compiler"}:
            raise ValueError(f"unsupported diagnostic kind: {self.kind}")
        if not self.fragments or any(not fragment for fragment in self.fragments):
            raise ValueError("expected diagnostics must contain non-empty message fragments")
        if self.kind == "compiler" and self.validation_path is not None:
            raise ValueError("native compiler diagnostics cannot have a Quati validation path")
        if self.kind == "validation" and not self.validation_path:
            raise ValueError("Quati validation diagnostics must declare their public argument path")


def validation_diagnostic(path: str, *fragments: str) -> ExpectedDiagnostic:
    return ExpectedDiagnostic(tuple(fragments), validation_path=path)


def compiler_diagnostic(*fragments: str) -> ExpectedDiagnostic:
    return ExpectedDiagnostic(tuple(fragments), kind="compiler")


# These expectations describe the public diagnostic contract, not the internal validation helper; keep the argument path explicit while matching stable corrective wording separately.
METADATA_FAILURES = (
    (
        "missing_main_language",
        validation_diagnostic("metadata", "missing required field `main_language`."),
    ),
    ("duplicate_main_language", validation_diagnostic(
        "metadata.foreign_languages[0].language",
        "duplicates a language already used by the main language",
    )),
    ("missing_abstract_language", validation_diagnostic(
        "metadata.main_language", "missing required field `language`."
    )),
    ("invalid_language_tag", validation_diagnostic(
        "language_tag", "invalid script subtag in `pt-BR-x`"
    )),
    ("numeric_region_language_tag", validation_diagnostic(
        "language_tag", "invalid script or region subtag in `en-419`"
    )),
    ("duplicate_foreign_language", validation_diagnostic(
        "metadata.foreign_languages[1].language", "duplicates a language already used"
    )),
    ("missing_main_language_abstract", validation_diagnostic(
        "metadata.main_language", "missing required field `abstract`."
    )),
    ("academic_work_missing_foreign_abstract", validation_diagnostic(
        "metadata.foreign_languages", "requires at least one foreign-language title and abstract"
    )),
)

API_FAILURES = (
    ("missing_document_metadata", validation_diagnostic(
        "metadata", "this argument is required; provide a dictionary."
    )),
    ("missing_authors", validation_diagnostic(
        "authors", "this argument is required; provide an array."
    )),
    ("foreign_text_invalid_language", validation_diagnostic(
        "language_tag", "invalid script or region subtag"
    )),
    ("invalid_title_weight", validation_diagnostic(
        "bold", "expected true or false, but received str."
    )),
    ("unknown_metadata_field", validation_diagnostic(
        "metadata", "unknown field `foreign_languags`"
    )),
    ("invalid_equation_placement", validation_diagnostic(
        "placement", "expected one of none, auto, top"
    )),
    ("invalid_equation_width_ratio", validation_diagnostic(
        "width", "width ratio must be greater than zero."
    )),
    ("invalid_equation_width_length", validation_diagnostic(
        "width", "width must be greater than zero."
    )),
    ("missing_terms_entries", validation_diagnostic(
        "entries", "this argument is required; provide an array."
    )),
    ("invalid_editorial_note_stroke_field", validation_diagnostic(
        "stroke", "unknown field `unknown`"
    )),
    ("invalid_editorial_note_stroke_cap", validation_diagnostic(
        "stroke.cap", "expected one of"
    )),
    ("missing_citation_key", validation_diagnostic(
        "key", "this argument is required; provide a Typst label"
    )),
    ("invalid_bibliography_element_title", validation_diagnostic(
        "title", "expected content or a string, but received int."
    )),
    ("invalid_citation_key_string", validation_diagnostic(
        "key", "expected a Typst label", "received str"
    )),
    ("invalid_citation_key_array", validation_diagnostic(
        "key", "expected a Typst label", "received array"
    )),
    ("invalid_links_color", validation_diagnostic(
        "color", "expected a Typst color, but received str."
    )),
    ("unknown_article_person_field", validation_diagnostic(
        "person", "unknown field `curriculm`"
    )),
    ("invalid_glossary_entry_field", validation_diagnostic(
        "entries[0]", "unknown field `shrot`"
    )),
    ("invalid_glossary_entry_group", validation_diagnostic(
        "entries[0].group", "expected a string, but received content"
    )),
    ("invalid_academic_person_gender", validation_diagnostic(
        "person.gender", "expected one of \"m\", \"f\""
    )),
    ("invalid_editorial_note_fill_type", validation_diagnostic(
        "fill", "expected a color, gradient, or tiling"
    )),
    ("invalid_editorial_note_stroke_thickness", validation_diagnostic(
        "stroke.thickness", "expected auto or a length"
    )),
    ("invalid_editorial_notes_unknown_parameter", compiler_diagnostic("unexpected argument")),
    ("invalid_editorial_notes_font_family", validation_diagnostic(
        "font_family", "expected a font-family string or an array of font-family strings"
    )),
    ("invalid_editorial_notes_display", validation_diagnostic(
        "visible", "expected true or false, but received str."
    )),
    ("invalid_approval_date_field", validation_diagnostic(
        "approval_date", "unknown field `yeer`"
    )),
    ("missing_abbreviation_key", validation_diagnostic(
        "entries[0]", "missing required field `key`"
    )),
)

EXPECTED_FAILURE_GROUPS = (
    ("metadata", METADATA_FAILURES),
    ("api", API_FAILURES),
)

VALIDATION_DIAGNOSTIC_PATTERN = re.compile(
    r"error:\s+panicked with:\s+Invalid argument `(?P<path>[^`]+)`: (?P<reason>[^\r\n]+)"
)
VALIDATION_PATH_PATTERN = re.compile(
    r"[A-Za-z_][A-Za-z0-9_-]*(?:\[\d+\])?(?:\.[A-Za-z_][A-Za-z0-9_-]*(?:\[\d+\])?)*"
)
COMPILER_ERROR_PATTERN = re.compile(r"^error:\s*(?P<message>.+)$", re.MULTILINE)


def inspect_expected_diagnostic(
    diagnostic: str, expectation: ExpectedDiagnostic
) -> tuple[Optional[dict[str, str]], Optional[str]]:
    """Check diagnostic structure, argument path, and stable corrective wording."""
    if expectation.kind == "validation":
        match = VALIDATION_DIAGNOSTIC_PATTERN.search(diagnostic)
        if match is None:
            return None, (
                "expected a Quati validation diagnostic shaped as "
                "`Invalid argument <path>: <reason>`"
            )
        validation_path = match.group("path")
        message = match.group("reason").strip()
        observed = {
            "kind": expectation.kind,
            "validation_path": validation_path,
            "message": message,
        }
        if VALIDATION_PATH_PATTERN.fullmatch(validation_path) is None:
            return observed, f"diagnostic contains an invalid argument path: {validation_path!r}"
        if (
            expectation.validation_path is not None
            and validation_path != expectation.validation_path
        ):
            return observed, (
                f"expected argument path {expectation.validation_path!r}, "
                f"received {validation_path!r}"
            )
    else:
        match = COMPILER_ERROR_PATTERN.search(diagnostic)
        if match is None:
            return None, "expected a native Typst compiler error diagnostic"
        validation_path = ""
        message = match.group("message").strip()

    missing_fragments = [
        fragment for fragment in expectation.fragments if fragment not in message
    ]
    if missing_fragments:
        return (
            {"kind": expectation.kind, "validation_path": validation_path, "message": message},
            "diagnostic message is missing expected fragment(s): "
            + "; ".join(repr(fragment) for fragment in missing_fragments),
        )

    return (
        {"kind": expectation.kind, "validation_path": validation_path, "message": message},
        None,
    )


def run(
    command: Sequence[object], *, capture: bool = False, check: bool = True
) -> subprocess.CompletedProcess[str]:
    printable = " ".join(str(part) for part in command)
    print(f"\n$ {printable}", flush=True)
    try:
        return subprocess.run(
            [str(part) for part in command],
            cwd=ROOT,
            check=check,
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


def verify_python_tools() -> None:
    """Run standard-library tests for project scripts and verify generated CSL."""
    run(
        (
            sys.executable, "-m", "unittest", "discover",
            "-s", "tests", "-p", "test_*.py", "-v",
        )
    )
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
    expectation: ExpectedDiagnostic,
) -> dict[str, object]:
    """Compile one invalid-input fixture and record, rather than raise, mismatches."""
    try:
        display_source = source.relative_to(ROOT).as_posix()
    except ValueError:
        display_source = str(source)

    diagnostic_path.parent.mkdir(parents=True, exist_ok=True)
    output_pdf = diagnostic_path.with_suffix(".pdf")
    diagnostic_path.unlink(missing_ok=True)
    output_pdf.unlink(missing_ok=True)

    if not source.is_file():
        failure = f"registered invalid-input fixture does not exist: {display_source}"
        diagnostic_path.write_text(failure + "\n", encoding="utf-8")
        return {
            "name": source.stem,
            "source": display_source,
            "diagnostic": (
                diagnostic_path.relative_to(ROOT).as_posix()
                if diagnostic_path.is_relative_to(ROOT)
                else str(diagnostic_path)
            ),
            "expected": {
                "kind": expectation.kind,
                "validation_path": expectation.validation_path,
                "fragments": list(expectation.fragments),
            },
            "actual": None,
            "passed": False,
            "failure": failure,
        }

    command = build_typst_compile_command(
        typst, package_path, source, output_pdf, creation_timestamp
    )
    printable = " ".join(str(part) for part in command)
    print(f"\n$ {printable} [expected failure]", flush=True)
    result = run(command, capture=True, check=False)
    diagnostic = result.stdout or ""
    diagnostic_path.write_text(diagnostic, encoding="utf-8")
    if result.returncode != 0:
        output_pdf.unlink(missing_ok=True)

    observed: Optional[dict[str, str]] = None
    failure: Optional[str] = None
    if result.returncode == 0:
        output_pdf.unlink(missing_ok=True)
        failure = f"invalid-input fixture unexpectedly compiled: {display_source}"
    else:
        observed, failure = inspect_expected_diagnostic(diagnostic, expectation)

    display_diagnostic = (
        diagnostic_path.relative_to(ROOT).as_posix()
        if diagnostic_path.is_relative_to(ROOT)
        else str(diagnostic_path)
    )
    if failure is None:
        print(f"Inspected {display_diagnostic}.")
    else:
        print(f"DIAGNOSTIC MISMATCH: {display_source}: {failure}", flush=True)
        print(f"Compiler output saved to {display_diagnostic}.", flush=True)

    return {
        "name": source.stem,
        "source": display_source,
        "diagnostic": display_diagnostic,
        "expected": {
            "kind": expectation.kind,
            "validation_path": expectation.validation_path,
            "fragments": list(expectation.fragments),
        },
        "actual": observed,
        "passed": failure is None,
        "failure": failure,
    }


def inspect_pdf_artifacts(outputs: list[dict[str, object]]) -> dict[str, dict[str, object]]:
    """Validate that each compilation produced a readable, non-empty PDF artifact."""
    pymupdf = require_pdf_inspector()
    inspected: dict[str, dict[str, object]] = {}

    for item in outputs:
        name = str(item["name"])
        path = Path(str(item["output"]))
        if not path.is_absolute():
            path = ROOT / path
        if not path.is_file():
            raise TestFailure(f"missing generated PDF artifact: {path}")

        try:
            with pymupdf.open(path) as document:
                if document.page_count < 1:
                    raise TestFailure(f"generated PDF has no pages: {name}")

                page_sizes = []
                text_characters = 0
                link_annotations = 0
                for page in document:
                    text_characters += len(page.get_text("text").strip())
                    page_sizes.append(
                        {
                            "width": round(float(page.rect.width), 2),
                            "height": round(float(page.rect.height), 2),
                        }
                    )
                    link_annotations += len(page.get_links())

                if text_characters == 0:
                    raise TestFailure(f"generated PDF contains no extractable text: {name}")

                bookmarks = document.get_toc()
                if name.startswith("supplementary_material_"):
                    bookmark_titles = [entry[1] for entry in bookmarks]
                    required_bookmark_titles_by_example = {
                        "supplementary_material_defaults": (
                            "APÊNDICE A — Instrumento de coleta",
                            "APÊNDICE B — Questionário complementar",
                            "ANEXO A — Documento de referência",
                            "ANEXO B — Norma consultada",
                        ),
                        "supplementary_material_slides_24pt": (
                            "APÊNDICE — Presentation handout",
                            "ANEXO — Reference document",
                        ),
                        # The fixture has two annexes; the long reference is A and the following reference is B.
                        "supplementary_material_academic_work": (
                            "APÊNDICE A — Instrumento de coleta",
                            "ANEXO A — Documento longo de referência",
                            "ANEXO B — Documento de referência",
                        ),
                        "supplementary_material_article": (
                            "APÊNDICE A — Instrumento de coleta",
                            "ANEXO A — Documento de referência",
                        ),
                    }
                    required_bookmark_titles = required_bookmark_titles_by_example[name]
                    missing_bookmark_titles = [
                        title for title in required_bookmark_titles if title not in bookmark_titles
                    ]
                    if missing_bookmark_titles:
                        raise TestFailure(
                            f"{name} is missing supplementary-material PDF bookmarks: "
                            + "; ".join(missing_bookmark_titles)
                        )

                    visible_text = "\n".join(page.get_text("text") for page in document)
                    normalized_visible_text = " ".join(visible_text.split()).casefold()
                    for title in required_bookmark_titles:
                        searchable_title = " ".join(title.split()).casefold()
                        if searchable_title not in normalized_visible_text:
                            raise TestFailure(
                                f"supplementary heading {title!r} is absent from visible PDF text"
                            )
                    if name == "supplementary_material_defaults":
                        def locate_unique_text(text: str):
                            matches = [
                                (page_number, rectangle)
                                for page_number, page in enumerate(document)
                                for rectangle in page.search_for(text)
                            ]
                            if len(matches) != 1:
                                raise TestFailure(
                                    f"expected exactly one visible occurrence of {text!r}, "
                                    f"found {len(matches)}"
                                )
                            return matches[0]

                        page_of_control_heading, control_heading = locate_unique_text("Conteúdo principal")
                        page_of_control_body, control_body = locate_unique_text("Este exemplo demonstra")
                        page_of_appendix_heading, appendix_heading = locate_unique_text("Instrumento de coleta")
                        page_of_appendix_body, appendix_body = locate_unique_text("Conteúdo do primeiro apêndice.")
                        page_of_annex_heading, annex_heading = locate_unique_text("Documento de referência")
                        page_of_annex_body, annex_body = locate_unique_text("Conteúdo do primeiro anexo.")

                        if page_of_control_heading != page_of_control_body:
                            raise TestFailure("control heading and paragraph must fit on the same page")
                        if page_of_appendix_heading != page_of_appendix_body:
                            raise TestFailure("appendix heading and paragraph must fit on the same page")
                        if page_of_annex_heading != page_of_annex_body:
                            raise TestFailure("annex heading and paragraph must fit on the same page")

                        control_gap = control_body.y0 - control_heading.y1
                        appendix_gap = appendix_body.y0 - appendix_heading.y1
                        annex_gap = annex_body.y0 - annex_heading.y1
                        if abs(appendix_gap - control_gap) > 2.0 or abs(annex_gap - control_gap) > 2.0:
                            raise TestFailure(
                                "supplementary-material heading changes the active flow spacing: "
                                f"control={control_gap:.2f}pt, appendix={appendix_gap:.2f}pt, "
                                f"annex={annex_gap:.2f}pt"
                            )
                    extra_metrics = {}

                elif name == "academic_work":
                    def locate_occurrence(text: str, occurrence: str = "last"):
                        matches = [
                            (page_number, rectangle)
                            for page_number, page in enumerate(document)
                            for rectangle in page.search_for(text)
                        ]
                        if not matches:
                            raise TestFailure(f"could not find {text!r} in the academic-work PDF")
                        return matches[0] if occurrence == "first" else matches[-1]

                    def locate_on_page(page_number: int, text: str, occurrence: str = "first"):
                        matches = document[page_number].search_for(text)
                        if not matches:
                            raise TestFailure(
                                f"could not find {text!r} on academic-work PDF page {page_number + 1}"
                            )
                        matches.sort(key=lambda rectangle: (rectangle.y0, rectangle.x0))
                        return matches[0] if occurrence == "first" else matches[-1]

                    heading_spacing_pt: dict[str, float] = {}

                    def assert_one_line_interval(
                        label: str,
                        preceding_text: str,
                        following_text: str,
                        preceding_occurrence: str = "last",
                        following_occurrence: str = "last",
                    ) -> None:
                        page_before, rectangle_before = locate_occurrence(
                            preceding_text,
                            preceding_occurrence,
                        )
                        page_after, rectangle_after = locate_occurrence(
                            following_text,
                            following_occurrence,
                        )
                        if page_before != page_after:
                            raise TestFailure(
                                f"{label}: expected adjacent content on one page, found pages "
                                f"{page_before + 1} and {page_after + 1}"
                            )
                        gap = rectangle_after.y0 - rectangle_before.y1
                        heading_spacing_pt[label] = round(gap, 2)
                        if not 3.0 <= gap <= 8.0:
                            raise TestFailure(
                                f"{label}: expected one 1.5-line interval (3–8 pt visible glyph gap), "
                                f"found {gap:.2f} pt"
                            )

                    def assert_heading_followed_by(
                        label: str,
                        heading_text: str,
                        following_text: str,
                        heading_occurrence: str = "last",
                        heading_last_line_text: str = None,
                        following_occurrence: str = "first",
                    ) -> None:
                        page_number, heading_rectangle = locate_occurrence(
                            heading_text,
                            heading_occurrence,
                        )
                        if heading_last_line_text is not None:
                            heading_rectangle = locate_on_page(
                                page_number,
                                heading_last_line_text,
                                occurrence="first",
                            )
                        following_rectangle = locate_on_page(
                            page_number,
                            following_text,
                            occurrence=following_occurrence,
                        )
                        gap = following_rectangle.y0 - heading_rectangle.y1
                        heading_spacing_pt[label] = round(gap, 2)
                        if not 3.0 <= gap <= 8.0:
                            raise TestFailure(
                                f"{label}: expected one 1.5-line interval (3–8 pt visible glyph gap), "
                                f"found {gap:.2f} pt"
                            )

                    # NBR 14724:2024 §5.2.2 separates section titles from adjacent text by 1.5-line spacing; weak page breaks suppress the pre-title gap on a fresh page, and unnumbered titles follow the active-flow rhythm by project convention.
                    for label, heading_text, following_text, occurrence in (
                        ("errata", "ERRATA", "Lorem ipsum dolor sit amet", "first"),
                        ("acknowledgements", "AGRADECIMENTOS", "Agradecemos ao Grupo de Educação Tutorial", "first"),
                        ("abstract_pt", "RESUMO", "Este exemplo apresenta o uso do quati-abnt", "first"),
                        ("abstract_en", "ABSTRACT", "This example presents the use of the quati-abnt", "first"),
                        ("illustration_list", "LISTA DE ILUSTRAÇÕES", "Texto 1", "first"),
                        ("table_list", "LISTA DE TABELAS", "Tabela 1", "first"),
                        ("abbreviation_list", "LISTA DE ABREVIATURAS E SIGLAS", "COMPUTAÇÃO", "first"),
                        ("symbol_list", "LISTA DE SÍMBOLOS", "∅", "first"),
                        ("contents", "SUMÁRIO", "1 INTRODUÇÃO", "first"),
                        ("references", "REFERÊNCIAS", "NORMAS DE APRESENTAÇÃO TABULAR", "last"),
                        ("glossary", "GLOSSÁRIO", "COMPUTAÇÃO", "last"),
                        ("main_section", "1.1 REQUISITOS", "É necessário instalar as seguintes fontes", "last"),
                        ("section_3_1", "3.1 CITAÇÕES", "Para incluir uma citação direta", "last"),
                        ("tertiary_heading", "3.1.1 Citação curta", "A ABNT determina que uma citação curta", "last"),
                        ("quaternary_heading", "3.1.1.1 Exemplo", "No livro “O que eu vi, o que nós veremos”", "last"),
                        ("subsection", "4.1 ALÍNEAS", "Alíneas são uma forma de dividir", "last"),
                        ("subsection_after_subsection", "4 RESULTADOS", "4.1 ALÍNEAS", "last"),
                        ("footnote_section", "4.2 NOTAS DE RODAPÉ", "Para incluir uma nota de rodapé", "last"),
                        ("monospaced_section", "4.3 TEXTO MONO-ESPAÇADO", "Para inserir texto mono-espaçado", "last"),
                        ("figure_heading", "3.2.4.1 Figura", "Uma figura deve ser inserida", "last"),
                        ("board_heading", "3.2.4.2 Quadro", "Um quadro se trata de uma tabela", "last"),
                        ("final_section", "5 CONSIDERAÇÕES FINAIS", "5.1 APÊNDICES E ANEXOS", "last"),
                        ("supplementary_section", "5.1 APÊNDICES E ANEXOS", "Para elaborar um apêndice ou um anexo", "last"),
                        ("annex", "ANEXO A", "Lorem ipsum dolor sit amet", "last"),
                    ):
                        assert_heading_followed_by(
                            label,
                            heading_text,
                            following_text,
                            heading_occurrence=occurrence,
                        )

                    # Appendix titles can wrap, so compare the final title line with the first body line.
                    assert_heading_followed_by(
                        "appendix",
                        "APÊNDICE A",
                        "Lorem ipsum dolor sit amet",
                        heading_occurrence="last",
                        heading_last_line_text="DOLORE MAGNAM ALIQUAM QUAERAT",
                        following_occurrence="last",
                    )

                    # NBR 14724:2024 §5.2.3 centers appendix and annex titles.
                    content_area_center = (85.04 + (page_sizes[0]["width"] - 56.69)) / 2
                    for label, title, body_text in (
                        ("appendix", "APÊNDICE A", "Lorem ipsum dolor sit amet"),
                        ("annex", "ANEXO A", "Lorem ipsum dolor sit amet"),
                    ):
                        page_number, title_anchor = locate_occurrence(title, "last")
                        body_rectangle = locate_on_page(
                            page_number,
                            body_text,
                            occurrence="last" if label == "appendix" else "first",
                        )
                        heading_lines = []
                        for block_data in document[page_number].get_text("dict")["blocks"]:
                            for line_data in block_data.get("lines", []):
                                line_rectangle = pymupdf.Rect(line_data["bbox"])
                                if (
                                    line_rectangle.y0 >= title_anchor.y0 - 1
                                    and line_rectangle.y1 <= body_rectangle.y0
                                ):
                                    line_text = "".join(
                                        span["text"] for span in line_data.get("spans", [])
                                    ).strip()
                                    if line_text:
                                        heading_lines.append(line_rectangle)
                        if not heading_lines:
                            raise TestFailure(f"could not inspect {label} title lines")
                        for line_rectangle in heading_lines:
                            line_center = (line_rectangle.x0 + line_rectangle.x1) / 2
                            if abs(line_center - content_area_center) > 2.0:
                                raise TestFailure(
                                    f"{label} title line is not centered: center={line_center:.2f}pt, "
                                    f"expected={content_area_center:.2f}pt"
                                )

                    # Check the space before and after subsections.
                    assert_one_line_interval(
                        "before_subsection",
                        "NBR 15287:2025",
                        "1.1 REQUISITOS",
                        preceding_occurrence="last",
                        following_occurrence="last",
                    )
                    assert_one_line_interval(
                        "before_footnote_section",
                        "b) alínea 2.",
                        "4.2 NOTAS DE RODAPÉ",
                        preceding_occurrence="last",
                        following_occurrence="last",
                    )
                    extra_metrics = {"heading_spacing_pt": heading_spacing_pt}

                else:
                    extra_metrics = {}

                inspected[name] = {
                    "path": str(path),
                    "page_count": document.page_count,
                    "text_characters": text_characters,
                    "page_sizes_pt": page_sizes,
                    "link_annotations": link_annotations,
                    "bookmarks": len(bookmarks),
                    **extra_metrics,
                }
        except Exception as error:
            if isinstance(error, TestFailure):
                raise
            raise TestFailure(f"cannot read generated PDF artifact {name}: {error}") from error

    print(f"Validated {len(inspected)} generated PDF artifacts with PyMuPDF.")
    return inspected


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Compile API fixtures and document templates; validate the generated artifacts."
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=ROOT / ".build" / "phase-2",
        help="directory for generated PDFs, diagnostics, and verification manifest (default: .build/phase-2)",
    )
    parser.add_argument(
        "--python-only",
        "--csl-only",
        dest="python_only",
        action="store_true",
        help="run Python tool tests and generated-CSL checks without requiring Typst or compiling PDFs",
    )
    args = parser.parse_args()

    try:
        manifest = load_manifest()
        verify_python(manifest)
        verify_python_tools()
        if args.python_only:
            print("Python tool tests passed; skipped Typst and PDF artifact compilation.")
            return 0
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

            # Most documents under tests/examples are manual examples; the artifact suite compiles selected layout regressions reported by maintainers.
            fixtures = (
                ("api_validated_arguments", ROOT / "tests" / "fixtures" / "api" / "validated_arguments.typ"),
                ("academic_person_validation", ROOT / "tests" / "fixtures" / "api" / "academic_person_validation.typ"),
                ("terms_optional_none_fields", ROOT / "tests" / "fixtures" / "api" / "terms_optional_none_fields.typ"),
                ("editorial_note_prefix_validation", ROOT / "tests" / "fixtures" / "api" / "editorial_note_prefix_validation.typ"),
                ("foreign_text_default_language", ROOT / "tests" / "fixtures" / "api" / "foreign_text_default_language.typ"),
                ("validation_helpers_output", ROOT / "tests" / "fixtures" / "api" / "validation_helpers_output.typ"),
                ("document_metadata_validator_output", ROOT / "tests" / "fixtures" / "api" / "document_metadata_validator_output.typ"),
                ("page_count_exclusion_spans_multiple_pages", ROOT / "tests" / "fixtures" / "api" / "page_count_exclusion_spans_multiple_pages.typ"),
                ("prose_citation_label", ROOT / "tests" / "fixtures" / "api" / "prose_citation_label.typ"),
                ("api_bibliography_configure", ROOT / "tests" / "fixtures" / "api" / "bibliography_configure.typ"),
                ("quotes_and_explanatory_notes", ROOT / "tests" / "fixtures" / "api" / "quotes_and_explanatory_notes.typ"),
                ("quotes_article_profile_spacing", ROOT / "tests" / "examples" / "quotes" / "article_profile_spacing.typ"),
                ("quotes_epigraph_style", ROOT / "tests" / "examples" / "quotes" / "epigraph_style.typ"),
                ("footnotes_defaults", ROOT / "tests" / "examples" / "footnotes" / "defaults.typ"),
                ("footnotes_continuous_numbering", ROOT / "tests" / "examples" / "footnotes" / "continuous_at_first_level_heading.typ"),
                ("footnotes_slides_24pt", ROOT / "tests" / "examples" / "footnotes" / "slides_24pt.typ"),
                ("footnotes_links_compatibility", ROOT / "tests" / "examples" / "footnotes" / "links_compatibility.typ"),
                ("metadata_single_abstract", ROOT / "tests" / "fixtures" / "metadata" / "single_abstract.typ"),
                ("metadata_multiple_languages", ROOT / "tests" / "fixtures" / "metadata" / "multiple_languages.typ"),
                ("supplementary_material_defaults", ROOT / "tests" / "examples" / "supplementary_material" / "defaults.typ"),
                ("supplementary_material_slides_24pt", ROOT / "tests" / "examples" / "supplementary_material" / "slides_24pt.typ"),
                ("supplementary_material_academic_work", ROOT / "tests" / "examples" / "supplementary_material" / "academic_work.typ"),
                ("supplementary_material_article", ROOT / "tests" / "examples" / "supplementary_material" / "article.typ"),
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

            rejected: list[dict[str, object]] = []
            for group_name, expectations in EXPECTED_FAILURE_GROUPS:
                for name, expectation in expectations:
                    source = ROOT / "tests" / "fixtures" / f"invalid_{group_name}" / f"{name}.typ"
                    diagnostic = (
                        output_dir / "expected-failures" / group_name / f"{name}.txt"
                    )
                    rejected.append(
                        compile_expected_failure(
                            "typst",
                            package_path,
                            source,
                            diagnostic,
                            creation_timestamp,
                            expectation,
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
            "pdf_artifact_validation": artifacts,
            "expected_failures": rejected,
        }
        manifest_output = output_dir / "verification.json"
        manifest_output.write_text(
            json.dumps(verification, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        failed_diagnostics = [item for item in rejected if not item["passed"]]
        if failed_diagnostics:
            print(
                f"\n{len(failed_diagnostics)} of {len(rejected)} expected-failure fixtures "
                "did not match their diagnostic contract:",
                file=sys.stderr,
            )
            for item in failed_diagnostics:
                print(
                    f"- {item['source']}: {item['failure']}\n"
                    f"  diagnostic: {item['diagnostic']}",
                    file=sys.stderr,
                )
            print(f"Diagnostic report: {manifest_output}", file=sys.stderr)
            return 1

        print(f"\nAll PDF artifacts and {len(rejected)} expected compiler diagnostics passed. Report: {manifest_output}")
        print("Module examples under tests/examples are intentionally excluded; compile and review them manually.")
        return 0
    except (TestFailure, KeyError, ValueError) as error:
        print(f"\nVALIDATION FAILED: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
