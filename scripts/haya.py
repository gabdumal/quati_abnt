#!/usr/bin/env python3
"""Inspect, audit, and render BibTeX/BibLaTeX data with Hayagriva's CLI."""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CSL = ROOT / "src" / "bibliography" / "bibliography_style.csl"
EXPECTED_HAYAGRIVA = "0.10.1"
INPUT_FORMATS = ("biblatex", "bibtex", "yaml")


class HayaError(RuntimeError):
    """Raised when an investigation command cannot be completed."""


@dataclass(frozen=True)
class BibEntry:
    key: str
    entry_type: str
    fields: dict[str, str]


def _skip_comment_and_space(source: str, position: int) -> int:
    while position < len(source):
        if source[position].isspace():
            position += 1
        elif source[position] == "%":
            newline = source.find("\n", position)
            position = len(source) if newline < 0 else newline + 1
        else:
            break
    return position


def _read_entry_body(source: str, position: int, opening: str) -> tuple[str, int]:
    brace_depth = 0
    paren_depth = 0
    quoted = False
    body_start = position + 1
    cursor = body_start

    while cursor < len(source):
        character = source[cursor]
        if character == "\\":
            cursor += 2
            continue
        if character == "%" and not quoted and brace_depth == 0:
            newline = source.find("\n", cursor)
            cursor = len(source) if newline < 0 else newline + 1
            continue
        if character == '"' and brace_depth == 0:
            quoted = not quoted
        elif not quoted:
            if character == "{":
                brace_depth += 1
            elif character == "}" and brace_depth:
                brace_depth -= 1
            elif opening == "(" and brace_depth == 0:
                if character == "(":
                    paren_depth += 1
                elif character == ")":
                    if paren_depth:
                        paren_depth -= 1
                    else:
                        return source[body_start:cursor], cursor + 1
            elif opening == "{" and character == "}" and brace_depth == 0:
                return source[body_start:cursor], cursor + 1
        cursor += 1

    raise HayaError(f"unterminated BibTeX entry beginning at character {position}")


def _strip_comments(source: str) -> str:
    """Replace top-level BibTeX comments with spaces, preserving offsets."""
    characters = list(source)
    brace_depth = 0
    quoted = False
    cursor = 0

    while cursor < len(source):
        character = source[cursor]
        if character == "\\":
            cursor += 2
            continue
        if character == '"' and brace_depth == 0:
            quoted = not quoted
        elif not quoted:
            if character == "{":
                brace_depth += 1
            elif character == "}" and brace_depth:
                brace_depth -= 1
            elif character == "%" and brace_depth == 0:
                newline = source.find("\n", cursor)
                end = len(source) if newline < 0 else newline
                for index in range(cursor, end):
                    characters[index] = " "
                cursor = end
        cursor += 1

    return "".join(characters)


def _split_top_level(source: str, delimiter: str) -> list[str]:
    parts: list[str] = []
    start = 0
    brace_depth = 0
    paren_depth = 0
    quoted = False
    cursor = 0

    while cursor < len(source):
        character = source[cursor]
        if character == "\\":
            cursor += 2
            continue
        if character == '"' and brace_depth == 0:
            quoted = not quoted
        elif not quoted:
            if character == "{":
                brace_depth += 1
            elif character == "}" and brace_depth:
                brace_depth -= 1
            elif brace_depth == 0:
                if character == "(":
                    paren_depth += 1
                elif character == ")" and paren_depth:
                    paren_depth -= 1
                elif character == delimiter and paren_depth == 0:
                    parts.append(source[start:cursor])
                    start = cursor + 1
        cursor += 1

    parts.append(source[start:])
    return parts


def _field_assignment(part: str) -> tuple[str, str] | None:
    parts = _split_top_level(part, "=")
    if len(parts) < 2:
        return None
    field_name = parts[0].strip().casefold()
    if not re.fullmatch(r"[a-z][a-z0-9_-]*", field_name):
        return None
    value = "=".join(parts[1:]).strip()
    return field_name, value


