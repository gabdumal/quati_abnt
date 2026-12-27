# Development and local validation

This repository uses a local validation workflow. It does **not** require GitHub Actions, another hosted CI service, Docker, Compose, or the removed development container.

## Supported development toolchain

The initial 0.3.0 baseline is recorded in [`tooling/toolchain.json`](../tooling/toolchain.json):

| Tool/dependency | Pinned version or requirement |
|---|---|
| Typst CLI | `0.15.1` |
| Python | `3.9` or newer; standard library only |
| `quati-abnt` self-import | `0.3.0` |
| `glossarium` | `0.5.10` |
| `subpar` | `0.2.2` |
| `equate` | `0.3.3` |

Every package import in `src/`, `template/`, and `tests/` must use an exact `major.minor.patch` version. Typst's package imports already provide version pinning: the compiler requires the full package version and caches downloaded package versions. The JSON file is a repository-side audit manifest; it is not a second package resolver or a lockfile consumed by Typst. [`tinymist.lock`](../tinymist.lock), when present, is editor-generated workspace data and is not the dependency lock for this project.

Official references:

- [Typst package imports and package caching](https://typst.app/blog/2023/package-manager/)
- [Typst CLI compile options](https://man.archlinux.org/man/typst-compile.1.en)
- [Typst font discovery and `TYPST_FONT_PATHS`](https://typst.app/docs/reference/text/text/)

## Fonts

The current templates use these system font families by default:

- Liberation Serif
- Liberation Sans
- Liberation Mono

The Typst CLI includes New Computer Modern and New Computer Modern Math. The test runner checks that the three Liberation families are visible to Typst before it creates PDFs. Fonts are not bundled, downloaded, or installed by this repository. This avoids making proprietary Microsoft fonts or a project-managed font distribution part of the build.

Check what Typst can see with:

```bash
typst fonts
```

Install the Liberation families using the operating system's package manager, or point Typst at a directory containing them:

```bash
TYPST_FONT_PATHS="$HOME/.local/share/fonts" python3 scripts/test.py
```

The font family options in the templates remain available when users want to select another locally available family. For visual regression work, use the same font files and versions between runs; a matching family name alone does not guarantee matching metrics.

## Run the local validation suite

Install Typst `0.15.1`, Python `3.9+`, and the required fonts. Then, from the repository root, run:

```bash
python3 scripts/check_dependencies.py
python3 scripts/test.py
```

The dependency check compares every package reference in `src/`, `template/`, `tests/`, `docs/`, and `README.md` against `tooling/toolchain.json`, rejects unpinned or conflicting versions, checks the declared font families, and checks that the package's own version matches `typst.toml`.

The test runner then:

1. Verifies the exact Typst compiler version.
2. Verifies required fonts are visible to Typst.
3. Stages the current working tree as a local `@preview/quati-abnt:0.3.0` package through Typst's `--package-path`, so tests compile the source being edited rather than an older copy in the normal package cache.
4. Compiles the public API smoke fixture.
5. Compiles a custom, slide-like document using bibliography, editorial notes, footnotes, and links without importing either document profile.
6. Compiles the populated article and academic-work starters.
7. Writes a verification report containing the compiler, Python, package, font, and output information.

Generated files are written to `build/phase-1/` and are ignored by Git:

```text
build/phase-1/
├── public_api.pdf
├── reusable_features.pdf
├── article.pdf
├── academic_work.pdf
└── verification.json
```

You can choose another output directory with:

```bash
python3 scripts/test.py --output-dir /path/to/output
```

The first run needs network access if a pinned third-party package is not yet present in Typst's package cache. Typst reuses cached package versions on later runs; after dependencies have been fetched, the suite can run offline.

## Latest verified local run

**Status: passed and visually reviewed (2026-12-27).** The maintainer ran the commands above with Typst `0.15.1` and Python `3.15.3`. The dependency audit passed across 98 Typst files and four exact package versions. Typst found all required system font families: Liberation Serif, Liberation Sans, and Liberation Mono. All four compilation targets succeeded with deterministic creation timestamp `0`.

| Output | Pages | Size | Review note |
|---|---:|---:|---|
| `public_api.pdf` | 1 | 6,478 bytes | Public API smoke compilation passed |
| `reusable_features.pdf` | 2 | 30,843 bytes | 16:9 custom layout; bibliography, footnotes, and editorial notes render outside the article and academic-work profiles |
| `article.pdf` | 3 | 141,656 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |
| `academic_work.pdf` | 41 | 589,940 bytes | Rendered output reviewed; no obvious clipping, overlap, or broken glyphs |

The academic-work and article PDFs use A4 pages; the reusable-features fixture uses 454 × 255 pt pages (16:9). The PDF creation/modification timestamps are the Unix epoch because the runner intentionally uses `--creation-timestamp 0`. The generated PDFs and `verification.json` remain build artifacts and are not committed as baselines.

One nonblocking content issue was noted: the article example currently leaves the sections `Fundamentação teórica`, `Material e métodos`, `Resultados`, and `Considerações finais` empty. This does not affect the M1 compilation result, but those sections should be populated before treating the example as a complete model of academic writing. This visual review is not an ABNT compliance certification; that work belongs to the later standards-focused milestones.

The script sets a deterministic PDF creation timestamp to `0` by default. To use a chosen reproducible-build timestamp, set `SOURCE_DATE_EPOCH` to a Unix timestamp before invoking the script.

## What the suite verifies

| Target | Purpose |
|---|---|
| `tests/fixtures/public_api.typ` | Resolve the public namespaces and representative exports from the package root |
| `tests/fixtures/reusable_features.typ` | Demonstrate reusable features in a custom page layout without article/academic-work initialization |
| `template/article/main.typ` | End-to-end article starter compilation |
| `template/academic_work/main.typ` | End-to-end academic-work starter compilation |

Compilation is a necessary check, not proof of visual or ABNT compliance. Review generated PDFs for page flow, font substitution, heading placement, tables, figures, footnotes, and pagination before using them as visual baselines. Do not commit baseline PDFs until their output has been reviewed and accepted. The `verification.json` file records build inputs; it does not claim visual verification.

## Updating the toolchain or package dependencies

1. Change the target compiler or package version in `tooling/toolchain.json`.
2. Update every corresponding package import in the same patch.
3. Run `python3 scripts/check_dependencies.py`.
4. Run `python3 scripts/test.py` using the proposed compiler and fonts.
5. Inspect all four PDFs. Record intentional visual changes and fix regressions before accepting the update.
6. Update this document and the milestone status in [`design_0_3_0.md`](design_0_3_0.md).

Do not use an unbounded `latest` compiler or unversioned package imports for the reproducible fixture suite.
