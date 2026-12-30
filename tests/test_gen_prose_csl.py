"""Tests for the canonical author-date CSL and its generated prose variant."""

from __future__ import annotations

import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "gen_prose_csl.py"
SOURCE = ROOT / "src" / "bibliography" / "bibliography_style.csl"
GENERATED = ROOT / "src" / "bibliography" / "bibliography_style_prose.csl"
CSL_NS = "http://purl.org/net/xbiblio/csl"
CSL = f"{{{CSL_NS}}}"

sys.path.insert(0, str(ROOT / "scripts"))
import gen_prose_csl  # noqa: E402


def parse(path: Path) -> ET.Element:
    return ET.parse(path).getroot()


def children(element: ET.Element, name: str | None = None) -> list[ET.Element]:
    return [
        child for child in list(element)
        if isinstance(child.tag, str) and (name is None or child.tag == CSL + name)
    ]


def one(elements: list[ET.Element], description: str) -> ET.Element:
    if len(elements) != 1:
        raise AssertionError(f"expected one {description}; found {len(elements)}")
    return elements[0]


def direct(element: ET.Element, name: str) -> ET.Element:
    return one(children(element, name), f"direct <{name}> child")


def descendants(element: ET.Element, name: str) -> list[ET.Element]:
    return list(element.iter(CSL + name))


def normalized(element: ET.Element) -> str:
    clone = ET.fromstring(ET.tostring(element, encoding="unicode"))
    for item in clone.iter():
        if item.text is not None and not item.text.strip():
            item.text = None
        if item.tail is not None and not item.tail.strip():
            item.tail = None
    return ET.tostring(clone, encoding="unicode")


class ProseCslGeneratorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.source_text = SOURCE.read_text(encoding="utf-8")
        cls.generated_text = GENERATED.read_text(encoding="utf-8")
        cls.source = parse(SOURCE)
        cls.generated = parse(GENERATED)

    def test_committed_prose_style_matches_generator(self) -> None:
        self.assertTrue(gen_prose_csl.check(SOURCE, GENERATED))

    def test_generation_is_deterministic(self) -> None:
        self.assertEqual(
            gen_prose_csl.transform(self.source_text),
            gen_prose_csl.transform(self.source_text),
        )

    def test_both_styles_are_valid_csl_xml(self) -> None:
        for root in (self.source, self.generated):
            self.assertEqual(root.tag, CSL + "style")
            self.assertEqual(root.get("version"), "1.0.2")
            self.assertEqual(root.get("class"), "in-text")
            self.assertEqual(root.get("default-locale"), "pt-BR")

    def test_new_style_does_not_retain_the_legacy_macro_layer(self) -> None:
        for root in (self.source, self.generated):
            self.assertEqual(descendants(root, "macro"), [])

    def test_parenthetical_citations_use_author_date_and_locator(self) -> None:
        citation = direct(self.source, "citation")
        self.assertEqual(citation.get("collapse"), "year")
        self.assertEqual(citation.get("disambiguate-add-givenname"), "true")
        self.assertEqual(citation.get("givenname-disambiguation-rule"), "by-cite")
        self.assertEqual(citation.get("disambiguate-add-year-suffix"), "true")
        citation_sort = direct(citation, "sort")
        self.assertEqual(
            [item.get("variable") for item in children(citation_sort, "key")],
            ["author", "issued", "title"],
        )

        layout = direct(citation, "layout")
        self.assertEqual(layout.get("prefix"), "(")
        self.assertEqual(layout.get("suffix"), ")")
        self.assertEqual(layout.get("delimiter"), "; ")

        main_group = direct(layout, "group")
        self.assertEqual(main_group.get("delimiter"), ", ")
        items = children(main_group)
        self.assertEqual([item.tag for item in items], [CSL + "names", CSL + "group", CSL + "group"])
        self.assertEqual(items[0].get("variable"), "author")

    def test_citations_abbreviate_four_or_more_authors(self) -> None:
        names = direct(direct(self.source, "citation").find(CSL + "layout").find(CSL + "group"), "names")
        name = direct(names, "name")
        self.assertEqual(name.get("form"), "short")
        self.assertEqual(name.get("et-al-min"), "4")
        self.assertEqual(name.get("et-al-use-first"), "1")
        self.assertEqual(name.get("delimiter-precedes-et-al"), "never")
        self.assertIsNone(name.get("and"))
        self.assertEqual(name.get("delimiter"), "; ")
        self.assertEqual(direct(names, "et-al").get("term"), "et-al")

    def test_name_and_option_uses_only_csl_supported_values(self) -> None:
        for root in (self.source, self.generated):
            for name in descendants(root, "name"):
                self.assertIn(name.get("and"), (None, "text", "symbol"))

    def test_generator_rejects_and_none_as_invalid_csl(self) -> None:
        invalid = self.source_text.replace(
            'delimiter="; "\n                        et-al-min=',
            'delimiter="; " and="none"\n                        et-al-min=',
            1,
        )
        self.assertNotEqual(invalid, self.source_text)
        with self.assertRaisesRegex(gen_prose_csl.CslStyleError, 'and="none"'):
            gen_prose_csl.transform(invalid)

    def test_et_al_is_italicized_in_both_citation_styles(self) -> None:
        for root in (self.source, self.generated):
            citation = direct(root, "citation")
            names = next(
                element for element in descendants(citation, "names")
                if element.get("variable") == "author"
            )
            et_al = direct(names, "et-al")
            self.assertEqual(et_al.get("term"), "et-al")
            self.assertEqual(et_al.get("font-style"), "italic")

    def test_citation_names_retain_given_names_for_disambiguation(self) -> None:
        citation_names = direct(direct(self.source, "citation").find(CSL + "layout").find(CSL + "group"), "names")
        name = direct(citation_names, "name")
        self.assertEqual(name.get("initialize"), "true")
        self.assertEqual(name.get("initialize-with"), ". ")
        self.assertEqual(descendants(name, "name-part"), [])

    def test_year_suffix_and_locator_are_separate_optional_groups(self) -> None:
        layout = direct(direct(self.source, "citation"), "layout")
        year_group, locator_group = children(direct(layout, "group"))[1:]
        self.assertEqual(len(children(year_group, "date")), 1)
        self.assertEqual(len(children(year_group, "text")), 1)
        self.assertEqual(direct(year_group, "text").get("variable"), "year-suffix")
        self.assertEqual(direct(locator_group, "label").get("variable"), "locator")
        self.assertEqual(direct(locator_group, "text").get("variable"), "locator")

    def test_bibliography_uses_single_line_spacing_without_csl_entry_gap(self) -> None:
        for root in (self.source, self.generated):
            bibliography = direct(root, "bibliography")
            self.assertEqual(bibliography.get("line-spacing"), "1")
            self.assertEqual(bibliography.get("entry-spacing"), "0")

    def test_bibliography_csl_does_not_request_author_truncation(self) -> None:
        bibliography = direct(self.source, "bibliography")
        author_names = [
            element for element in descendants(bibliography, "names")
            if element.get("variable") == "author"
        ]
        self.assertEqual(len(author_names), 1)
        name = direct(author_names[0], "name")
        self.assertEqual(name.get("initialize"), "false")
        self.assertEqual(name.get("name-as-sort-order"), "all")
        self.assertEqual(name.get("delimiter"), "; ")
        self.assertIsNone(name.get("and"))
        parts = {part.get("name") for part in descendants(name, "name-part")}
        self.assertEqual(parts, {"family", "given"})
        family = one(
            [part for part in descendants(name, "name-part") if part.get("name") == "family"],
            "family name part",
        )
        self.assertEqual(family.get("text-case"), "uppercase")
        bibliography_et_al = direct(author_names[0], "et-al")
        self.assertEqual(bibliography_et_al.get("term"), "et-al")
        self.assertEqual(bibliography_et_al.get("font-style"), "italic")
        for item in descendants(author_names[0], "name"):
            self.assertFalse(any(key.startswith("et-al-") for key in item.attrib))

    def test_reference_layout_groups_optional_parts_before_adding_punctuation(self) -> None:
        bibliography = direct(self.source, "bibliography")
        layout = direct(bibliography, "layout")
        self.assertEqual(layout.get("suffix"), ".")

        entry_group = direct(layout, "group")
        self.assertEqual(entry_group.get("delimiter"), ". ")
        choose = direct(entry_group, "choose")
        author_branch = direct(choose, "if")
        author_title_group = direct(author_branch, "group")
        self.assertEqual(author_title_group.get("delimiter"), ". ")
        self.assertEqual(len(children(author_title_group, "names")), 1)
        self.assertEqual(len(children(author_title_group, "text")), 1)
        authored_title = direct(author_title_group, "text")
        self.assertEqual(authored_title.get("variable"), "title")
        self.assertEqual(authored_title.get("font-weight"), "bold")
        self.assertIsNone(authored_title.get("font-style"))
        anonymous_title = direct(direct(choose, "else"), "text")
        self.assertEqual(anonymous_title.get("text-case"), "uppercase")
        self.assertIsNone(anonymous_title.get("font-weight"))

        publication_group = children(entry_group, "group")
        publication_group = one(publication_group, "publication/date group")
        self.assertEqual(publication_group.get("delimiter"), ", ")
        publication_parts = children(publication_group)
        self.assertEqual(publication_parts[0].tag, CSL + "group")
        self.assertEqual(publication_parts[0].get("delimiter"), ": ")
        self.assertEqual(publication_parts[1].tag, CSL + "date")

    def test_bibliography_et_al_is_italic_without_enabling_truncation(self) -> None:
        bibliography = direct(self.source, "bibliography")
        author_names = one(
            [element for element in descendants(bibliography, "names") if element.get("variable") == "author"],
            "bibliography author names",
        )
        et_al = direct(author_names, "et-al")
        self.assertEqual(et_al.get("term"), "et-al")
        self.assertEqual(et_al.get("font-style"), "italic")
        name = direct(author_names, "name")
        self.assertNotIn("et-al-min", name.attrib)
        self.assertNotIn("et-al-use-first", name.attrib)

    def test_prose_style_changes_only_citation_and_style_metadata(self) -> None:
        source_bibliography = direct(self.source, "bibliography")
        prose_bibliography = direct(self.generated, "bibliography")
        self.assertEqual(normalized(source_bibliography), normalized(prose_bibliography))

        source_citation = direct(self.source, "citation")
        prose_citation = direct(self.generated, "citation")
        self.assertEqual(source_citation.attrib, prose_citation.attrib)
        source_layout = direct(source_citation, "layout")
        prose_layout = direct(prose_citation, "layout")
        self.assertNotIn("prefix", prose_layout.attrib)
        self.assertNotIn("suffix", prose_layout.attrib)
        prose_group = direct(prose_layout, "group")
        names, date_group = children(prose_group)
        self.assertEqual(names.tag, CSL + "names")
        self.assertIsNone(date_group.get("prefix"))
        self.assertIsNone(date_group.get("suffix"))
        self.assertEqual(len(children(date_group)), 2)

        prose_name = direct(names, "name")
        self.assertEqual(prose_name.get("and"), "text")
        self.assertEqual(prose_name.get("delimiter"), ", ")
        self.assertEqual(prose_name.get("delimiter-precedes-last"), "never")
        self.assertEqual(direct(source_layout, "group").get("delimiter"), ", ")
        self.assertEqual(prose_group.get("delimiter"), " ")

    def test_generator_rejects_non_italic_et_al_term(self) -> None:
        invalid = self.source_text.replace(
            '<et-al term="et-al" font-style="italic" />',
            '<et-al term="et-al" />',
            1,
        )
        self.assertNotEqual(invalid, self.source_text)
        with self.assertRaises(gen_prose_csl.CslStyleError):
            gen_prose_csl.transform(invalid)

    def test_prose_metadata_is_distinct(self) -> None:
        source_info = direct(self.source, "info")
        prose_info = direct(self.generated, "info")
        source_id = direct(source_info, "id").text
        self.assertEqual(direct(prose_info, "id").text, source_id + "-prose")
        self.assertEqual(direct(prose_info, "title-short").text, "ABNT Prosa")
        self.assertIn("Prosa", direct(prose_info, "title").text or "")
        self_link = one(
            [link for link in children(prose_info, "link") if link.get("rel") == "self"],
            "prose self link",
        )
        self.assertEqual(self_link.get("href"), source_id + "-prose")

    def test_generator_rejects_source_without_citation_name(self) -> None:
        invalid = self.source_text.replace('<names variable="author">', '<names variable="editor">', 1)
        self.assertNotEqual(invalid, self.source_text)
        with self.assertRaises(gen_prose_csl.CslStyleError):
            gen_prose_csl.transform(invalid)

    def test_generator_rejects_bibliography_truncation(self) -> None:
        invalid = self.source_text.replace(
            'initialize="false"',
            'initialize="false" et-al-min="4" et-al-use-first="1"',
            1,
        )
        self.assertNotEqual(invalid, self.source_text)
        with self.assertRaises(gen_prose_csl.CslStyleError):
            gen_prose_csl.transform(invalid)


    def test_check_mode_reports_current_output(self) -> None:
        result = subprocess.run(
            [sys.executable, str(SCRIPT), "--check"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_write_mode_generates_a_valid_prose_style(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "generated.csl"
            result = subprocess.run(
                [sys.executable, str(SCRIPT), "--output", str(output)],
                cwd=ROOT,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(result.returncode, 0, result.stderr)
            generated = ET.parse(output).getroot()
            self.assertEqual(generated.tag, CSL + "style")
            self.assertEqual(gen_prose_csl.transform(self.source_text), output.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
