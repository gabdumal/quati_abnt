#!/usr/bin/env python3
"""Compile project Typst documents, optionally only the bibliography PDF."""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "tooling" / "toolchain.json"


class SmokeTestFailure(RuntimeError):
    """A required tool or document compilation failed."""


def run(command: tuple[object, ...], *, capture: bool = False) -> subprocess.CompletedProcess[str]:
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
        raise SmokeTestFailure(f"required command not found: {command[0]}") from error
    except subprocess.CalledProcessError as error:
        details = error.stdout or ""
        raise SmokeTestFailure(
            f"command failed with exit status {error.returncode}: {printable}\n{details}"
        ) from error


def load_manifest() -> dict:
    try:
        return json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise SmokeTestFailure(f"cannot read tooling/toolchain.json: {error}") from error


def verify_python(manifest: dict) -> None:
    required = tuple(int(part) for part in manifest["python_minimum"].split("."))
    if sys.version_info[: len(required)] < required:
        required_text = ".".join(str(part) for part in required)
        raise SmokeTestFailure(
            f"Python {required_text} or newer is required; found {sys.version.split()[0]}"
        )


def verify_generated_csl() -> None:
    run((sys.executable, "scripts/gen_prose_csl.py", "--check"))


def verify_typst(manifest: dict) -> None:
    result = run(("typst", "--version"), capture=True)
    output = (result.stdout or "").strip()
    expected = manifest["typst_version"]
    if expected not in output:
        raise SmokeTestFailure(
            f"Typst {expected} is required by tooling/toolchain.json; found {output!r}"
        )
    print(f"Using pinned Typst compiler {expected}.")


def verify_fonts(manifest: dict) -> None:
    result = run(("typst", "fonts"), capture=True)
    available = (result.stdout or "").casefold()
    required = manifest["fonts"].get("required_system", [])
    missing = [family for family in required if family.casefold() not in available]
    if missing:
        raise SmokeTestFailure(
            "Required project fonts were not found: " + ", ".join(missing)
            + ". Install them or expose them through TYPST_FONT_PATHS."
        )
    print(f"Found required font families: {', '.join(required)}.")


def stage_local_package(package_path: Path, package_version: str) -> None:
    package_root = package_path / "preview" / "quati-abnt" / package_version
    package_root.mkdir(parents=True, exist_ok=True)
    for name in ("src", "template"):
        shutil.copytree(ROOT / name, package_root / name, dirs_exist_ok=True)
    for name in ("typst.toml", "README.md", "LICENSE", "thumbnail.png"):
        source = ROOT / name
        if source.exists():
            shutil.copy2(source, package_root / name)


def compile_document(
    package_path: Path,
    source: Path,
    output: Path,
    creation_timestamp: int,
) -> None:
    if not source.is_file():
        raise SmokeTestFailure(f"smoke-test document does not exist: {source.relative_to(ROOT)}")

    output.parent.mkdir(parents=True, exist_ok=True)
    run((
        "typst",
        "compile",
        "--root",
        ROOT,
        "--package-path",
        package_path,
        "--creation-timestamp",
        str(creation_timestamp),
        source,
        output,
    ))

    if not output.is_file() or output.stat().st_size == 0:
        raise SmokeTestFailure(f"Typst did not produce a non-empty PDF: {output}")
    print(f"Created {output.relative_to(ROOT)} ({output.stat().st_size:,} bytes).")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Compile project Typst documents, optionally only the bibliography PDF."
    )
    parser.add_argument(
        "--only",
        choices=("all", "bibliography"),
        default="all",
        help="compile all smoke documents or only the BibLaTeX bibliography example",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=ROOT / ".build" / "smoke",
        help="directory for generated PDFs (default: .build/smoke)",
    )
    args = parser.parse_args()

    try:
        manifest = load_manifest()
        verify_python(manifest)
        verify_generated_csl()
        verify_typst(manifest)
        verify_fonts(manifest)

        output_dir = (
            args.output_dir.resolve()
            if args.output_dir.is_absolute()
            else (ROOT / args.output_dir).resolve()
        )
        creation_timestamp = int(os.environ.get("SOURCE_DATE_EPOCH", "0"))
        package_version = manifest["packages"]["@preview/quati-abnt"]
        all_documents = (
            ("citation_rules", ROOT / "tests" / "examples" / "bibliography" / "citation_rules.typ"),
            ("reference_rules", ROOT / "tests" / "examples" / "bibliography" / "reference_rules.typ"),
            ("bibliography_element_title", ROOT / "tests" / "examples" / "bibliography" / "element_title.typ"),
            ("article", ROOT / "template" / "article" / "main.typ"),
            ("academic_work", ROOT / "template" / "academic_work" / "main.typ"),
            (
                "academic_work_lists_no_outlined_entries",
                ROOT / "tests" / "examples" / "academic_work_lists" / "no_outlined_entries.typ",
            ),
            (
                "academic_work_outline_grid",
                ROOT / "tests" / "examples" / "academic_work_lists" / "outline_grid.typ",
            ),
            (
                "illustration_standalone_source",
                ROOT / "tests" / "examples" / "illustration" / "standalone_source.typ",
            ),
            (
                "illustration_show_rule_recursion",
                ROOT / "tests" / "examples" / "illustration" / "show_rule_recursion.typ",
            ),
            (
                "breakable_scoped_figures",
                ROOT / "tests" / "examples" / "breakable" / "scoped_figures.typ",
            ),
        )
        documents = (
            ("reference_rules", ROOT / "tests" / "examples" / "bibliography" / "reference_rules.typ"),
        ) if args.only == "bibliography" else all_documents

        with tempfile.TemporaryDirectory(prefix="quati-abnt-smoke-") as temporary:
            package_path = Path(temporary) / "package-path"
            stage_local_package(package_path, package_version)
            for name, source in documents:
                compile_document(
                    package_path,
                    source,
                    output_dir / f"{name}.pdf",
                    creation_timestamp,
                )

        print(
            "\nPDF compilation passed. Inspect the generated PDF against the "
            "corresponding ABNT examples; successful compilation alone does not "
            "establish normative conformity."
        )
        return 0
    except (SmokeTestFailure, KeyError, ValueError) as error:
        print(f"\nSMOKE TEST FAILED: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
