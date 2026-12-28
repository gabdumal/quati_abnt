"""Unit tests for deterministic generation of the prose CSL style."""

from __future__ import annotations

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from xml.dom import Node, minidom

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "gen_prose_csl.py"
SOURCE = ROOT / "src" / "bibliography" / "bibliography_style.csl"
GENERATED = ROOT / "src" / "bibliography" / "bibliography_style_prose.csl"
BIB_FIXTURE = ROOT / "tests" / "fixtures" / "bibliography" / "citation_author_rules.bib"
TYP_FIXTURE = ROOT / "tests" / "modules" / "bibliography" / "citation_author_rules.typ"
CSL_NS = "http://purl.org/net/xbiblio/csl"

sys.path.insert(0, str(ROOT / "scripts"))
import gen_prose_csl  # noqa: E402


def parse_style(path_or_text: Path | str) -> minidom.Document:
    if isinstance(path_or_text, Path):
        return minidom.parse(str(path_or_text))
    return minidom.parseString(path_or_text)


def descendants(parent: Node, local_name: str) -> list[minidom.Element]:
    return [
        item
        for item in parent.getElementsByTagNameNS(CSL_NS, local_name)
        if item.namespaceURI == CSL_NS and item.localName == local_name
    ]


def direct_children(parent: Node, local_name: str | None = None) -> list[minidom.Element]:
    return [
        item
        for item in parent.childNodes
        if item.nodeType == Node.ELEMENT_NODE
        and item.namespaceURI == CSL_NS
        and (local_name is None or item.localName == local_name)
    ]


def direct_child(parent: Node, local_name: str) -> minidom.Element:
    items = direct_children(parent, local_name)
    if len(items) != 1:
        raise AssertionError(f"expected one direct {local_name} child; found {len(items)}")
    return items[0]


def named_macro(document: minidom.Document, name: str) -> minidom.Element:
    matches = [
        item for item in descendants(document.documentElement, "macro")
        if item.getAttribute("name") == name
    ]
    if len(matches) != 1:
        raise AssertionError(f"expected one {name} macro; found {len(matches)}")
    return matches[0]


def normalized_xml(element: minidom.Element) -> str:
    """Serialize a subtree without indentation-only text nodes."""
    clone = element.cloneNode(deep=True)

    def remove_indent(node: Node) -> None:
        for child in list(node.childNodes):
            if child.nodeType == Node.TEXT_NODE and not child.data.strip():
                node.removeChild(child)
                child.unlink()
            else:
                remove_indent(child)

    remove_indent(clone)
    return clone.toxml()


class ProseCslGeneratorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.source_text = SOURCE.read_text(encoding="utf-8")
        cls.generated_text = GENERATED.read_text(encoding="utf-8")
        cls.source = parse_style(cls.source_text)
        cls.generated = parse_style(cls.generated_text)

    def test_committed_prose_style_matches_generator(self) -> None:
        self.assertTrue(gen_prose_csl.check(SOURCE, GENERATED))

    def test_default_paths_point_to_the_bibliography_module(self) -> None:
        self.assertEqual(gen_prose_csl.DEFAULT_SOURCE, SOURCE)
        self.assertEqual(gen_prose_csl.DEFAULT_OUTPUT, GENERATED)

    def test_generation_is_deterministic(self) -> None:
        first = gen_prose_csl.transform(self.source_text)
        second = gen_prose_csl.transform(self.source_text)
        self.assertEqual(first, second)

    def test_source_and_generated_styles_are_valid_xml(self) -> None:
        self.assertEqual(self.source.documentElement.localName, "style")
        self.assertEqual(self.generated.documentElement.localName, "style")

    def test_bibliography_subtree_is_unchanged(self) -> None:
        source_document = gen_prose_csl._parse(self.source_text)
        generated_document = gen_prose_csl._parse(self.generated_text)
        source_bibliography = gen_prose_csl._direct(source_document.root, "bibliography")
        generated_bibliography = gen_prose_csl._direct(generated_document.root, "bibliography")
        source_bytes = source_document.source[source_bibliography.start:source_bibliography.end]
        generated_bytes = generated_document.source[generated_bibliography.start:generated_bibliography.end]
        self.assertEqual(source_bytes, generated_bytes)

    def test_generator_preserves_source_formatting_outside_changed_nodes(self) -> None:
        self.assertIn('    <bibliography hanging-indent="false" entry-spacing="1">', self.generated_text)
        self.assertIn('    <macro name="names-bibliography">', self.generated_text)
        self.assertIn('    <name-part name="given" />', self.generated_text)
        self.assertNotIn('<style xmlns="http://purl.org/net/xbiblio/csl" version=', self.generated_text)

    def test_both_styles_abbreviate_only_citations_with_four_or_more_authors(self) -> None:
        for document in (self.source, self.generated):
            citation_names_matches = [
                item for item in descendants(named_macro(document, "names-citation"), "names")
                if item.getAttribute("variable") == "author"
            ]
            self.assertEqual(len(citation_names_matches), 1)
            citation_names = citation_names_matches[0]
            citation_name = direct_child(citation_names, "name")
            self.assertEqual(citation_name.getAttribute("et-al-min"), "4")
            self.assertEqual(citation_name.getAttribute("et-al-use-first"), "1")
            self.assertEqual(citation_name.getAttribute("delimiter-precedes-et-al"), "never")
            et_al = direct_child(citation_names, "et-al")
            self.assertEqual(et_al.getAttribute("term"), "et-al")

            bibliography_names_matches = [
                item for item in descendants(named_macro(document, "names-bibliography"), "names")
                if item.getAttribute("variable") == "author"
            ]
            self.assertEqual(len(bibliography_names_matches), 1)
            bibliography_names = bibliography_names_matches[0]
            bibliography_name = direct_child(bibliography_names, "name")
            self.assertFalse(bibliography_name.hasAttribute("et-al-min"))
            self.assertFalse(bibliography_name.hasAttribute("et-al-use-first"))
            self.assertEqual(direct_children(bibliography_names, "et-al"), [])

            all_et_al = descendants(document.documentElement, "et-al")
            self.assertEqual(len(all_et_al), 1)
            self.assertEqual(all_et_al[0].getAttribute("term"), "et-al")

    def test_both_citation_forms_keep_given_names_for_disambiguation(self) -> None:
        for document in (self.source, self.generated):
            citation = direct_child(document.documentElement, "citation")
            self.assertEqual(citation.getAttribute("disambiguate-add-givenname"), "true")
            self.assertEqual(citation.getAttribute("givenname-disambiguation-rule"), "by-cite")
            name = descendants(named_macro(document, "names-citation"), "name")[0]
            self.assertEqual(name.getAttribute("initialize"), "true")
            self.assertEqual(name.getAttribute("initialize-with"), ". ")
            self.assertEqual(
                {part.getAttribute("name") for part in descendants(name, "name-part")},
                {"family", "given"},
            )

    def test_bibliography_xml_keeps_every_author_in_full_name_form(self) -> None:
        """Both CSL outputs must keep complete, uninitialized names in references."""
        for document in (self.source, self.generated):
            macro = named_macro(document, "names-bibliography")
            names = [
                item for item in descendants(macro, "names")
                if item.getAttribute("variable") == "author"
            ]
            self.assertEqual(len(names), 1)
            names_element = names[0]
            name = direct_child(names_element, "name")

            # ABNT references use full given names and uppercase family names.
            self.assertEqual(name.getAttribute("initialize"), "false")
            self.assertEqual(name.getAttribute("name-as-sort-order"), "all")
            self.assertEqual(name.getAttribute("delimiter"), "; ")
            self.assertEqual(name.getAttribute("delimiter-precedes-last"), "always")
            parts = {
                part.getAttribute("name"): part
                for part in descendants(name, "name-part")
            }
            self.assertEqual(set(parts), {"family", "given"})
            self.assertEqual(parts["family"].getAttribute("text-case"), "uppercase")
            self.assertFalse(parts["given"].hasAttribute("text-case"))

            # No CSL truncation control may appear anywhere in the bibliography macro.
            for element in [macro, *descendants(macro, "names"), *descendants(macro, "name")]:
                self.assertFalse(
                    any(attribute.startswith("et-al-") for attribute in element.attributes.keys()),
                    f"unexpected author truncation on <{element.localName}>",
                )
            self.assertEqual(descendants(macro, "et-al"), [])

    def test_citation_abbreviation_is_not_a_bibliography_abbreviation(self) -> None:
        """The source and generated XML express separate cite/list policies."""
        for document in (self.source, self.generated):
            citation_macro = named_macro(document, "names-citation")
            citation_names = next(
                item for item in descendants(citation_macro, "names")
                if item.getAttribute("variable") == "author"
            )
            citation_name = direct_child(citation_names, "name")
            self.assertEqual(citation_name.getAttribute("et-al-min"), "4")
            self.assertEqual(citation_name.getAttribute("et-al-use-first"), "1")
            self.assertEqual(
                [(item.getAttribute("term")) for item in direct_children(citation_names, "et-al")],
                ["et-al"],
            )

            bibliography_macro = named_macro(document, "names-bibliography")
            bibliography_names = next(
                item for item in descendants(bibliography_macro, "names")
                if item.getAttribute("variable") == "author"
            )
            bibliography_name = direct_child(bibliography_names, "name")
            self.assertFalse(bibliography_name.hasAttribute("et-al-min"))
            self.assertFalse(bibliography_name.hasAttribute("et-al-use-first"))
            self.assertEqual(direct_children(bibliography_names, "et-al"), [])

    def test_prose_variant_uses_portuguese_conjunction_and_comma_delimiters(self) -> None:
        name = descendants(named_macro(self.generated, "names-citation"), "name")[0]
        self.assertEqual(name.getAttribute("form"), "short")
        self.assertEqual(name.getAttribute("and"), "text")
        self.assertEqual(name.getAttribute("delimiter"), ", ")
        self.assertEqual(name.getAttribute("delimiter-precedes-last"), "never")
        self.assertEqual(name.getAttribute("name-as-sort-order"), "all")
        self.assertEqual(name.getAttribute("sort-separator"), ", ")

    def test_prose_variant_moves_date_and_locator_after_author(self) -> None:
        citation = direct_child(self.generated.documentElement, "citation")
        layout = direct_child(citation, "layout")
        self.assertEqual(layout.getAttribute("prefix"), "")
        self.assertEqual(layout.getAttribute("suffix"), "")
        outer_group = direct_child(layout, "group")
        children = direct_children(outer_group)
        self.assertEqual(len(children), 2)
        self.assertEqual(children[0].getAttribute("macro"), "names-citation")
        date_group = children[1]
        self.assertEqual(date_group.localName, "group")
        self.assertEqual(date_group.getAttribute("prefix"), "(")
        self.assertEqual(date_group.getAttribute("suffix"), ")")
        date_elements = direct_children(date_group)
        self.assertEqual(
            [(element.localName, element.getAttribute("macro") or element.getAttribute("variable")) for element in date_elements],
            [("text", "date-year"), ("text", "year-suffix"), ("text", "citation-locator")],
        )

    def test_canonical_style_retains_parenthetical_syntax(self) -> None:
        citation = direct_child(self.source.documentElement, "citation")
        layout = direct_child(citation, "layout")
        self.assertEqual(layout.getAttribute("prefix"), "(")
        self.assertEqual(layout.getAttribute("suffix"), ")")
        names, *_ = direct_children(direct_child(layout, "group"))
        self.assertEqual(names.getAttribute("suffix"), ", ")

    def test_prose_metadata_is_distinct(self) -> None:
        source_info = direct_child(self.source.documentElement, "info")
        prose_info = direct_child(self.generated.documentElement, "info")
        source_id = direct_child(source_info, "id").firstChild.data
        prose_id = direct_child(prose_info, "id").firstChild.data
        self.assertIn("Prosa", direct_child(prose_info, "title").firstChild.data)
        self.assertEqual(direct_child(prose_info, "title-short").firstChild.data, "ABNT Prosa")
        self.assertEqual(prose_id, source_id + "-prose")
        self_link = [
            link for link in direct_children(prose_info, "link")
            if link.getAttribute("rel") == "self"
        ]
        self.assertEqual(len(self_link), 1)
        self.assertEqual(self_link[0].getAttribute("href"), prose_id)

    def test_prose_comments_identify_the_correct_variant(self) -> None:
        self.assertIn("variante para citações em prosa", self.generated_text)
        self.assertIn("CITAÇÃO EM PROSA — NBR 10520:2023", self.generated_text)
        self.assertIn("Para citações parentéticas, use bibliography_style.csl", self.generated_text)

    def test_generator_rejects_missing_citation_et_al(self) -> None:
        broken = self.source_text.replace('            <et-al term="et-al" />\n', "", 1)
        self.assertNotEqual(broken, self.source_text)
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "must contain exactly one <et-al"):
            gen_prose_csl.transform(broken)

    def test_generator_rejects_et_al_in_bibliography_names(self) -> None:
        macro_start = self.source_text.index('<macro name="names-bibliography">')
        macro_end = self.source_text.index('</macro>', macro_start)
        prefix = self.source_text[:macro_start]
        macro = self.source_text[macro_start:macro_end]
        suffix = self.source_text[macro_end:]
        macro = macro.replace('</name>', '</name>\n            <et-al term="et-al" />', 1)
        broken = prefix + macro + suffix
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "must not contain an <et-al>"):
            gen_prose_csl.transform(broken)

    def test_generator_rejects_et_al_truncation_in_bibliography(self) -> None:
        macro_start = self.source_text.index('<macro name="names-bibliography">')
        macro_end = self.source_text.index('</macro>', macro_start)
        prefix = self.source_text[:macro_start]
        macro = self.source_text[macro_start:macro_end]
        suffix = self.source_text[macro_end:]
        macro = macro.replace('<name\n', '<name\n                et-al-min="4"\n                et-al-use-first="1"\n', 1)
        broken = prefix + macro + suffix
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "must list every author"):
            gen_prose_csl.transform(broken)

    def test_generator_rejects_unexpected_citation_layout(self) -> None:
        broken = self.source_text.replace(
            '<text macro="date-year" />',
            '<text variable="issued" />',
            1,
        )
        self.assertNotEqual(broken, self.source_text)
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "unexpected name/date/year/locator element"):
            gen_prose_csl.transform(broken)

    def test_generation_failure_does_not_overwrite_existing_output(self) -> None:
        with tempfile.TemporaryDirectory(prefix="quati-csl-failure-") as directory:
            source = Path(directory) / "broken.csl"
            output = Path(directory) / "prose.csl"
            source.write_text('<style xmlns="http://purl.org/net/xbiblio/csl">', encoding="utf-8")
            original_output = "keep this valid output\n"
            output.write_text(original_output, encoding="utf-8")
            with self.assertRaises(gen_prose_csl.CslTransformError):
                gen_prose_csl.generate(source, output)
            self.assertEqual(output.read_text(encoding="utf-8"), original_output)

    def test_generator_rejects_missing_given_name_part(self) -> None:
        macro_start = self.source_text.index('<macro name="names-citation">')
        prefix, macro_and_rest = self.source_text[:macro_start], self.source_text[macro_start:]
        broken_macro = macro_and_rest.replace('<name-part name="given" />', "", 1)
        self.assertNotEqual(broken_macro, macro_and_rest)
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "given names"):
            gen_prose_csl.transform(prefix + broken_macro)

    def test_generator_rejects_malformed_xml(self) -> None:
        with self.assertRaisesRegex(gen_prose_csl.CslTransformError, "cannot parse CSL as XML"):
            gen_prose_csl.transform('<style xmlns="http://purl.org/net/xbiblio/csl">')

    def test_citation_author_fixture_covers_requested_cases(self) -> None:
        bib = BIB_FIXTURE.read_text(encoding="utf-8")
        typ = TYP_FIXTURE.read_text(encoding="utf-8")
        self.assertIn("Nogueira, Nina and Oliveira, Otto and Pereira, Paula", bib)
        self.assertIn("Almeida, Alice and Barros, Bruno and Costa, Carla and Duarte, Daniel", bib)
        self.assertIn("Silva, Alice Maria", bib)
        self.assertIn("Silva, Bruno Roberto", bib)
        self.assertIn("Ramos, Rafael Augusto", bib)
        self.assertEqual(bib.count("author    = {Ramos, Rafael Augusto}"), 2)
        self.assertIn("@three_authors_2023", typ)
        self.assertIn("#cite_prose(<three_authors_2023>)", typ)
        self.assertIn("@four_authors_2023", typ)
        self.assertIn("#cite_prose(<four_authors_2023>)", typ)
        self.assertIn("@silva_alice_2023", typ)
        self.assertIn("@silva_bruno_2023", typ)
        self.assertIn("@ramos_2023_first", typ)
        self.assertIn("@ramos_2023_second", typ)
        self.assertIn("#bibliography(", typ)

    def test_cli_write_and_check_modes(self) -> None:
        with tempfile.TemporaryDirectory(prefix="quati-csl-test-") as directory:
            source = Path(directory) / "canonical.csl"
            output = Path(directory) / "prose.csl"
            source.write_text(self.source_text, encoding="utf-8")

            write_result = subprocess.run(
                [sys.executable, str(SCRIPT), "--source", str(source), "--output", str(output)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(write_result.returncode, 0, write_result.stderr)
            self.assertTrue(output.is_file())

            check_result = subprocess.run(
                [sys.executable, str(SCRIPT), "--source", str(source), "--output", str(output), "--check"],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(check_result.returncode, 0, check_result.stderr)

            output.write_text(output.read_text(encoding="utf-8") + "<!-- stale -->\n", encoding="utf-8")
            stale_result = subprocess.run(
                [sys.executable, str(SCRIPT), "--source", str(source), "--output", str(output), "--check"],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(stale_result.returncode, 1)
            self.assertIn("out of date", stale_result.stderr)


if __name__ == "__main__":
    unittest.main()