def parse_bib_entries(source: str) -> list[BibEntry]:
    """Read entry keys and field names while respecting nested BibTeX values."""
    entries: list[BibEntry] = []
    cursor = 0

    while cursor < len(source):
        cursor = _skip_comment_and_space(source, cursor)
        marker = source.find("@", cursor)
        if marker < 0:
            break
        cursor = marker + 1
        match = re.match(r"\s*([A-Za-z]+)\s*([({])", source[cursor:])
        if not match:
            continue
        entry_type = match.group(1).casefold()
        opening = match.group(2)
        body_start = cursor + match.end() - 1
        body, cursor = _read_entry_body(source, body_start, opening)

        if entry_type in {"comment", "preamble", "string"}:
            continue
        parts = _split_top_level(_strip_comments(body), ",")
        key = parts[0].strip() if parts else ""
        if not key:
            continue
        fields: dict[str, str] = {}
        for part in parts[1:]:
            assignment = _field_assignment(part)
            if assignment:
                fields[assignment[0]] = assignment[1]
        entries.append(BibEntry(key=key, entry_type=entry_type, fields=fields))

    return entries


def _hayagriva_executable() -> str:
    executable = shutil.which("hayagriva")
    if not executable:
        raise HayaError(
            "Hayagriva CLI was not found. Install version 0.10.1 with "
            "`cargo install hayagriva --version 0.10.1 --features cli`."
        )
    return executable


def _run_hayagriva(arguments: Iterable[str], *, capture: bool = False) -> str:
    command = [_hayagriva_executable(), *arguments]
    try:
        result = subprocess.run(
            command,
            cwd=ROOT,
            check=True,
            text=True,
            stdout=subprocess.PIPE if capture else None,
            stderr=subprocess.STDOUT if capture else None,
        )
    except subprocess.CalledProcessError as error:
        details = error.stdout or ""
        raise HayaError(
            f"Hayagriva exited with status {error.returncode}: {' '.join(command)}"
            + (f"\n{details}" if details else "")
        ) from error
    except OSError as error:
        raise HayaError(f"could not run Hayagriva: {error}") from error
    return result.stdout or "" if capture else ""


def _check_version() -> str:
    output = _run_hayagriva(["--version"], capture=True).strip()
    match = re.search(r"\b(\d+\.\d+\.\d+)\b", output)
    version = match.group(1) if match else output
    if version != EXPECTED_HAYAGRIVA:
        print(
            f"Warning: CLI version {version!r} differs from the {EXPECTED_HAYAGRIVA} "
            "version embedded in the pinned Typst compiler; results may differ.",
            file=sys.stderr,
        )
    return version


def _validate_bibliography(path: Path) -> Path:
    resolved = path.expanduser().resolve()
    if not resolved.is_file():
        raise HayaError(f"bibliography file not found: {path}")
    return resolved


def _global_arguments(
    input_format: str, bibliography: Path, key: str | None = None
) -> list[str]:
    arguments = ["--format", input_format]
    if key:
        arguments.extend(("--key", key))
    arguments.append(str(bibliography))
    return arguments


