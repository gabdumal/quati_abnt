#!/usr/bin/env python3
"""Trace BibTeX/BibLaTeX parsing, Hayagriva conversion, and Typst CSL output."""

from __future__ import annotations

import argparse
import hashlib
import html
import json
import os
import platform
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass
from html.parser import HTMLParser
from urllib.parse import urlsplit
from pathlib import Path
from typing import Iterable

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CSL = ROOT / "src" / "bibliography" / "bibliography_style.csl"
EXPECTED_HAYAGRIVA = "0.10.1"
EXPECTED_TYPST = "0.15.1"
HAYAGRIVA_SANITY_STYLE = "apa"
CSL_RUNNER_MANIFEST = ROOT / "scripts" / "haya-csl-runner" / "Cargo.toml"

# Entry types with explicit BibLaTeX interop handling in Hayagriva 0.10.1.
# Other types use the `EntryType::Unknown(_) => Misc` fallback.
HAYAGRIVA_MAPPED_BIBLATEX_TYPES = {
    "article",
    "book",
    "bookinbook",
    "booklet",
    "collection",
    "conference",  # BibLaTeX alias for inproceedings.
    "dataset",
    "electronic",  # Legacy alias for online.
    "inbook",
    "incollection",
    "inproceedings",
    "inreference",
    "manual",
    "mastersthesis",
    "misc",
    "mvbook",
    "mvcollection",
    "mvproceedings",
    "mvreference",
    "online",
    "patent",
    "periodical",
    "phdthesis",
    "proceedings",
    "reference",
    "report",
    "set",
    "software",
    "suppbook",
    "suppcollection",
    "suppperiodical",
    "techreport",
    "thesis",
    "unpublished",
    "www",  # Legacy alias for online.
    "xdata",
}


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
    """Extract entry keys and raw field expressions for diagnostics only.

    This deliberately small parser is not a BibLaTeX parser: it does not expand
    @string macros, resolve crossrefs, or validate field semantics. Hayagriva's
    parser remains authoritative for actual BibLaTeX interpretation.
    """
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


