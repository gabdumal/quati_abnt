#!/usr/bin/env python3
"""Render a BibLaTeX bibliography with Quati's CSL through Hayagriva."""

from __future__ import annotations

import argparse
import html
import json
import os
import shutil
import subprocess
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_CSL = ROOT / "src" / "bibliography" / "bibliography_style.csl"
EXPECTED_HAYAGRIVA = "0.10.1"
CSL_RUNNER_MANIFEST = ROOT / "scripts" / "haya-csl-runner" / "Cargo.toml"
ARTIFACTS = (
    "hayagriva-project-csl.json",
    "hayagriva-project-csl.txt",
    "hayagriva-project-csl.html",
    "hayagriva-project-csl.stderr.txt",
)


class HayaError(RuntimeError):
    """Raised when the direct CSL renderer cannot complete."""


def _repository_file(path: Path, description: str) -> Path:
    resolved = path.expanduser().resolve()
    try:
        resolved.relative_to(ROOT)
    except ValueError as error:
        raise HayaError(f"{description} must be inside the repository: {resolved}") from error
    if not resolved.is_file():
        raise HayaError(f"{description} does not exist: {resolved}")
    return resolved


def _validate_payload(payload: object) -> dict[str, object]:
    if not isinstance(payload, dict):
        raise HayaError("Hayagriva runner output must be a JSON object")
    if payload.get("hayagriva_version") != EXPECTED_HAYAGRIVA:
        raise HayaError(
            f"expected Hayagriva {EXPECTED_HAYAGRIVA}, got "
            f"{payload.get('hayagriva_version')!r}"
        )
    style_title = payload.get("style_title")
    if not isinstance(style_title, str) or not style_title.strip():
        raise HayaError("Hayagriva runner output has no CSL style title")

    bibliography = payload.get("bibliography")
    if not isinstance(bibliography, dict):
        raise HayaError("Hayagriva runner output has no bibliography metadata")
    if not isinstance(bibliography.get("hanging_indent"), bool):
        raise HayaError("bibliography metadata `hanging_indent` must be boolean")
    for field in ("line_spacing", "entry_spacing", "item_count"):
        if not isinstance(bibliography.get(field), int):
            raise HayaError(f"bibliography metadata `{field}` must be an integer")
    align = bibliography.get("second_field_align")
    if align is not None and not isinstance(align, str):
        raise HayaError("bibliography metadata `second_field_align` must be a string or null")

    items = payload.get("items")
    if not isinstance(items, list) or not items:
        raise HayaError("Hayagriva runner output contains no bibliography entries")
    if bibliography.get("item_count") != len(items):
        raise HayaError("bibliography metadata item_count does not match the entries")

    seen: set[str] = set()
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            raise HayaError(f"bibliography item {index} is not an object")
        key = item.get("key")
        if not isinstance(key, str) or not key:
            raise HayaError(f"bibliography item {index} has no entry key")
        if key in seen:
            raise HayaError(f"duplicate bibliography key: {key}")
        seen.add(key)
        for field in ("plain", "html"):
            value = item.get(field)
            if not isinstance(value, str) or not value.strip():
                raise HayaError(f"bibliography item {key!r} has no `{field}` rendering")
        first_field = item.get("first_field_plain")
        if first_field is not None and not isinstance(first_field, str):
            raise HayaError(f"bibliography item {key!r} has invalid first-field data")
    return payload


def _write_plain_text(path: Path, payload: dict[str, object]) -> None:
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
        lines.extend((f"[{index}] {item['key']}", str(item["plain"]).rstrip(), ""))
    path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")


class _SafeCslHtmlParser(HTMLParser):
    """Keep harmless CSL formatting while treating bibliography text as untrusted."""

    ALLOWED_TAGS = {
        "a", "b", "br", "div", "em", "i", "p", "s", "small", "span",
        "strong", "sub", "sup", "u",
    }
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

        attr_map = {name.casefold(): value or "" for name, value in attrs}
        safe_attrs: list[tuple[str, str]] = []
        if tag == "a":
            href = attr_map.get("href", "").strip()
            parsed = urlsplit(href)
            if parsed.scheme.casefold() in {"http", "https"} and parsed.netloc:
                safe_attrs.extend((("href", href), ("rel", "noopener noreferrer")))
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


