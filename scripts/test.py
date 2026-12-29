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
from pathlib import Path
from typing import Sequence

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "tooling" / "toolchain.json"


class TestFailure(RuntimeError):
    pass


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
    result = run(command, capture=True, check=False)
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

                inspected[name] = {
                    "path": str(path),
                    "page_count": document.page_count,
                    "text_characters": text_characters,
                    "page_sizes_pt": page_sizes,
                    "link_annotations": link_annotations,
                    "bookmarks": len(document.get_toc()),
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

            # Most documents under tests/modules are manual examples; selected layout regressions
            # reported by maintainers are compiled here as part of the artifact suite.
            fixtures = (
                ("api_validated_arguments", ROOT / "tests" / "fixtures" / "api" / "validated_arguments.typ"),
                ("academic_person_validation", ROOT / "tests" / "fixtures" / "api" / "academic_person_validation.typ"),
                ("terms_optional_none_fields", ROOT / "tests" / "fixtures" / "api" / "terms_optional_none_fields.typ"),
                ("editorial_note_prefix_validation", ROOT / "tests" / "fixtures" / "api" / "editorial_note_prefix_validation.typ"),
                ("foreign_text_default_language", ROOT / "tests" / "fixtures" / "api" / "foreign_text_default_language.typ"),
                ("validation_helpers_output", ROOT / "tests" / "fixtures" / "api" / "validation_helpers_output.typ"),
                ("document_metadata_validator_output", ROOT / "tests" / "fixtures" / "api" / "document_metadata_validator_output.typ"),
                ("prose_citation_label", ROOT / "tests" / "fixtures" / "api" / "prose_citation_label.typ"),
                ("api_bibliography_configure", ROOT / "tests" / "fixtures" / "api" / "bibliography_configure.typ"),
                ("quotes_and_explanatory_notes", ROOT / "tests" / "fixtures" / "api" / "quotes_and_explanatory_notes.typ"),
                ("quotes_article_profile_spacing", ROOT / "tests" / "modules" / "quotes" / "article_profile_spacing.typ"),
                ("quotes_epigraph_style", ROOT / "tests" / "modules" / "quotes" / "epigraph_style.typ"),
                ("footnotes_defaults", ROOT / "tests" / "modules" / "footnotes" / "defaults.typ"),
                ("footnotes_continuous_numbering", ROOT / "tests" / "modules" / "footnotes" / "continuous_at_first_level_heading.typ"),
                ("footnotes_slides_24pt", ROOT / "tests" / "modules" / "footnotes" / "slides_24pt.typ"),
                ("footnotes_links_compatibility", ROOT / "tests" / "modules" / "footnotes" / "links_compatibility.typ"),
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
            "pdf_artifact_validation": artifacts,
            "expected_failures": rejected,
        }
        manifest_output = output_dir / "verification.json"
        manifest_output.write_text(
            json.dumps(verification, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        print(f"\nAll PDF artifacts and expected compiler diagnostics passed. Report: {manifest_output}")
        print("Module examples under tests/modules are intentionally excluded; compile and review them manually.")
        return 0
    except (TestFailure, KeyError, ValueError) as error:
        print(f"\nVALIDATION FAILED: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
