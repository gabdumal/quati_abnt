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



def verify_metadata_title_contract() -> None:
    """Check the source-level single semantic title and shared heading contract."""
    common_template = (ROOT / "src" / "common" / "template.typ").read_text(encoding="utf-8")
    article_opening = (ROOT / "src" / "article" / "components" / "opening.typ").read_text(encoding="utf-8")
    academic_title_page = (
        ROOT / "src" / "academic_work" / "pages" / "pre_textual" / "title_page.typ"
    ).read_text(encoding="utf-8")
    article_profile = (ROOT / "src" / "article" / "template.typ").read_text(encoding="utf-8")
    academic_profile = (ROOT / "src" / "academic_work" / "template.typ").read_text(encoding="utf-8")

    canonical_set = "set document(title: get_title_content(document_metadata.main_title))"
    if common_template.count(canonical_set) != 1:
        raise TestFailure("the common template must set the canonical document title exactly once")

    for label, source in (("article opening", article_opening), ("academic-work title page", academic_title_page)):
        if source.count("#title()") != 1:
            raise TestFailure(f"{label} must contain exactly one native #title() element")
        if "set document(" in source:
            raise TestFailure(f"{label} must not set or overwrite document metadata")
        if "document_metadata.translated_titles" not in source:
            raise TestFailure(f"{label} must render optional translated titles")

    for label, source in (("article profile", article_profile), ("academic-work profile", academic_profile)):
        if "show heading.where(level:" in source:
            raise TestFailure(f"{label} must not define profile-specific Seção/Subseção semantics")

    if "show heading.where(level:" not in common_template:
        raise TestFailure("the common template must own the shared Seção/Subseção heading semantics")
    print("Canonical title, translated-title, and shared heading source contracts passed.")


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
        verify_metadata_title_contract()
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
                ("missing_main_title", "document_metadata is missing the required `main_title` field."),
                ("empty_main_title", "document_metadata.main_title.text must not be empty."),
                ("duplicate_main_title_language", "duplicates a language already used by the main title"),
                ("empty_abstract_element_title", ".element_title must not be empty."),
                ("empty_keyword", "contains an empty keyword."),
                ("missing_abstract_language", "document_metadata.abstracts[0] is missing the required `language` field."),
                ("invalid_language_tag", "Invalid script subtag"),
                ("numeric_region_language_tag", "Invalid script or region subtag"),
                ("duplicate_translated_title_language", "duplicates a language"),
                ("duplicate_abstract_language", "duplicates an abstract language"),
                ("missing_main_language_abstract", "requires an abstract whose language matches"),
                ("empty_abstract_body", ".body must not be empty"),
                ("academic_work_missing_foreign_abstract", "requires at least one abstract in a language different"),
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