def _capture(command: list[str]) -> subprocess.CompletedProcess[str]:
    try:
        return subprocess.run(
            command,
            cwd=ROOT,
            check=False,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
    except OSError as error:
        raise HayaError(f"could not run {command[0]!r}: {error}") from error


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


def _yaml_type_map(yaml_output: str) -> list[tuple[str, str]]:
    """Read top-level key/type pairs for a compact diagnostic summary.

    This is deliberately not a general YAML parser. The original YAML file is
    always retained as the authoritative conversion output.
    """
    result: list[tuple[str, str]] = []
    current_key: str | None = None
    for line in yaml_output.splitlines():
        if line and not line[0].isspace() and line.rstrip().endswith(":"):
            current_key = line.rstrip()[:-1].strip('"\'')
        elif current_key and re.match(r"^  type:", line):
            mapped_type = line.partition(":")[2].strip().strip('"\'')
            result.append((current_key, mapped_type))
            current_key = None
    return result


def _extract_yaml_entry(yaml_output: str, key: str) -> str | None:
    lines = yaml_output.splitlines()
    start: int | None = None
    for index, line in enumerate(lines):
        if line and not line[0].isspace() and line.rstrip().endswith(":"):
            candidate = line.rstrip()[:-1].strip('"\'')
            if candidate == key:
                start = index
                break
    if start is None:
        return None
    end = len(lines)
    for index in range(start + 1, len(lines)):
        if lines[index] and not lines[index][0].isspace() and lines[index].rstrip().endswith(":"):
            end = index
            break
    return "\n".join(lines[start:end]).rstrip() + "\n"


def inspect(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    _check_version()
    # The CLI converts the complete source file. Selecting an entry locally
    # avoids relying on undocumented global --format/--key argument ordering.
    output = _run_hayagriva([str(bibliography)], capture=True)
    entry_output = _extract_yaml_entry(output, args.key)
    if entry_output is None:
        raise HayaError(f"entry key not found in Hayagriva output: {args.key}")
    print(entry_output, end="")
    return 0


def _looks_like_bounded_date_interval(value: str) -> bool:
    """Return whether a raw BibLaTeX date value is a bounded date interval.

    The inventory parser preserves braces/quotes and does not evaluate macros.
    Keep this test intentionally conservative: a slash elsewhere in a date-like
    expression must not be reported as Hayagriva's `Between` conversion.
    """
    candidate = value.strip()
    while len(candidate) >= 2 and (
        (candidate[0], candidate[-1]) in {("{", "}"), ('"', '"')}
    ):
        candidate = candidate[1:-1].strip()
    date_part = r"\d{4}(?:-\d{2}(?:-\d{2})?)?"
    return bool(re.fullmatch(rf"{date_part}\s*/\s*{date_part}", candidate))


def _diagnostic_warnings(entries: list[BibEntry]) -> list[tuple[str, str]]:
    warnings: list[tuple[str, str]] = []
    for entry in entries:
        fields = entry.fields
        if entry.entry_type not in HAYAGRIVA_MAPPED_BIBLATEX_TYPES:
            warnings.append((
                entry.key,
                f"BibLaTeX type `@{entry.entry_type}` is not recognized by Hayagriva 0.10.1 and falls back to generic `Misc`; CSL cannot select a type-specific branch from the original entry type",
            ))
        if "date" in fields and _looks_like_bounded_date_interval(fields["date"]):
            warnings.append((
                entry.key,
                "contains a bounded date interval; Hayagriva 0.10.1 currently retains only the upper endpoint when converting `DateValue::Between`",
            ))
        if "page" in fields and "pages" not in fields:
            warnings.append((entry.key, "uses `page` without `pages`; the conversion maps `pages` to page ranges"))
        if "subtitle" in fields or "titleaddon" in fields:
            lost = ", ".join(f"`{field}`" for field in ("subtitle", "titleaddon") if field in fields)
            warnings.append((entry.key, f"contains {lost}; Hayagriva 0.10.1 currently ignores these fields during BibLaTeX conversion"))
        legacy_date_parts = sorted({"year", "month"}.intersection(fields))
        if legacy_date_parts and "date" not in fields:
            names = "` and `".join(legacy_date_parts)
            warnings.append((entry.key, f"uses legacy `{names}` date fields without typed `date`; use a BibLaTeX `date` and verify the converted YAML"))
        if "school" in fields:
            warnings.append((
                entry.key,
                "contains `school`; Hayagriva 0.10.1 does not map this BibLaTeX field, so it will not reach CSL as an institution/organization value",
            ))
        if "organization" in fields and "institution" in fields:
            warnings.append((entry.key, "contains both `organization` and `institution`; Hayagriva gives `organization` precedence"))
        if "url" in fields and "urldate" not in fields:
            warnings.append((entry.key, "contains `url` without `urldate`; check whether NBR 6023:2025 §6.6 requires an access date for this source"))
    return warnings


def audit(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    entries = parse_bib_entries(bibliography.read_text(encoding="utf-8"))
    if not entries:
        raise HayaError(f"no BibTeX/BibLaTeX entries were found in {bibliography}")

    version = _check_version()
    parsed_all = _run_hayagriva([str(bibliography)], capture=True)
    type_map = _yaml_type_map(parsed_all)
    warnings = _diagnostic_warnings(entries)

    print(f"Hayagriva CLI: {version} (expected {EXPECTED_HAYAGRIVA})")
    print(f"Bibliography: {bibliography}")
    print(f"Source entries found by the lightweight inventory parser: {len(entries)}")
    print("\nSource-field watchpoints:")
    if warnings:
        for key, message in warnings:
            print(f"  WARNING  {key}: {message}")
    else:
        print("  No known mapping watchpoints found.")

    print("\nHayagriva entry-type mapping:")
    for key, mapped_type in type_map:
        print(f"  {key}: {mapped_type}")
    if not type_map:
        print("  No entry types were identified in Hayagriva's YAML output.")
    print("\nAudit note: the inventory parser is heuristic; Hayagriva's YAML is authoritative for conversion.")
    print("Audit note: warnings are diagnostic hints, not BibLaTeX or ABNT compliance errors.")
    return 0


def _path_under_root(path: Path, *, description: str) -> Path:
    resolved = path.expanduser().resolve()
    try:
        resolved.relative_to(ROOT)
    except ValueError as error:
        raise HayaError(f"{description} must be inside the repository so Typst can read it: {resolved}") from error
    return resolved


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _write_json(path: Path, payload: object) -> None:
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def _inventory_payload(bibliography: Path, entries: list[BibEntry]) -> dict[str, object]:
    return {
        "source": bibliography.relative_to(ROOT).as_posix() if bibliography.is_relative_to(ROOT) else str(bibliography),
        "parser": "scripts/haya.py lightweight inventory parser",
        "parser_scope": (
            "Heuristic inventory only. Raw field expressions are preserved; @string macros, "
            "crossrefs, BibLaTeX semantics, and value expansion are not resolved."
        ),
        "entries": [
            {
                "key": entry.key,
                "biblatex_type": entry.entry_type,
                "fields": entry.fields,
                "field_names": sorted(entry.fields),
            }
            for entry in entries
        ],
    }


def _typst_probe_source(bibliography: Path, style: Path, entries: list[BibEntry], probe: Path) -> str:
    bibliography_ref = Path(os.path.relpath(bibliography, probe.parent)).as_posix()
    style_ref = Path(os.path.relpath(style, probe.parent)).as_posix()
    bibliography_literal = json.dumps(bibliography_ref, ensure_ascii=False)
    style_literal = json.dumps(style_ref, ensure_ascii=False)
    citation_lines = [
        f"#cite(label({json.dumps(entry.key, ensure_ascii=False)}))"
        for entry in entries
    ]
    return "\n".join(
        [
            "// Generated by scripts/haya.py. Diagnostic source; do not edit.",
            '#set page(paper: "a4", margin: 2cm)',
            '#set text(font: "Liberation Serif", size: 12pt, lang: "pt", region: "BR")',
            "#set text(size: 1pt)",
            *citation_lines,
            "#set text(size: 12pt)",
            f"#bibliography({bibliography_literal}, style: {style_literal}, title: none)",
            "",
        ]
    )


def _run_stage(
    name: str,
    command: list[str],
    output_path: Path,
    stderr_path: Path,
    *,
    env: dict[str, str] | None = None,
) -> dict[str, object]:
    try:
        result = subprocess.run(
            command,
            cwd=ROOT,
            check=False,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            env=env,
        )
    except FileNotFoundError:
        message = f"Executable not found: {command[0]}"
        stderr_path.write_text(message + "\n", encoding="utf-8")
        return {
            "name": name,
            "command": command,
            "status": "skipped",
            "returncode": None,
            "stdout_file": output_path.relative_to(ROOT).as_posix(),
            "stderr_file": stderr_path.relative_to(ROOT).as_posix(),
            "reason": message,
        }
    except OSError as error:
        message = str(error)
        stderr_path.write_text(message + "\n", encoding="utf-8")
        return {
            "name": name,
            "command": command,
            "status": "failed",
            "returncode": None,
            "stdout_file": output_path.relative_to(ROOT).as_posix(),
            "stderr_file": stderr_path.relative_to(ROOT).as_posix(),
            "reason": message,
        }

    output_path.write_text(result.stdout or "", encoding="utf-8")
    stderr_path.write_text(result.stderr or "", encoding="utf-8")
    return {
        "name": name,
        "command": command,
        "status": "passed" if result.returncode == 0 else "failed",
        "returncode": result.returncode,
        "stdout_file": output_path.relative_to(ROOT).as_posix(),
        "stderr_file": stderr_path.relative_to(ROOT).as_posix(),
    }


def _validate_project_csl_output(path: Path) -> tuple[dict[str, object] | None, str | None]:
    """Validate the JSON contract emitted by the direct Rust CSL runner."""
    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        return None, f"could not read valid runner JSON: {error}"
    if not isinstance(payload, dict):
        return None, "runner output must be a JSON object"
    if payload.get("hayagriva_version") != EXPECTED_HAYAGRIVA:
        return None, (
            "runner Hayagriva version mismatch: "
            f"expected {EXPECTED_HAYAGRIVA}, got {payload.get('hayagriva_version')!r}"
        )
    style_title = payload.get("style_title")
    if not isinstance(style_title, str) or not style_title.strip():
        return None, "runner output has no non-empty CSL style title"

    bibliography = payload.get("bibliography")
    if not isinstance(bibliography, dict):
        return None, "runner output has no bibliography metadata object"
    for field in ("hanging_indent",):
        if not isinstance(bibliography.get(field), bool):
            return None, f"runner bibliography metadata `{field}` must be boolean"
    for field in ("line_spacing", "entry_spacing", "item_count"):
        if not isinstance(bibliography.get(field), int):
            return None, f"runner bibliography metadata `{field}` must be an integer"
    if bibliography.get("second_field_align") is not None and not isinstance(
        bibliography.get("second_field_align"), str
    ):
        return None, "runner bibliography metadata `second_field_align` must be a string or null"

    items = payload.get("items")
    if not isinstance(items, list) or not items:
        return None, "runner output has no rendered bibliography items"
    if bibliography.get("item_count") != len(items):
        return None, "runner bibliography item_count does not match the items array"

    seen: set[str] = set()
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            return None, f"rendered item {index} is not an object"
        key = item.get("key")
        if not isinstance(key, str) or not key:
            return None, f"rendered item {index} has no non-empty key"
        if key in seen:
            return None, f"runner produced duplicate bibliography key {key!r}"
        seen.add(key)
        for field in ("plain", "html"):
            value = item.get(field)
            if not isinstance(value, str) or not value.strip():
                return None, f"rendered item {key!r} must contain non-empty `{field}` text"
        first_field = item.get("first_field_plain")
        if first_field is not None and not isinstance(first_field, str):
            return None, f"rendered item {key!r} has an invalid `first_field_plain` value"
    return payload, None


def _write_project_csl_text(path: Path, payload: dict[str, object]) -> None:
    items = payload["items"]
    assert isinstance(items, list)
    lines = [
        f"Direct CSL rendering — Hayagriva {payload['hayagriva_version']}",
        f"Style: {payload['style_title']}",
        "Order: CSL bibliography order",
        "",
    ]
    for index, item in enumerate(items, start=1):
        assert isinstance(item, dict)
        lines.extend([f"[{index}] {item['key']}", str(item["plain"]).rstrip(), ""])
    path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")


class _SafeCslHtmlParser(HTMLParser):
    """Keep harmless CSL formatting while treating bibliography text as untrusted."""

    ALLOWED_TAGS = {"a", "b", "br", "div", "em", "i", "p", "s", "small", "span", "strong", "sub", "sup", "u"}
    VOID_TAGS = {"br"}
    BLOCKED_CONTENT_TAGS = {"iframe", "object", "script", "style", "svg", "template"}
    SAFE_STYLE_VALUES = {
        "font-style": {"italic", "normal"},
        "font-weight": {"bold", "normal", "600", "700"},
        "font-variant": {"small-caps", "normal"},
        "text-decoration": {"underline", "line-through", "none"},
        "vertical-align": {"super", "sub", "baseline"},
        "white-space": {"nowrap"},
        "padding-left": {"4em"},
        "float": {"left", "right"},
        "clear": {"both"},
    }

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []
        self.open_tags: list[str] = []
        self.blocked_tags: list[str] = []

    def _safe_style(self, raw_style: str) -> str:
        declarations: list[str] = []
        for declaration in raw_style.split(";"):
            name, separator, value = declaration.partition(":")
            if not separator:
                continue
            name = name.strip().casefold()
            value = value.strip().casefold()
            if value in self.SAFE_STYLE_VALUES.get(name, set()):
                declarations.append(f"{name}: {value}")
        return "; ".join(declarations)

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        tag = tag.casefold()
        if self.blocked_tags:
            if tag in self.BLOCKED_CONTENT_TAGS:
                self.blocked_tags.append(tag)
            return
        if tag in self.BLOCKED_CONTENT_TAGS:
            self.blocked_tags.append(tag)
            return
        if tag not in self.ALLOWED_TAGS:
            return

        safe_attrs: list[tuple[str, str]] = []
        attr_map = {name.casefold(): value or "" for name, value in attrs}
        if tag == "a":
            href = attr_map.get("href", "").strip()
            parsed = urlsplit(href)
            if parsed.scheme.casefold() in {"http", "https"} and parsed.netloc:
                safe_attrs.append(("href", href))
                safe_attrs.append(("rel", "noopener noreferrer"))
        safe_style = self._safe_style(attr_map.get("style", ""))
        if safe_style:
            safe_attrs.append(("style", safe_style))

        rendered_attrs = "".join(
            f' {name}="{html.escape(value, quote=True)}"'
            for name, value in safe_attrs
        )
        self.parts.append(f"<{tag}{rendered_attrs}>")
        if tag not in self.VOID_TAGS:
            self.open_tags.append(tag)

    def handle_startendtag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.handle_starttag(tag, attrs)
        if tag.casefold() not in self.VOID_TAGS:
            self.handle_endtag(tag)

    def handle_endtag(self, tag: str) -> None:
        tag = tag.casefold()
        if self.blocked_tags:
            if tag == self.blocked_tags[-1]:
                self.blocked_tags.pop()
            return
        if tag not in self.open_tags:
            return
        while self.open_tags:
            opened = self.open_tags.pop()
            self.parts.append(f"</{opened}>")
            if opened == tag:
                break

    def handle_data(self, data: str) -> None:
        if not self.blocked_tags:
            self.parts.append(html.escape(data, quote=False))

    def get_html(self) -> str:
        while self.open_tags:
            self.parts.append(f"</{self.open_tags.pop()}>")
        return "".join(self.parts)


def _sanitize_csl_html(source: str) -> str:
    """Sanitize Hayagriva's HTML serialization before writing a browser preview.

    The original serialization remains in the JSON diagnostic artifact. The
    standalone HTML view only keeps formatting tags, safe inline styles, and
    absolute HTTP(S) links; active content and arbitrary attributes are removed.
    """
    parser = _SafeCslHtmlParser()
    parser.feed(source)
    parser.close()
    return parser.get_html()


def _write_project_csl_html(path: Path, payload: dict[str, object]) -> None:
    items = payload["items"]
    assert isinstance(items, list)
    sections: list[str] = []
    for item in items:
        assert isinstance(item, dict)
        key = html.escape(str(item["key"]), quote=True)
        safe_html = _sanitize_csl_html(str(item["html"]))
        sections.append(
            f'<article class="reference" data-key="{key}">\n{safe_html}\n</article>'
        )
    document = "\n".join(
        [
            "<!doctype html>",
            '<html lang="pt-BR">',
            "<head>",
            '  <meta charset="utf-8">',
            '  <meta name="viewport" content="width=device-width, initial-scale=1">',
            f"  <title>{html.escape(str(payload['style_title']))}</title>",
            "  <style>",
            "    body { font-family: serif; line-height: 1.4; margin: 2rem; }",
            "    .reference { margin: 0 0 1.4em; }",
            '    .reference::before { content: attr(data-key) " — "; color: #666; font: 0.8em sans-serif; }',
            "  </style>",
            "</head>",
            "<body>",
            *sections,
            "</body>",
            "</html>",
            "",
        ]
    )
    path.write_text(document, encoding="utf-8")


def _run_project_csl(
    bibliography: Path,
    style: Path,
    output_dir: Path,
    *,
    cargo_command: str = "cargo",
) -> tuple[dict[str, object], dict[str, object] | None, str | None, str | None]:
    """Run the pinned Rust renderer and persist its validated output artifacts."""
    direct_json_path = output_dir / "hayagriva-project-csl.json"
    direct_stderr_path = output_dir / "hayagriva-project-csl.stderr.txt"
    cargo_executable = shutil.which(cargo_command)
    cargo_version: str | None = None
    rustc_version: str | None = None
    direct_payload: dict[str, object] | None = None

    direct_name = "Direct project CSL render (Hayagriva Rust API)"
    if not cargo_executable:
        command = [
            cargo_command, "run", "--manifest-path", str(CSL_RUNNER_MANIFEST), "--",
            str(bibliography), str(style),
        ]
        reason = f"Cargo executable not found for {cargo_command!r}; install the Rust toolchain to run the direct CSL stage."
        direct_stderr_path.write_text(reason + "\n", encoding="utf-8")
        stage: dict[str, object] = {
            "name": direct_name,
            "command": command,
            "status": "skipped",
            "returncode": None,
            "stdout_file": direct_json_path.relative_to(ROOT).as_posix(),
            "stderr_file": direct_stderr_path.relative_to(ROOT).as_posix(),
            "reason": reason,
        }
        return stage, None, None, None

    cargo_version_result = _capture([cargo_executable, "--version"])
    cargo_version = (cargo_version_result.stdout or cargo_version_result.stderr).strip()
    rustc_executable = shutil.which("rustc")
    if rustc_executable:
        rustc_version_result = _capture([rustc_executable, "--version"])
        rustc_version = (rustc_version_result.stdout or rustc_version_result.stderr).strip()

    direct_command = [
        cargo_executable,
        "run",
        "--quiet",
        "--manifest-path",
        str(CSL_RUNNER_MANIFEST),
        "--",
        str(bibliography),
        str(style),
    ]
    if cargo_version_result.returncode != 0:
        reason = f"Could not query Cargo version: {cargo_version}"
        direct_stderr_path.write_text(reason + "\n", encoding="utf-8")
        stage = {
            "name": direct_name,
            "command": [cargo_executable, "--version"],
            "status": "failed",
            "returncode": cargo_version_result.returncode,
            "stdout_file": direct_json_path.relative_to(ROOT).as_posix(),
            "stderr_file": direct_stderr_path.relative_to(ROOT).as_posix(),
            "reason": reason,
        }
        return stage, None, cargo_version, rustc_version

    cargo_environment = os.environ.copy()
    cargo_environment["CARGO_TARGET_DIR"] = str(ROOT / ".build" / "haya-csl-runner-target")
    stage = _run_stage(
        direct_name,
        direct_command,
        direct_json_path,
        direct_stderr_path,
        env=cargo_environment,
    )
    if stage["status"] == "passed":
        direct_payload, validation_error = _validate_project_csl_output(direct_json_path)
        if validation_error:
            stage["status"] = "failed"
            stage["reason"] = validation_error
            with direct_stderr_path.open("a", encoding="utf-8") as error_output:
                error_output.write(validation_error + "\n")
        else:
            assert direct_payload is not None
            _write_project_csl_text(output_dir / "hayagriva-project-csl.txt", direct_payload)
            _write_project_csl_html(output_dir / "hayagriva-project-csl.html", direct_payload)

    return stage, direct_payload, cargo_version, rustc_version


def _write_pipeline_report(
    output_dir: Path,
    bibliography: Path,
    style: Path,
    entries: list[BibEntry],
    stages: list[dict[str, object]],
    warnings: list[tuple[str, str]],
    yaml_types: list[tuple[str, str]],
) -> None:
    lines = [
        "# Hayagriva / Typst bibliography trace",
        "",
        f"- Input: `{bibliography.relative_to(ROOT).as_posix()}`",
        f"- CSL: `{style.relative_to(ROOT).as_posix()}`",
        f"- Source entries found by inventory parser: {len(entries)}",
        "- Inventory parser: heuristic; see `source-inventory.json` for scope.",
        "- The Hayagriva YAML output is authoritative for BibLaTeX conversion.",
        f"- `hayagriva-reference.txt` uses Hayagriva's built-in `{HAYAGRIVA_SANITY_STYLE}` style; it is not the Quati CSL.",
        "- `hayagriva-project-csl.json` and `.txt` render the project CSL directly through Hayagriva's Rust library API, without PDF generation.",
        "- `typst-preview.pdf` is a minimal integration rendering of the Quati CSL through Typst, not a final document.",
        "- The direct Rust runner pins Hayagriva 0.10.1 and loads the same embedded locale archive used by Typst; its CSL default locale is applied when no request-level locale overrides it.",
        "- The CLI conversion, direct Rust runner, and Typst preview are separate executions; compare their versions in `run.json`.",
        "",
        "## Intermediate artifacts",
        "",
        "| File | Purpose |",
        "| --- | --- |",
        "| `source-inventory.json` | Parsed entry keys, BibLaTeX types, field names, and raw field expressions. |",
        "| `hayagriva.yaml` | Actual output of the Hayagriva BibLaTeX-to-YAML conversion. |",
        f"| `hayagriva-reference.txt` | Built-in `{HAYAGRIVA_SANITY_STYLE}` rendering, useful as a parser sanity check only. |",
        "| `hayagriva-project-csl.json` | Direct Hayagriva API output, keyed by bibliography entry; contains plain and HTML renderings plus CSL layout metadata. |",
        "| `hayagriva-project-csl.txt` | Readable plain-text view of the direct CSL output, preserving CSL sort order and entry keys. |",
        "| `hayagriva-project-csl.html` | Sanitized browser-readable view of the direct CSL output; only safe formatting tags/styles and absolute HTTP(S) links are retained. |",
        "| `typst-preview.typ` | Generated minimal document that cites every entry and applies the project CSL. |",
        "| `typst-preview.pdf` | Temporary diagnostic rendering through Typst's embedded Hayagriva. |",
        "| `typst-preview.txt` | Text extracted from the diagnostic PDF when `pdftotext` is installed. |",
        "| `run.json` | Commands, versions, checksums, and stage statuses. |",
        "",
        "## Hayagriva type mapping",
        "",
        "| Entry key | Hayagriva type |",
        "| --- | --- |",
    ]
    if yaml_types:
        lines.extend(f"| `{key}` | `{item_type}` |" for key, item_type in yaml_types)
    else:
        lines.append("| — | No type entries detected. |")
    lines.extend(["", "## Source-field watchpoints", ""])
    if warnings:
        lines.extend(f"- `{key}`: {message}." for key, message in warnings)
    else:
        lines.append("No known source-field watchpoints were triggered.")
    lines.extend(["", "## Stage results", "", "| Stage | Status | Exit code | Detail |", "| --- | --- | ---: | --- |"])
    for stage in stages:
        code = stage.get("returncode")
        detail_value = stage.get("reason")
        if not detail_value and stage.get("status") == "failed":
            stderr_file = stage.get("stderr_file")
            detail_value = f"See `{stderr_file}`" if stderr_file else "See diagnostic stderr."
        detail = str(detail_value or "—").replace("|", "\\|")
        lines.append(
            f"| {stage['name']} | {stage['status']} | "
            f"{code if code is not None else '—'} | {detail} |"
        )
    lines.extend(
        [
            "",
            "## Interpretation notes",
            "",
            "- A field shown in the source inventory but absent from `hayagriva.yaml` was not preserved by the BibLaTeX conversion (or was not recognized by the inventory/parser combination); inspect both files before concluding why.",
            "- A field present in `hayagriva.yaml` but absent from the final preview may be unused by the CSL, unavailable to the relevant CSL item type, or attached to a parent/container entry.",
            "- The direct Rust output isolates BibLaTeX parsing, Hayagriva's internal model, and custom CSL processing. It does not test Typst paragraph spacing, fonts, page breaks, or profile-specific layout.",
            "- The Typst preview confirms the combined Typst + embedded Hayagriva + CSL path. It does not validate normative correctness or profile-specific page layout.",
            "- Direct rendering and Typst rendering are expected to agree on entry content when both use the pinned Hayagriva version and the same CSL; minor serialization/layout differences are not evidence of normative correctness.",
            "- Typst controls bibliography paragraph spacing and indentation through the project module/profiles; CSL entry-spacing is not treated as the layout authority.",
            "- Send `source-inventory.json`, `hayagriva.yaml`, `hayagriva-project-csl.json`, `hayagriva-project-csl.txt`, `run.json`, `report.md`, and `typst-preview.txt` (or the PDF if text extraction is unavailable) for the next review.",
            "",
        ]
    )
    (output_dir / "report.md").write_text("\n".join(lines), encoding="utf-8")


def pipeline(args: argparse.Namespace) -> int:
    bibliography = _validate_bibliography(args.bibliography)
    style = args.csl.expanduser().resolve()
    if not style.is_file():
        raise HayaError(f"CSL file not found: {args.csl}")
    if bibliography.suffix.casefold() not in {".bib"}:
        raise HayaError("pipeline currently accepts `.bib` input; use `inspect` for YAML files")

    entries = parse_bib_entries(bibliography.read_text(encoding="utf-8"))
    if not entries:
        raise HayaError(f"no BibTeX/BibLaTeX entries were found in {bibliography}")
    bibliography = _path_under_root(bibliography, description="bibliography file")
    style = _path_under_root(style, description="CSL file")

    output_dir = args.output_dir or (ROOT / ".build" / "haya" / bibliography.stem)
    output_dir = _path_under_root(output_dir if output_dir.is_absolute() else ROOT / output_dir, description="output directory")
    output_dir.mkdir(parents=True, exist_ok=True)
    generated_names = (
        "source-inventory.json",
        "hayagriva.yaml",
        "hayagriva.stderr.txt",
        "hayagriva-reference.txt",
        "hayagriva-reference.stderr.txt",
        "hayagriva-project-csl.json",
        "hayagriva-project-csl.stderr.txt",
        "hayagriva-project-csl.txt",
        "hayagriva-project-csl.html",
        "typst-preview.typ",
        "typst-preview.pdf",
        "typst-preview.txt",
        "typst-compile.stdout.txt",
        "typst-compile.stderr.txt",
        "pdftotext.stderr.txt",
        "run.json",
        "report.md",
    )
    for name in generated_names:
        artifact = output_dir / name
        if artifact.is_file():
            artifact.unlink()

    inventory_path = output_dir / "source-inventory.json"
    _write_json(inventory_path, _inventory_payload(bibliography, entries))
    warnings = _diagnostic_warnings(entries)
    executable = _hayagriva_executable()
    stages: list[dict[str, object]] = []

    version_result = _capture([executable, "--version"])
    version_output = (version_result.stdout or version_result.stderr).strip()
    version_match = re.search(r"\b(\d+\.\d+\.\d+)\b", version_output)
    hayagriva_version = version_match.group(1) if version_match else version_output
    if version_result.returncode != 0:
        raise HayaError(f"could not determine Hayagriva version: {version_output}")
    if hayagriva_version != EXPECTED_HAYAGRIVA:
        warnings.append(("pipeline", f"Hayagriva CLI is {hayagriva_version!r}; the pinned Typst compiler embeds {EXPECTED_HAYAGRIVA}. Compare outputs cautiously"))

    yaml_path = output_dir / "hayagriva.yaml"
    conversion = _run_stage(
        "BibLaTeX to Hayagriva YAML",
        [executable, str(bibliography)],
        yaml_path,
        output_dir / "hayagriva.stderr.txt",
    )
    stages.append(conversion)
    yaml_output = yaml_path.read_text(encoding="utf-8") if conversion["status"] == "passed" else ""
    yaml_types = _yaml_type_map(yaml_output)

    reference_command = [
        executable,
        str(bibliography),
        "reference",
        "--style",
        HAYAGRIVA_SANITY_STYLE,
    ]
    reference_stage_name = f"Hayagriva built-in reference sanity check ({HAYAGRIVA_SANITY_STYLE})"
    reference_render = _run_stage(
        reference_stage_name,
        reference_command,
        output_dir / "hayagriva-reference.txt",
        output_dir / "hayagriva-reference.stderr.txt",
    ) if conversion["status"] == "passed" else {
        "name": reference_stage_name,
        "command": reference_command,
        "status": "skipped",
        "returncode": None,
        "reason": "Skipped because BibLaTeX-to-YAML conversion failed.",
    }
    stages.append(reference_render)

    direct_stage, direct_payload, cargo_version, rustc_version = _run_project_csl(
        bibliography, style, output_dir
    )
    stages.append(direct_stage)

    probe_path = output_dir / "typst-preview.typ"
    pdf_path = output_dir / "typst-preview.pdf"
    probe_path.write_text(_typst_probe_source(bibliography, style, entries, probe_path), encoding="utf-8")
    typst_executable = shutil.which(args.typst)
    typst_version = None
    if typst_executable and conversion["status"] == "passed":
        typst_version_result = _capture([typst_executable, "--version"])
        typst_version = (typst_version_result.stdout or typst_version_result.stderr).strip()
        typst_match = re.search(r"\b(\d+\.\d+\.\d+)\b", typst_version)
        typst_version_number = typst_match.group(1) if typst_match else typst_version
        if typst_version_number != EXPECTED_TYPST:
            warnings.append(("pipeline", f"Typst CLI is {typst_version_number!r}; the project pins {EXPECTED_TYPST}. Compare output cautiously"))
        compile_stage = _run_stage(
            "Typst preview with project CSL",
            [
                typst_executable,
                "compile",
                "--root",
                str(ROOT),
                "--creation-timestamp",
                "0",
                str(probe_path),
                str(pdf_path),
            ],
            output_dir / "typst-compile.stdout.txt",
            output_dir / "typst-compile.stderr.txt",
        )
        stages.append(compile_stage)
    else:
        reason = "Typst executable not found." if not typst_executable else "Skipped because conversion failed."
        compile_stage = {
            "name": "Typst preview with project CSL",
            "command": [args.typst, "compile", str(probe_path), str(pdf_path)],
            "status": "skipped",
            "returncode": None,
            "reason": reason,
        }
        stages.append(compile_stage)

    pdf_text = output_dir / "typst-preview.txt"
    pdftotext = shutil.which("pdftotext")
    if compile_stage["status"] == "passed" and pdftotext:
        stages.append(
            _run_stage(
                "Extract diagnostic bibliography text",
                [pdftotext, "-layout", str(pdf_path), "-"],
                pdf_text,
                output_dir / "pdftotext.stderr.txt",
            )
        )
    elif compile_stage["status"] == "passed":
        stages.append(
            {
                "name": "Extract diagnostic bibliography text",
                "command": ["pdftotext", "-layout", str(pdf_path), "-"],
                "status": "skipped",
                "returncode": None,
                "reason": "pdftotext was not found; inspect typst-preview.pdf instead.",
            }
        )

    run_manifest = {
        "input": bibliography.relative_to(ROOT).as_posix() if bibliography.is_relative_to(ROOT) else str(bibliography),
        "input_sha256": _sha256(bibliography),
        "csl": style.relative_to(ROOT).as_posix() if style.is_relative_to(ROOT) else str(style),
        "csl_sha256": _sha256(style),
        "python_version": platform.python_version(),
        "hayagriva_version": hayagriva_version,
        "hayagriva_expected_version": EXPECTED_HAYAGRIVA,
        "cargo_version": cargo_version,
        "rustc_version": rustc_version,
        "rustc_minimum_version": "1.85.0",
        "direct_csl_hayagriva_version": (
            direct_payload.get("hayagriva_version") if direct_payload else None
        ),
        "direct_csl_style_title": direct_payload.get("style_title") if direct_payload else None,
        "direct_csl_entry_count": len(direct_payload.get("items", [])) if direct_payload else None,
        "typst_version": typst_version,
        "typst_expected_version": EXPECTED_TYPST,
        "source_entry_count": len(entries),
        "hayagriva_entry_count": len(yaml_types),
        "stages": stages,
        "watchpoints": [{"key": key, "message": message} for key, message in warnings],
        "notes": [
            "The source inventory is heuristic and is not a BibLaTeX parser.",
            f"The Hayagriva reference rendering uses the built-in {HAYAGRIVA_SANITY_STYLE!r} style, not the project CSL.",
            "The direct Rust stage loads the project CSL with Hayagriva 0.10.1 and the embedded locale archive.",
            "The direct runner requires Rust 1.85.0 or newer (edition 2024).",
            "The Typst preview independently exercises the project CSL through Typst's embedded Hayagriva.",
        ],
    }
    _write_json(output_dir / "run.json", run_manifest)
    _write_pipeline_report(output_dir, bibliography, style, entries, stages, warnings, yaml_types)

    print(f"Hayagriva CLI: {hayagriva_version} (expected {EXPECTED_HAYAGRIVA})")
    print(f"Cargo: {cargo_version or 'not available'}")
    print(f"Rust compiler: {rustc_version or 'not available'} (runner requires 1.85.0+)")
    if direct_payload:
        print(
            "Direct CSL entries: "
            f"{len(direct_payload.get('items', []))} "
            f"(Hayagriva {direct_payload.get('hayagriva_version')})"
        )
    print(f"Typst: {typst_version or 'not available'} (expected {EXPECTED_TYPST})")
    print(f"Entries in source inventory: {len(entries)}")
    print(f"Entries in Hayagriva YAML: {len(yaml_types)}")
    print(f"Output directory: {output_dir.relative_to(ROOT).as_posix()}")
    print("\nStages:")
    for stage in stages:
        print(f"  {stage['status'].upper():7} {stage['name']}")
    print("\nReview `report.md` and send the generated conversion, direct-CSL, and Typst artifacts.")

    failed = [stage for stage in stages if stage["status"] == "failed"]
    if failed:
        print("\nOne or more diagnostic stages failed; inspect their stderr files.", file=sys.stderr)
        return 1
    if conversion["status"] != "passed":
        return 1
    return 0


def render_project_csl(args: argparse.Namespace) -> int:
    """Render the project CSL through Hayagriva's Rust API without Typst/PDF."""
    bibliography = _validate_bibliography(args.bibliography)
    if bibliography.suffix.casefold() != ".bib":
        raise HayaError("direct CSL rendering currently accepts `.bib` input only")
    bibliography = _path_under_root(bibliography, description="bibliography file")
    style = _path_under_root(args.csl, description="CSL file")
    if not style.is_file():
        raise HayaError(f"CSL file not found: {args.csl}")

    output_dir = args.output_dir or (ROOT / ".build" / "haya" / bibliography.stem)
    output_dir = _path_under_root(
        output_dir if output_dir.is_absolute() else ROOT / output_dir,
        description="output directory",
    )
    output_dir.mkdir(parents=True, exist_ok=True)
    for filename in (
        "hayagriva-project-csl.json",
        "hayagriva-project-csl.stderr.txt",
        "hayagriva-project-csl.txt",
        "hayagriva-project-csl.html",
    ):
        artifact = output_dir / filename
        if artifact.is_file():
            artifact.unlink()

    stage, payload, cargo_version, rustc_version = _run_project_csl(
        bibliography, style, output_dir, cargo_command=args.cargo
    )
    print(f"Cargo: {cargo_version or 'not available'}")
    print(f"Rust compiler: {rustc_version or 'not available'} (requires 1.85.0+)")
    print(f"Stage: {stage['status'].upper()} — {stage['name']}")
    if stage.get("reason"):
        print(f"Detail: {stage['reason']}")
    if payload:
        items = payload.get("items", [])
        count = len(items) if isinstance(items, list) else 0
        print(f"Rendered entries: {count}")
        print(f"Output directory: {output_dir.relative_to(ROOT).as_posix()}")
        print("Artifacts: hayagriva-project-csl.json, .txt, .html")
    else:
        print(f"See {stage.get('stderr_file', 'the diagnostic stderr output')}.")
    return 0 if stage["status"] == "passed" else 1


def render(args: argparse.Namespace) -> int:
    """Render with a built-in style; use csl or pipeline for the project CSL."""
    bibliography = _validate_bibliography(args.bibliography)
    if args.kind == "citation" and args.keys == "all":
        raise HayaError("citation rendering requires explicit key(s); `all` is valid only for references")
    if args.kind == "reference" and args.keys != "all":
        raise HayaError("the Hayagriva CLI reference command is documented for the full list; use `pipeline` to test the project CSL")

    _check_version()
    arguments = [str(bibliography)]
    if args.kind == "reference":
        arguments.append("reference")
    else:
        arguments.extend(("cite", "--key", args.keys))
    arguments.extend(("--style", args.style or HAYAGRIVA_SANITY_STYLE))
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
    inspect_parser.set_defaults(handler=inspect)

    audit_parser = subparsers.add_parser(
        "audit", help="check source-field watchpoints and type mappings"
    )
    audit_parser.add_argument("bibliography", type=Path)
    audit_parser.set_defaults(handler=audit)

    pipeline_parser = subparsers.add_parser(
        "pipeline",
        help="save source inventory, Hayagriva YAML, built-in APA sanity render, direct CSL output, and Typst preview",
    )
    pipeline_parser.add_argument("bibliography", type=Path)
    pipeline_parser.add_argument("--csl", type=Path, default=DEFAULT_CSL)
    pipeline_parser.add_argument("--output-dir", type=Path, default=None)
    pipeline_parser.add_argument("--typst", default="typst", help="Typst executable (default: typst)")
    pipeline_parser.set_defaults(handler=pipeline)

    csl_parser = subparsers.add_parser(
        "csl", help="render the project CSL through Hayagriva's Rust API without generating a PDF"
    )
    csl_parser.add_argument("bibliography", type=Path)
    csl_parser.add_argument("--csl", type=Path, default=DEFAULT_CSL)
    csl_parser.add_argument("--output-dir", type=Path, default=None)
    csl_parser.add_argument("--cargo", default="cargo", help="Cargo executable (default: cargo)")
    csl_parser.set_defaults(handler=render_project_csl)

    render_parser = subparsers.add_parser(
        "render", help="render using a built-in Hayagriva style; use csl/pipeline for project CSL"
    )
    render_parser.add_argument("bibliography", type=Path)
    render_parser.add_argument("keys", help="comma-separated key(s), or 'all' for a reference list")
    render_parser.add_argument(
        "--style",
        default=HAYAGRIVA_SANITY_STYLE,
        help=f"built-in Hayagriva style name (default: {HAYAGRIVA_SANITY_STYLE})",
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
