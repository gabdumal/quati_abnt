"""Source-level contracts for academic-work pagination and bibliography spacing."""

from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class PaginationAndBibliographySpacingTests(unittest.TestCase):
    def test_academic_work_defaults_to_anverso_only(self) -> None:
        template = (ROOT / "src/academic_work/template.typ").read_text(encoding="utf-8")
        page = (ROOT / "src/academic_work/components/page.typ").read_text(encoding="utf-8")
        self.assertIn("print_on_both_sides: false", template)
        self.assertIn('state("quati_abnt_print_on_both_sides", false)', page)

    def test_state_variables_and_typst_keys_use_the_same_name(self) -> None:
        declarations = []
        for path in (ROOT / "src").rglob("*.typ"):
            contents = path.read_text(encoding="utf-8")
            declarations.extend(re.findall(
                r'#let\s+(\w+_state)\s*=\s*state\(\s*"([^"]+)"', contents
            ))

        self.assertGreater(len(declarations), 0)
        for variable_name, state_key in declarations:
            expected_key = "quati_abnt_" + variable_name.removesuffix("_state")
            self.assertEqual(state_key, expected_key)

    def test_legacy_odd_page_filter_name_is_removed(self) -> None:
        paths = [
            path for folder in (ROOT / "src", ROOT / "template", ROOT / "tests", ROOT / "docs")
            for path in folder.rglob("*")
            if path.is_file() and path.suffix in {".typ", ".md"}
        ]
        for path in paths:
            contents = path.read_text(encoding="utf-8")
            self.assertNotIn("odd_page_" + "filter_enabled", contents, str(path))
            self.assertNotIn("state_for_odd_page_" + "filtering", contents, str(path))

    def test_bibliography_uses_a_full_simple_line_as_entry_gap(self) -> None:
        source = (ROOT / "src/bibliography/main.typ").read_text(encoding="utf-8")
        self.assertIn(
            "font_size_of_common_text + line_leading_of_common_text",
            source,
        )
        self.assertIn("spacing: paragraph_spacing_of_reference_entries", source)
        self.assertIn("show block: set block(above: auto, below: auto)", source)
        self.assertIn("show heading: it =>", source)
        self.assertGreaterEqual(source.count("set block(above: auto, below: auto)"), 2)
        self.assertIn("spacing: paragraph_spacing_of_common_text", source)

    def test_native_page_counter_is_the_pagination_source_of_truth(self) -> None:
        page = (ROOT / "src/academic_work/components/page.typ").read_text(encoding="utf-8")
        template = (ROOT / "src/academic_work/template.typ").read_text(encoding="utf-8")
        self.assertIn('counter(page).display("1")', page)
        self.assertIn("here().page()", page)
        self.assertIn('numbering: "1"', template)
        self.assertNotIn("page_counter_of_document", page)
        self.assertNotIn("state_for_page_counting", page)

    def test_exclusion_wrapper_restores_the_title_page_number_after_any_content_span(self) -> None:
        page = (ROOT / "src/academic_work/components/page.typ").read_text(encoding="utf-8")
        fixture = ROOT / "tests/fixtures/api/page_count_exclusion_spans_multiple_pages.typ"
        self.assertIn("#let exclude_content_from_page_count", page)
        self.assertIn("counter(page).update(first_page_number_state.get())", page)
        self.assertNotIn("first_physical_page", page)
        self.assertNotIn("last_physical_page", page)
        self.assertNotIn("excluded_page_count", page)
        self.assertNotIn("counter(page).update(n => n -", page)
        self.assertTrue(fixture.is_file())
        fixture_source = fixture.read_text(encoding="utf-8")
        self.assertIn("lorem(250)", fixture_source)
        self.assertIn("first_page_number_state.update(7)", fixture_source)
        self.assertIn("assert(excluded_page_count > 1)", fixture_source)

    def test_title_page_resets_native_counter_and_cataloging_verso_is_excluded(self) -> None:
        title = (ROOT / "src/academic_work/pages/pre_textual/title_page.typ").read_text(encoding="utf-8")
        cataloging = (ROOT / "src/academic_work/pages/pre_textual/cataloging_in_publication.typ").read_text(encoding="utf-8")
        custom_cataloging = (ROOT / "src/academic_work/pages/pre_textual/custom_cataloging_in_publication.typ").read_text(encoding="utf-8")
        self.assertIn("counter(page).update(first_page_number_state.get())", title)
        self.assertIn("exclude_content_from_page_count", cataloging)
        self.assertIn("exclude_content_from_page_count", custom_cataloging)
        self.assertIn("#page()[", custom_cataloging)

    def test_cataloging_record_supports_pages_only(self) -> None:
        cataloging = (ROOT / "src/academic_work/pages/pre_textual/cataloging_in_publication.typ").read_text(encoding="utf-8")
        template_example = (ROOT / "template/academic_work/content/pre_textual.typ").read_text(encoding="utf-8")
        docs = (ROOT / "docs/templates.md").read_text(encoding="utf-8")
        self.assertIn('str(counted_pages) + " p."', cataloging)
        self.assertIn("counter(page).final().first() - first_page_number_state.get() + 1", cataloging)
        self.assertNotIn("cataloging_extent_unit", cataloging + template_example + docs)
        self.assertNotIn('"leaves"', cataloging + template_example + docs)
        self.assertNotIn('" f."', cataloging)

    def test_first_page_number_supports_continuous_numbering_across_volumes(self) -> None:
        template = (ROOT / "src/academic_work/template.typ").read_text(encoding="utf-8")
        validation = (ROOT / "src/common/components/validation.typ").read_text(encoding="utf-8")
        docs = (ROOT / "docs/templates.md").read_text(encoding="utf-8")
        generated_main = (ROOT / "template/academic_work/main.typ").read_text(encoding="utf-8")
        self.assertIn("first_page_number: 1", template)
        self.assertIn("first_page_number: 1", generated_main)
        self.assertIn('require_positive_integer(first_page_number, "first_page_number")', template)
        self.assertIn("#let require_positive_integer", validation)
        self.assertIn("first_page_number", docs)

    def test_academic_work_page_number_appears_only_in_the_header(self) -> None:
        template = (ROOT / "src/academic_work/template.typ").read_text(encoding="utf-8")
        self.assertIn("number-align: top + end", template)
        self.assertIn("header: format_header(", template)
        self.assertIn("footer: none", template)

    def test_old_custom_page_counter_and_leaf_conversion_are_removed(self) -> None:
        paths = [
            path for folder in (ROOT / "src", ROOT / "template", ROOT / "docs")
            for path in folder.rglob("*")
            if path.is_file() and path.suffix in {".typ", ".md"}
        ]
        for path in paths:
            contents = path.read_text(encoding="utf-8")
            self.assertNotIn("page_counter_of_document", contents, str(path))
            self.assertNotIn("state_for_page_counting", contents, str(path))
            self.assertNotIn("exclude_page_from_document_page_count", contents, str(path))
            self.assertNotIn("cataloging_extent_unit", contents, str(path))


if __name__ == "__main__":
    unittest.main()