def _safe_html(source: str) -> str:
    parser = _SafeCslHtmlParser()
    parser.feed(source)
    parser.close()
    return parser.get_html()


def _write_html(path: Path, payload: dict[str, object]) -> None:
    items = payload["items"]
    assert isinstance(items, list)
    sections: list[str] = []
    for item in items:
        assert isinstance(item, dict)
        key = html.escape(str(item["key"]), quote=True)
        sections.append(
            f'<article class="reference" data-key="{key}">\n'
            f'{_safe_html(str(item["html"]))}\n</article>'
        )
    document = "\n".join(
        (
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
        )
    )
    path.write_text(document, encoding="utf-8")


def render_project_csl(args: argparse.Namespace) -> int:
    bibliography = _repository_file(args.bibliography, "BibLaTeX file")
    if bibliography.suffix.casefold() != ".bib":
        raise HayaError("CSL rendering accepts a `.bib` file")
    style = _repository_file(args.csl, "CSL style")
    output_dir = args.output_dir or (ROOT / ".build" / "haya" / bibliography.stem)
    output_dir = output_dir if output_dir.is_absolute() else ROOT / output_dir
    output_dir = output_dir.expanduser().resolve()
    try:
        output_dir.relative_to(ROOT)
    except ValueError as error:
        raise HayaError(f"output directory must be inside the repository: {output_dir}") from error
    output_dir.mkdir(parents=True, exist_ok=True)

    for filename in ARTIFACTS:
        artifact = output_dir / filename
        if artifact.is_file():
            artifact.unlink()

    cargo = shutil.which(args.cargo)
    if not cargo:
        reason = f"Cargo executable not found: {args.cargo}"
        (output_dir / ARTIFACTS[-1]).write_text(reason + "\n", encoding="utf-8")
        raise HayaError(reason)

    command = [
        cargo,
        "run",
        "--quiet",
        "--manifest-path",
        str(CSL_RUNNER_MANIFEST),
        "--",
        str(bibliography),
        str(style),
    ]
    environment = os.environ.copy()
    environment["CARGO_TARGET_DIR"] = str(ROOT / ".build" / "haya-csl-runner-target")
    result = subprocess.run(
        command,
        cwd=ROOT,
        env=environment,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
    )
    if result.returncode != 0:
        details = result.stderr.strip() or result.stdout.strip() or "No diagnostic output."
        (output_dir / ARTIFACTS[-1]).write_text(details + "\n", encoding="utf-8")
        raise HayaError(f"Hayagriva CSL rendering failed (exit {result.returncode}):\n{details}")

    try:
        payload = _validate_payload(json.loads(result.stdout))
    except json.JSONDecodeError as error:
        details = result.stderr.strip() or result.stdout.strip()
        (output_dir / ARTIFACTS[-1]).write_text(details + "\n", encoding="utf-8")
        raise HayaError(f"Hayagriva runner did not return valid JSON: {error}") from error

    (output_dir / ARTIFACTS[0]).write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    _write_plain_text(output_dir / ARTIFACTS[1], payload)
    _write_html(output_dir / ARTIFACTS[2], payload)

    items = payload["items"]
    assert isinstance(items, list)
    print(f"Rendered entries: {len(items)} (Hayagriva {payload['hayagriva_version']})")
    print(f"Output directory: {output_dir.relative_to(ROOT).as_posix()}")
    print("Artifacts: hayagriva-project-csl.json, hayagriva-project-csl.txt, hayagriva-project-csl.html")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    csl_parser = subparsers.add_parser(
        "csl", help="render the project CSL directly through Hayagriva's Rust API"
    )
    csl_parser.add_argument("bibliography", type=Path, help="BibLaTeX `.bib` file")
    csl_parser.add_argument("--csl", type=Path, default=DEFAULT_CSL, help="CSL style to render")
    csl_parser.add_argument("--output-dir", type=Path, default=None, help="output directory")
    csl_parser.add_argument("--cargo", default="cargo", help="Cargo executable (default: cargo)")
    csl_parser.set_defaults(handler=render_project_csl)
    return parser


def main() -> int:
    args = build_parser().parse_args()
    try:
        return args.handler(args)
    except (HayaError, OSError) as error:
        print(f"haya.py: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
