"""Unit tests for the lightweight BibLaTeX inventory and diagnostic helpers."""

from __future__ import annotations

import contextlib
import io
import json
import tempfile
import unittest
from argparse import Namespace
from pathlib import Path
from unittest import mock

import haya


class BibInventoryTests(unittest.TestCase):
    def test_parser_preserves_nested_values_and_ignores_directives(self) -> None:
        source = r'''
        % A comment containing @book{not-an-entry, title={ignored}}
        @string{publisher = {A Publisher}}
        @book{nested,
          title = {A title with {nested, punctuation} and = signs},
          author = "Silva, João",
          publisher = publisher # {; another name},
          note = {A percent sign: 50\%}
        }
        @comment{ignored}
        '''

        entries = haya.parse_bib_entries(source)

        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0].key, "nested")
        self.assertEqual(entries[0].entry_type, "book")
        self.assertIn("nested, punctuation", entries[0].fields["title"])
        self.assertEqual(entries[0].fields["publisher"], "publisher # {; another name}")

    def test_parser_accepts_parenthesized_entry(self) -> None:
        entries = haya.parse_bib_entries("@article(key, title = {A title}, date = {2025-01})")
        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0].key, "key")
        self.assertEqual(entries[0].fields["date"], "{2025-01}")

    def test_parser_does_not_claim_to_expand_macros(self) -> None:
        entries = haya.parse_bib_entries(
            "@string{pub = {Publisher}}\n@book{a, publisher = pub, title = {T}}"
        )
        self.assertEqual(entries[0].fields["publisher"], "pub")


class HayagrivaOutputTests(unittest.TestCase):
    SAMPLE_YAML = '''
book-key:
  type: Book
  title: A book
article-key:
  type: Article
  title: An article
  parent:
    type: Periodical
    title: A journal
'''.lstrip()

    def test_yaml_type_map_reads_top_level_entries(self) -> None:
        self.assertEqual(
            haya._yaml_type_map(self.SAMPLE_YAML),
            [("book-key", "Book"), ("article-key", "Article")],
        )

    def test_yaml_entry_extraction_stops_at_next_top_level_entry(self) -> None:
        result = haya._extract_yaml_entry(self.SAMPLE_YAML, "article-key")
        self.assertIsNotNone(result)
        self.assertIn("parent:", result)
        self.assertIn("type: Periodical", result)
        self.assertNotIn("book-key:", result)

    def test_yaml_entry_extraction_returns_none_for_missing_key(self) -> None:
        self.assertIsNone(haya._extract_yaml_entry(self.SAMPLE_YAML, "missing"))


class DiagnosticTests(unittest.TestCase):
    def test_date_interval_detection_is_conservative(self) -> None:
        self.assertTrue(haya._looks_like_bounded_date_interval("{2020/2022}"))
        self.assertTrue(haya._looks_like_bounded_date_interval('"2020-01/2020-12"'))
        self.assertTrue(haya._looks_like_bounded_date_interval("{2020-01-01 / 2020-12-31}"))
        self.assertFalse(haya._looks_like_bounded_date_interval("{May/June 2020}"))
        self.assertFalse(haya._looks_like_bounded_date_interval("{2020/2022 and 2024}"))

    def test_mapping_watchpoints_identify_unrecognized_types_and_date_ranges(self) -> None:
        entries = [
            haya.BibEntry("letter", "letter", {"date": "{2020/2022}"}),
            haya.BibEntry("video", "video", {"title": "{A film}"}),
            haya.BibEntry("thesis", "thesis", {"school": "{University}"}),
        ]

        warnings = haya._diagnostic_warnings(entries)
        letter_messages = [message for key, message in warnings if key == "letter"]
        video_messages = [message for key, message in warnings if key == "video"]
        thesis_messages = [message for key, message in warnings if key == "thesis"]
        self.assertTrue(any("upper endpoint" in message for message in letter_messages))
        self.assertTrue(any("generic `Misc`" in message for message in letter_messages))
        self.assertTrue(any("generic `Misc`" in message for message in video_messages))
        self.assertTrue(any("does not map this BibLaTeX field" in message for message in thesis_messages))

    def test_mapping_watchpoints_identify_known_data_loss(self) -> None:
        entries = [
            haya.BibEntry(
                key="book",
                entry_type="book",
                fields={
                    "title": "{Title}",
                    "subtitle": "{Subtitle}",
                    "titleaddon": "{Title addon}",
                    "organization": "{Org}",
                    "institution": "{Institution}",
                    "url": "{https://example.test}",
                    "month": "mar",
                },
            )
        ]

        warnings = haya._diagnostic_warnings(entries)
        messages = " ".join(message for _, message in warnings)
        self.assertIn("ignores these fields", messages)
        self.assertIn("precedence", messages)
        self.assertIn("urldate", messages)
        self.assertIn("typed `date`", messages)

    def test_typst_probe_uses_relative_paths_and_cites_each_entry(self) -> None:
        root = haya.ROOT
        bibliography = root / "tests" / "fixtures" / "bibliography" / "citation_rules.bib"
        style = root / "src" / "bibliography" / "bibliography_style.csl"
        probe = root / ".build" / "haya" / "probe" / "typst-preview.typ"
        entries = [
            haya.BibEntry("alpha", "book", {"title": "{A}"}),
            haya.BibEntry("beta:2025", "article", {"title": "{B}"}),
        ]

        source = haya._typst_probe_source(bibliography, style, entries, probe)

        self.assertIn('#cite(label("alpha"))', source)
        self.assertIn('#cite(label("beta:2025"))', source)
        self.assertIn("style:", source)
        self.assertIn("bibliography_style.csl", source)