def inspect(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    _check_version()
    output = _run_hayagriva(
        _global_arguments(args.input_format, bibliography, args.key), capture=True
    )
    if not output.strip() or output.strip() == "{}":
        raise HayaError(f"entry key not found: {args.key}")
    print(output, end="" if output.endswith("\n") else "\n")
    return 0


def _yaml_type_map(yaml_output: str) -> list[tuple[str, str]]:
    result: list[tuple[str, str]] = []
    current_key: str | None = None
    for line in yaml_output.splitlines():
        if line and not line[0].isspace() and line.rstrip().endswith(":"):
            current_key = line.rstrip()[:-1]
        elif current_key and line.startswith("  type:"):
            result.append((current_key, line.partition(":")[2].strip()))
            current_key = None
    return result


def _parsed_date(yaml_output: str) -> str | None:
    match = re.search(r"(?m)^  date:\s*(.*?)\s*$", yaml_output)
    return match.group(1) if match else None


def audit(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    entries = parse_bib_entries(bibliography.read_text(encoding="utf-8"))
    if not entries:
        raise HayaError(f"no BibTeX/BibLaTeX entries were found in {bibliography}")

    version = _check_version()
    print(f"Hayagriva CLI: {version} (expected {EXPECTED_HAYAGRIVA})")
    print(f"Bibliography: {bibliography}")
    print(f"Source entries: {len(entries)}")

    warnings: list[tuple[str, str]] = []
    month_entries: list[BibEntry] = []
    for entry in entries:
        if "page" in entry.fields and "pages" not in entry.fields:
            warnings.append(
                (entry.key, "uses `page` without `pages`; inspect the parsed field mapping")
            )
        if "organization" in entry.fields:
            warnings.append(
                (
                    entry.key,
                    "uses `organization`; inspect whether the entry type maps it as intended",
                )
            )
        if "month" in entry.fields and "date" not in entry.fields:
            month_entries.append(entry)

    for entry in month_entries:
        parsed = _run_hayagriva(
            _global_arguments(args.input_format, bibliography, entry.key), capture=True
        )
        date_value = _parsed_date(parsed)
        if date_value is None:
            warnings.append(
                (entry.key, "source has `month` but Hayagriva produced no top-level `date`")
            )
        elif "-" not in date_value:
            warnings.append(
                (
                    entry.key,
                    (
                        f"source has `month`, but parsed date is only {date_value!r}; "
                        "month may be lost"
                    ),
                )
            )

    print("\nSource-level mapping checks:")
    if warnings:
        for key, message in warnings:
            print(f"  WARNING  {key}: {message}")
    else:
        print("  No known mapping watchpoints found.")

    parsed_all = _run_hayagriva(
        _global_arguments(args.input_format, bibliography), capture=True
    )
    type_map = _yaml_type_map(parsed_all)
    print("\nHayagriva entry-type mapping:")
    for key, mapped_type in type_map:
        print(f"  {key}: {mapped_type}")
    if not type_map:
        print("  No entry types were identified in Hayagriva's YAML output.")
    print("\nAudit note: warnings are diagnostic hints, not BibLaTeX or ABNT compliance errors.")
    return 0


def render(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    style = args.csl.expanduser().resolve()
    if not style.is_file():
        raise HayaError(f"CSL file not found: {args.csl}")
    if args.kind == "citation" and args.keys == "all":
        raise HayaError(
            "citation rendering requires explicit key(s); `all` is valid only for references"
        )
    _check_version()

    arguments = ["--format", args.input_format, str(bibliography)]
    if args.keys != "all":
        if args.kind == "reference":
            arguments = ["--format", args.input_format, "--key", args.keys, str(bibliography)]
        else:
            arguments.extend(("cite", "--key", args.keys, "--csl", str(style)))
            _run_hayagriva(arguments)
            return 0
    arguments.extend(("reference", "--csl", str(style), "-n"))
    _run_hayagriva(arguments)
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)

    inspect_parser = subparsers.add_parser(
        "inspect", help="print Hayagriva's parsed YAML for one entry"
    )
    inspect_parser.add_argument("bibliography", type=Path)
    inspect_parser.add_argument("key", help="BibTeX entry key")
    inspect_parser.add_argument(
        "--format", dest="input_format", choices=INPUT_FORMATS, default="biblatex"
    )
    inspect_parser.set_defaults(handler=inspect)

    audit_parser = subparsers.add_parser(
        "audit", help="check source-field watchpoints and type mappings"
    )
    audit_parser.add_argument("bibliography", type=Path)
    audit_parser.add_argument(
        "--format", dest="input_format", choices=("biblatex", "bibtex"), default="biblatex"
    )
    audit_parser.set_defaults(handler=audit)

    render_parser = subparsers.add_parser(
        "render", help="render bibliography entries or a grouped citation"
    )
    render_parser.add_argument("bibliography", type=Path)
    render_parser.add_argument(
        "keys", help="comma-separated key(s), or 'all' for a reference list"
    )
    render_parser.add_argument("--csl", type=Path, default=DEFAULT_CSL)
    render_parser.add_argument(
        "--format", dest="input_format", choices=INPUT_FORMATS, default="biblatex"
    )
    render_parser.add_argument("--kind", choices=("reference", "citation"), default="reference")
    render_parser.set_defaults(handler=render)
    return parser


def main() -> int:
    args = build_parser().parse_args()
    try:
        return args.handler(args)
    except (HayaError, OSError, UnicodeError) as error:
        print(f"haya: error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
