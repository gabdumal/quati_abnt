from __future__ import annotations

import sys
import tempfile
import unittest
from argparse import Namespace
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import haya  # noqa: E402
from haya import parse_bib_entries  # noqa: E402


class BibTeXParserTests(unittest.TestCase):
    def test_reads_fields_with_nested_braces_and_commas(self) -> None:
        source = r'''@article{nested,
  title = {A title, with {nested, protected} commas},
  month = {jan},
  pages = {12--19},
  note = "A quoted, comma-separated value",
}
'''

        entries = parse_bib_entries(source)

        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0].key, "nested")
        self.assertEqual(entries[0].entry_type, "article")
        self.assertEqual(
            set(entries[0].fields), {"title", "month", "pages", "note"}
        )
        self.assertIn("nested, protected", entries[0].fields["title"])

    def test_supports_parenthesized_entries_and_case_insensitive_fields(self) -> None:
        source = '''@Book(Parens,
  TITLE = "A title (with parentheses, and commas)",
  Organization = {Publisher},
  Page = {5},
)
'''

        entries = parse_bib_entries(source)

        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0].key, "Parens")
        self.assertEqual(
            set(entries[0].fields), {"title", "organization", "page"}
        )

    def test_skips_comments_preambles_and_string_definitions(self) -> None:
        source = r'''% @book{ignored, title={comment}}
@string{journal = {A Journal}}
@preamble{"\\newcommand"}
@comment{This contains @book{also_ignored, title={ignored}}}
@book{kept, title={A real entry}}
'''

        entries = parse_bib_entries(source)

        self.assertEqual([entry.key for entry in entries], ["kept"])

    def test_ignores_top_level_comments_inside_entries(self) -> None:
        source = """@book{with_comments, % comma, fake = {value}
  title = {A title}, % another comma, fake = {field}
  pages = {4},
}
"""

        entries = parse_bib_entries(source)

        self.assertEqual(len(entries), 1)
        self.assertEqual(entries[0].key, "with_comments")
        self.assertEqual(set(entries[0].fields), {"title", "pages"})

    def test_inspect_preserves_hayagriva_argument_order(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "references.bib"
            bibliography.write_text("@book{entry, title={Title}}", encoding="utf-8")
            args = Namespace(
                bibliography=bibliography,
                input_format="biblatex",
                key="entry",
            )
            output = StringIO()
            with redirect_stdout(output), patch.object(
                haya, "_check_version"
            ), patch.object(
                haya, "_run_hayagriva", return_value="entry:\n  type: Book\n"
            ) as run:
                self.assertEqual(haya.inspect(args), 0)
            self.assertIn("entry:", output.getvalue())

        self.assertEqual(
            run.call_args.args[0],
            ["--format", "biblatex", "--key", "entry", str(bibliography.resolve())],
        )

    def test_render_all_references_preserves_hayagriva_arguments(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "references.bib"
            style = Path(temporary) / "style.csl"
            bibliography.write_text("@book{entry, title={Title}}", encoding="utf-8")
            style.write_text("<style />", encoding="utf-8")
            args = Namespace(
                bibliography=bibliography,
                csl=style,
                input_format="biblatex",
                keys="all",
                kind="reference",
            )
            with patch.object(haya, "_check_version"), patch.object(
                haya, "_run_hayagriva"
            ) as run:
                self.assertEqual(haya.render(args), 0)

        self.assertEqual(
            run.call_args.args[0],
            [
                "--format", "biblatex", str(bibliography.resolve()),
                "reference", "--csl", str(style.resolve()), "-n",
            ],
        )

    def test_render_grouped_citation_preserves_hayagriva_arguments(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "references.bib"
            style = Path(temporary) / "style.csl"
            bibliography.write_text("@book{entry, title={Title}}", encoding="utf-8")
            style.write_text("<style />", encoding="utf-8")
            args = Namespace(
                bibliography=bibliography,
                csl=style,
                input_format="biblatex",
                keys="first,second",
                kind="citation",
            )
            with patch.object(haya, "_check_version"), patch.object(
                haya, "_run_hayagriva"
            ) as run:
                self.assertEqual(haya.render(args), 0)

        self.assertEqual(
            run.call_args.args[0],
            [
                "--format", "biblatex", str(bibliography.resolve()),
                "cite", "--key", "first,second", "--csl", str(style.resolve()),
            ],
        )

    def test_audit_reports_source_watchpoints_and_entry_type_mapping(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "references.bib"
            bibliography.write_text(
                "@article{entry, title={Title}, page={7}, organization={Org}, month={mar}}",
                encoding="utf-8",
            )
            args = Namespace(bibliography=bibliography, input_format="biblatex")
            output = StringIO()
            parsed_entry = "entry:\n  type: Article\n  date: 2024\n"
            with redirect_stdout(output), patch.object(
                haya, "_check_version", return_value="0.10.1"
            ), patch.object(
                haya, "_run_hayagriva", side_effect=[parsed_entry, parsed_entry]
            ) as run:
                self.assertEqual(haya.audit(args), 0)

        text = output.getvalue()
        self.assertIn("uses `page` without `pages`", text)
        self.assertIn("uses `organization`", text)
        self.assertIn("month may be lost", text)
        self.assertIn("entry: Article", text)
        self.assertEqual(run.call_count, 2)

    def test_citation_rendering_rejects_all_before_running_hayagriva(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            bibliography = Path(temporary) / "references.bib"
            style = Path(temporary) / "style.csl"
            bibliography.write_text("@book{entry, title={Title}}", encoding="utf-8")
            style.write_text("<style />", encoding="utf-8")
            args = Namespace(
                bibliography=bibliography,
                csl=style,
                input_format="biblatex",
                keys="all",
                kind="citation",
            )
            with patch.object(haya, "_check_version") as version_check:
                with self.assertRaisesRegex(haya.HayaError, "explicit key"):
                    haya.render(args)
            version_check.assert_not_called()

    def test_keeps_month_and_date_fields_distinct(self) -> None:
        source = '''
@article{month_only, title={One}, month=mar}
@article{date_set, title={Two}, month=mar, date={2025-03}}
'''

        entries = parse_bib_entries(source)

        self.assertEqual(entries[0].fields.keys(), {"title", "month"})
        self.assertEqual(entries[1].fields.keys(), {"title", "month", "date"})


if __name__ == "__main__":
    unittest.main()