class ProjectCslOutputTests(unittest.TestCase):
    def _payload(self) -> dict[str, object]:
        return {
            "hayagriva_version": "0.10.1",
            "style_title": "ABNT — Autor-data",
            "bibliography": {
                "hanging_indent": False,
                "line_spacing": 1,
                "entry_spacing": 0,
                "second_field_align": None,
                "item_count": 2,
            },
            "items": [
                {
                    "key": "second",
                    "plain": "SILVA, Ana. Second title.",
                    "html": "SILVA, Ana. <b>Second title</b>.",
                    "first_field_plain": None,
                },
                {
                    "key": "first",
                    "plain": "ALMEIDA, Bruno. First title.",
                    "html": "ALMEIDA, Bruno. <b>First title</b>.",
                    "first_field_plain": "ALMEIDA, Bruno",
                },
            ],
        }

    def test_validates_direct_runner_json_and_keeps_csl_order(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / "runner.json"
            payload = self._payload()
            output.write_text(json.dumps(payload), encoding="utf-8")

            validated, error = haya._validate_project_csl_output(output)

        self.assertIsNone(error)
        self.assertEqual([item["key"] for item in validated["items"]], ["second", "first"])

    def test_rejects_duplicate_keys(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / "runner.json"
            payload = self._payload()
            payload["items"][1]["key"] = "second"
            output.write_text(json.dumps(payload), encoding="utf-8")

            validated, error = haya._validate_project_csl_output(output)

        self.assertIsNone(validated)
        self.assertIn("duplicate bibliography key", error)

    def test_rejects_empty_rendered_item(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / "runner.json"
            payload = self._payload()
            payload["items"][0]["html"] = "  "
            output.write_text(json.dumps(payload), encoding="utf-8")

            validated, error = haya._validate_project_csl_output(output)

        self.assertIsNone(validated)
        self.assertIn("non-empty `html`", error)

    def test_rejects_wrong_engine_version(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / "runner.json"
            payload = self._payload()
            payload["hayagriva_version"] = "0.10.0"
            output.write_text(json.dumps(payload), encoding="utf-8")

            validated, error = haya._validate_project_csl_output(output)

        self.assertIsNone(validated)
        self.assertIn("version mismatch", error)

    def test_text_and_html_artifacts_preserve_keys_and_markup(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            text_path = Path(temporary) / "references.txt"
            html_path = Path(temporary) / "references.html"
            payload = self._payload()
            haya._write_project_csl_text(text_path, payload)
            haya._write_project_csl_html(html_path, payload)
            text = text_path.read_text(encoding="utf-8")
            document = html_path.read_text(encoding="utf-8")

        self.assertLess(text.index("[1] second"), text.index("[2] first"))
        self.assertIn("<b>Second title</b>", document)
        self.assertIn('data-key="second"', document)
        self.assertIn('lang="pt-BR"', document)

    def test_html_preview_sanitizes_untrusted_bibliography_markup(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            html_path = Path(temporary) / "references.html"
            payload = self._payload()
            payload["items"][0]["html"] = (
                '<b style="font-weight: bold; background: url(javascript:alert(1))">Safe</b>'
                '<script>alert(1)</script>'
                '<img src=x onerror="alert(1)">'
                '<a href="javascript:alert(1)" onclick="alert(2)">Unsafe link</a>'
                '<a href="https://example.org/reference" onclick="alert(3)">Safe link</a>'
            )
            haya._write_project_csl_html(html_path, payload)
            document = html_path.read_text(encoding="utf-8")

        self.assertIn('<b style="font-weight: bold">Safe</b>', document)
        self.assertNotIn("<script", document)
        self.assertNotIn("alert(1)", document)
        self.assertNotIn("<img", document)
        self.assertNotIn("onclick", document)
        self.assertNotIn("javascript:", document)
        self.assertIn('href="https://example.org/reference"', document)
        self.assertIn('rel="noopener noreferrer"', document)


class DirectCslCommandTests(unittest.TestCase):
    def test_csl_command_writes_direct_artifacts_without_typst(self) -> None:
        build_root = haya.ROOT / ".build" / "haya-unit-test-direct-csl"
        build_root.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=build_root) as temporary:
            temporary_path = Path(temporary)
            bibliography = temporary_path / "sample.bib"
            bibliography.write_text("@book{sample, title={Sample}}\n", encoding="utf-8")
            output_dir = temporary_path / "output"
            cargo = temporary_path / "cargo"
            rustc = temporary_path / "rustc"
            payload = ProjectCslOutputTests()._payload()
            payload["items"] = [dict(payload["items"][0], key="sample")]
            payload["bibliography"]["item_count"] = 1
            cargo.write_text(
                "#!/usr/bin/env python3\n"
                "import json, os, sys\n"
                "args = sys.argv[1:]\n"
                "if args == ['--version']:\n"
                "    print('cargo 1.85.0')\n"
                "elif args and args[0] == 'run':\n"
                "    assert os.environ.get('CARGO_TARGET_DIR', '').endswith('.build/haya-csl-runner-target')\n"
                f"    print(json.dumps({payload!r}, ensure_ascii=False))\n"
                "else:\n"
                "    raise SystemExit(2)\n",
                encoding="utf-8",
            )
            rustc.write_text(
                "#!/usr/bin/env python3\nprint('rustc 1.85.0')\n", encoding="utf-8"
            )
            cargo.chmod(0o755)
            rustc.chmod(0o755)
            args = Namespace(
                bibliography=bibliography,
                csl=haya.DEFAULT_CSL,
                output_dir=output_dir,
                cargo="cargo",
            )
            with mock.patch.object(
                haya.shutil,
                "which",
                side_effect=lambda name: {"cargo": str(cargo), "rustc": str(rustc)}.get(name),
            ), contextlib.redirect_stdout(io.StringIO()) as captured:
                result = haya.render_project_csl(args)

            self.assertEqual(result, 0)
            self.assertTrue((output_dir / "hayagriva-project-csl.json").is_file())
            self.assertTrue((output_dir / "hayagriva-project-csl.txt").is_file())
            self.assertTrue((output_dir / "hayagriva-project-csl.html").is_file())
            self.assertFalse((output_dir / "typst-preview.pdf").exists())
            self.assertIn("Rendered entries: 1", captured.getvalue())

    def test_parser_exposes_the_direct_csl_command(self) -> None:
        args = haya.build_parser().parse_args(["csl", "tests/fixtures/bibliography/hayagriva_mapping.bib"])
        self.assertEqual(args.command, "csl")
        self.assertIs(args.handler, haya.render_project_csl)
        self.assertEqual(args.cargo, "cargo")


class RenderTests(unittest.TestCase):
    def test_render_uses_explicit_default_style(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "sample.bib"
            bibliography.write_text("@book{sample, title={Sample}}\n", encoding="utf-8")
            args = Namespace(
                bibliography=bibliography,
                kind="reference",
                keys="all",
                style=None,
            )
            with mock.patch.object(haya, "_check_version"), mock.patch.object(
                haya, "_run_hayagriva"
            ) as run_hayagriva:
                result = haya.render(args)

        self.assertEqual(result, 0)
        command = run_hayagriva.call_args.args[0]
        self.assertEqual(command[-3:], ["reference", "--style", "apa"])


class PipelineTests(unittest.TestCase):
    def _write_fake_hayagriva(self, path: Path, yaml_output: str) -> None:
        path.write_text(
            "#!/usr/bin/env python3\n"
            "import sys\n"
            "args = sys.argv[1:]\n"
            "if args == ['--version']:\n"
            "    print('hayagriva 0.10.1')\n"
            "elif len(args) == 1:\n"
            f"    print({yaml_output!r}, end='')\n"
            "elif len(args) == 4 and args[1:] == ['reference', '--style', 'apa']:\n"
            "    print('SILVA, Ana. Sample. 2025.')\n"
            "else:\n"
            "    raise SystemExit(2)\n",
            encoding="utf-8",
        )
        path.chmod(0o755)

    def _write_fake_cargo(self, path: Path) -> None:
        payload = {
            "hayagriva_version": "0.10.1",
            "style_title": "ABNT — Autor-data",
            "bibliography": {
                "hanging_indent": False,
                "line_spacing": 1,
                "entry_spacing": 0,
                "second_field_align": None,
                "item_count": 1,
            },
            "items": [
                {
                    "key": "sample",
                    "plain": "SILVA, Ana. Sample. 2025.",
                    "html": "SILVA, Ana. <b>Sample</b>. 2025.",
                    "first_field_plain": None,
                }
            ],
        }
        path.write_text(
            "#!/usr/bin/env python3\n"
            "import json, os, sys\n"
            "args = sys.argv[1:]\n"
            "if args == ['--version']:\n"
            "    print('cargo 1.85.0')\n"
            "elif args and args[0] == 'run':\n"
            "    if not os.environ.get('CARGO_TARGET_DIR', '').endswith('.build/haya-csl-runner-target'):\n"
            "        raise SystemExit(71)\n"
            f"    print(json.dumps({payload!r}, ensure_ascii=False))\n"
            "else:\n"
            "    raise SystemExit(2)\n",
            encoding="utf-8",
        )
        path.chmod(0o755)

    def test_pipeline_records_direct_csl_and_typst_stages(self) -> None:
        build_root = haya.ROOT / ".build" / "haya-unit-test"
        build_root.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=build_root) as temporary:
            temporary_path = Path(temporary)
            bibliography = temporary_path / "sample.bib"
            bibliography.write_text(
                "@book{sample, author={Silva, Ana}, title={Sample}, date={2025}}\n",
                encoding="utf-8",
            )
            output_dir = temporary_path / "output"
            fake_hayagriva = temporary_path / "hayagriva"
            fake_cargo = temporary_path / "cargo"
            fake_rustc = temporary_path / "rustc"
            fake_typst = temporary_path / "typst"
            yaml_output = (
                'sample:\n'
                '  type: Book\n'
                '  author: Silva, Ana\n'
                '  title: Sample\n'
                '  date: 2025\n'
            )
            self._write_fake_hayagriva(fake_hayagriva, yaml_output)
            self._write_fake_cargo(fake_cargo)
            fake_rustc.write_text(
                "#!/usr/bin/env python3\nprint('rustc 1.85.0')\n", encoding="utf-8"
            )
            fake_typst.write_text(
                "#!/usr/bin/env python3\n"
                "import pathlib, sys\n"
                "args = sys.argv[1:]\n"
                "if args == ['--version']:\n"
                "    print('typst 0.15.1')\n"
                "else:\n"
                "    pathlib.Path(args[-1]).write_bytes(b'fake pdf')\n",
                encoding="utf-8",
            )
            fake_rustc.chmod(0o755)
            fake_typst.chmod(0o755)

            args = Namespace(
                bibliography=bibliography,
                csl=haya.DEFAULT_CSL,
                output_dir=output_dir,
                typst="typst",
            )
            executables = {
                "cargo": str(fake_cargo),
                "rustc": str(fake_rustc),
                "typst": str(fake_typst),
                "pdftotext": None,
            }
            with mock.patch.object(haya, "_hayagriva_executable", return_value=str(fake_hayagriva)), \
                mock.patch.object(haya.shutil, "which", side_effect=lambda name: executables.get(name)), \
                contextlib.redirect_stdout(io.StringIO()):
                result = haya.pipeline(args)

            self.assertEqual(result, 0)
            self.assertTrue((output_dir / "source-inventory.json").is_file())
            self.assertEqual((output_dir / "hayagriva.yaml").read_text(encoding="utf-8"), yaml_output)
            self.assertTrue((output_dir / "hayagriva-project-csl.json").is_file())
            self.assertTrue((output_dir / "hayagriva-project-csl.txt").is_file())
            self.assertTrue((output_dir / "hayagriva-project-csl.html").is_file())
            self.assertTrue((output_dir / "typst-preview.pdf").is_file())
            report = (output_dir / "report.md").read_text(encoding="utf-8")
            self.assertIn("Hayagriva type mapping", report)
            self.assertIn("Direct project CSL render", report)
            self.assertIn("Typst preview with project CSL", report)
            manifest = json.loads((output_dir / "run.json").read_text(encoding="utf-8"))
            self.assertEqual(manifest["hayagriva_version"], "0.10.1")
            self.assertEqual(manifest["cargo_version"], "cargo 1.85.0")
            self.assertEqual(manifest["rustc_version"], "rustc 1.85.0")
            self.assertEqual(manifest["direct_csl_hayagriva_version"], "0.10.1")
            self.assertEqual(manifest["direct_csl_entry_count"], 1)
            self.assertEqual(manifest["hayagriva_entry_count"], 1)
            self.assertEqual(
                manifest["stages"][1]["command"][-3:],
                ["reference", "--style", "apa"],
            )
            self.assertEqual(
                manifest["stages"][2]["command"][1:3],
                ["run", "--quiet"],
            )
            self.assertEqual(
                [stage["status"] for stage in manifest["stages"][:4]],
                ["passed", "passed", "passed", "passed"],
            )

    def test_pipeline_skips_direct_runner_without_cargo_but_keeps_typst_preview(self) -> None:
        build_root = haya.ROOT / ".build" / "haya-unit-test-no-cargo"
        build_root.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=build_root) as temporary:
            temporary_path = Path(temporary)
            bibliography = temporary_path / "sample.bib"
            bibliography.write_text("@book{sample, title={Sample}}\n", encoding="utf-8")
            output_dir = temporary_path / "output"
            fake_hayagriva = temporary_path / "hayagriva"
            fake_typst = temporary_path / "typst"
            self._write_fake_hayagriva(fake_hayagriva, "sample:\n  type: Book\n  title: Sample\n")
            fake_typst.write_text(
                "#!/usr/bin/env python3\n"
                "import pathlib, sys\n"
                "args = sys.argv[1:]\n"
                "if args == ['--version']:\n"
                "    print('typst 0.15.1')\n"
                "else:\n"
                "    pathlib.Path(args[-1]).write_bytes(b'fake pdf')\n",
                encoding="utf-8",
            )
            fake_typst.chmod(0o755)
            args = Namespace(
                bibliography=bibliography,
                csl=haya.DEFAULT_CSL,
                output_dir=output_dir,
                typst="typst",
            )
            with mock.patch.object(haya, "_hayagriva_executable", return_value=str(fake_hayagriva)), \
                mock.patch.object(
                    haya.shutil, "which", side_effect=lambda name: str(fake_typst) if name == "typst" else None
                ), \
                contextlib.redirect_stdout(io.StringIO()):
                result = haya.pipeline(args)

            self.assertEqual(result, 0)
            manifest = json.loads((output_dir / "run.json").read_text(encoding="utf-8"))
            stage_statuses = [stage["status"] for stage in manifest["stages"]]
            self.assertEqual(stage_statuses[:4], ["passed", "passed", "skipped", "passed"])
            self.assertEqual(manifest["direct_csl_entry_count"], None)
            report = (output_dir / "report.md").read_text(encoding="utf-8")
            self.assertIn("Cargo executable not found", report)
            self.assertIn("| Detail |", report)

    def test_pipeline_keeps_conversion_artifacts_when_typst_is_unavailable(self) -> None:
        build_root = haya.ROOT / ".build" / "haya-unit-test-no-typst"
        build_root.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=build_root) as temporary:
            temporary_path = Path(temporary)
            bibliography = temporary_path / "sample.bib"
            bibliography.write_text("@book{sample, title={Sample}, date={2025}}\n", encoding="utf-8")
            output_dir = temporary_path / "output"
            fake_hayagriva = temporary_path / "hayagriva"
            self._write_fake_hayagriva(fake_hayagriva, "sample:\n  type: Book\n  title: Sample\n")
            args = Namespace(
                bibliography=bibliography,
                csl=haya.DEFAULT_CSL,
                output_dir=output_dir,
                typst="typst",
            )
            with mock.patch.object(haya, "_hayagriva_executable", return_value=str(fake_hayagriva)), \
                mock.patch.object(haya.shutil, "which", return_value=None), \
                contextlib.redirect_stdout(io.StringIO()):
                result = haya.pipeline(args)

            self.assertEqual(result, 0)
            self.assertTrue((output_dir / "hayagriva.yaml").is_file())
            self.assertTrue((output_dir / "source-inventory.json").is_file())
            manifest = json.loads((output_dir / "run.json").read_text(encoding="utf-8"))
            stage_statuses = [stage["status"] for stage in manifest["stages"]]
            self.assertEqual(stage_statuses[:4], ["passed", "passed", "skipped", "skipped"])
            report = (output_dir / "report.md").read_text(encoding="utf-8")
            self.assertIn("Cargo executable not found", report)
            self.assertIn("Typst executable not found", report)
            self.assertIn("| Detail |", report)


if __name__ == "__main__":
    unittest.main()
