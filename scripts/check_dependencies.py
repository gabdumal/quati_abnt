#!/usr/bin/env python3
"""Check that package imports match the repository's explicit version pins."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_PATH = ROOT / "tooling" / "toolchain.json"
PACKAGE_REFERENCE_RE = re.compile(
    r"@(?P<namespace>[a-z][a-z0-9_-]*)/(?P<name>[a-z][a-z0-9_-]*)"
    r"(?::(?P<version>[^\s\"']+))?"
)
SEARCH_DIRS = ("src", "template", "tests", "docs")


def fail(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)


def main() -> int:
    try:
        manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        fail(f"cannot read {MANIFEST_PATH.relative_to(ROOT)}: {error}")
        return 1

    expected = manifest.get("packages")
    if not isinstance(expected, dict) or not expected:
        fail("toolchain.json must define a non-empty 'packages' object")
        return 1

    found: dict[str, set[str]] = {}
    scanned_files = 0
    errors = False
    for directory_name in SEARCH_DIRS:
        directory = ROOT / directory_name
        if not directory.exists():
            continue
        for path in sorted(directory.rglob("*.typ")):
            scanned_files += 1
            try:
                source = path.read_text(encoding="utf-8")
            except OSError as error:
                fail(f"cannot read {path.relative_to(ROOT)}: {error}")
                return 1
            for match in PACKAGE_REFERENCE_RE.finditer(source):
                package = f"@{match.group('namespace')}/{match.group('name')}"
                version = match.group("version")
                if not version or not re.fullmatch(r"\d+\.\d+\.\d+", version):
                    fail(
                        f"{path.relative_to(ROOT)} references {package} without a full "
                        "major.minor.patch version"
                    )
                    errors = True
                    continue
                found.setdefault(package, set()).add(version)

    readme = ROOT / "README.md"
    if readme.exists():
        scanned_files += 1
        source = readme.read_text(encoding="utf-8")
        for match in PACKAGE_REFERENCE_RE.finditer(source):
            package = f"@{match.group('namespace')}/{match.group('name')}"
            version = match.group("version")
            if not version or not re.fullmatch(r"\d+\.\d+\.\d+", version):
                fail(f"README.md references {package} without a full major.minor.patch version")
                errors = True
                continue
            found.setdefault(package, set()).add(version)

    for package in sorted(set(expected) | set(found)):
        versions = found.get(package, set())
        pinned_version = expected.get(package)
        if len(versions) > 1:
            fail(f"{package} is imported with multiple versions: {', '.join(sorted(versions))}")
            errors = True
            continue
        if not versions:
            fail(f"{package} is pinned in toolchain.json but is not imported by any scanned Typst file")
            errors = True
            continue
        actual_version = next(iter(versions))
        if pinned_version is None:
            fail(f"{package}:{actual_version} is imported but missing from toolchain.json")
            errors = True
        elif actual_version != pinned_version:
            fail(
                f"{package} version mismatch: source imports {actual_version}, "
                f"toolchain.json pins {pinned_version}"
            )
            errors = True

    package_name_match = re.search(
        r"(?m)^name\s*=\s*\"([^\"]+)\"\s*$",
        (ROOT / "typst.toml").read_text(encoding="utf-8"),
    )
    package_version_match = re.search(
        r"(?m)^version\s*=\s*\"([^\"]+)\"\s*$",
        (ROOT / "typst.toml").read_text(encoding="utf-8"),
    )
    style_source = (ROOT / "src" / "common" / "style.typ").read_text(encoding="utf-8")
    declared_fonts = set(
        re.findall(r'^#let font_family_[a-z_]+\s*=\s*"([^"]+)"', style_source, re.MULTILINE)
    )
    expected_fonts = set(manifest.get("fonts", {}).get("required_system", [])) | set(
        manifest.get("fonts", {}).get("provided_by_typst_cli", [])
    )
    if declared_fonts != expected_fonts:
        fail(
            "font families in src/common/style.typ do not match tooling/toolchain.json: "
            f"source={sorted(declared_fonts)}, manifest={sorted(expected_fonts)}"
        )
        errors = True

    if not package_name_match or not package_version_match:
        fail("typst.toml does not expose the package name and version")
        errors = True
    else:
        package_key = f"@preview/{package_name_match.group(1)}"
        manifest_version = expected.get(package_key)
        if package_version_match.group(1) != manifest_version:
            fail(
                f"typst.toml version {package_version_match.group(1)} does not match "
                f"{package_key} pin {manifest_version}"
            )
            errors = True

    if errors:
        return 1

    print(
        f"Package pins and font-family declarations are consistent across "
        f"{scanned_files} Typst files ({len(expected)} exact package versions)."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
