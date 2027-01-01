use std::collections::BTreeSet;

use quati_haya_csl_runner::{HAYAGRIVA_VERSION, render_bibliography};

const BIBLIOGRAPHY: &str =
    include_str!("../../../tests/fixtures/bibliography/hayagriva_mapping.bib");
const CSL: &str = include_str!("../../../src/bibliography/bibliography_style.csl");
const REFERENCE_RULES: &str =
    include_str!("../../../tests/fixtures/bibliography/reference_rules.bib");

#[test]
fn renders_each_fixture_entry_with_the_project_csl() {
    let output = render_bibliography(BIBLIOGRAPHY, CSL).expect("fixture should render");

    assert_eq!(output["hayagriva_version"], HAYAGRIVA_VERSION);
    assert_eq!(output["style_title"], "ABNT — Autor-data");

    let items = output["items"]
        .as_array()
        .expect("items should be an array");
    assert_eq!(items.len(), 7);

    let keys: BTreeSet<&str> = items
        .iter()
        .map(|item| item["key"].as_str().expect("each item needs a key"))
        .collect();
    let expected: BTreeSet<&str> = [
        "mapping:book",
        "mapping:article",
        "mapping:chapter",
        "mapping:conference",
        "mapping:online",
        "mapping:thesis",
        "mapping:video",
    ]
    .into_iter()
    .collect();
    assert_eq!(keys, expected);

    for item in items {
        assert!(!item["plain"].as_str().unwrap_or_default().trim().is_empty());
        assert!(!item["html"].as_str().unwrap_or_default().trim().is_empty());
        assert!(item["first_field_plain"].is_null() || item["first_field_plain"].is_string());
    }

    let book = items
        .iter()
        .find(|item| item["key"] == "mapping:book")
        .expect("the book entry should be present");
    assert!(
        book["plain"]
            .as_str()
            .unwrap()
            .contains("Bibliographic Data Models")
    );
    assert!(
        book["html"]
            .as_str()
            .unwrap()
            .contains("Bibliographic Data Models")
    );
    assert!(
        book["html"]
            .as_str()
            .unwrap()
            .contains("font-weight: bold;")
    );

    let layout = &output["bibliography"];
    assert_eq!(layout["hanging_indent"], false);
    assert_eq!(layout["line_spacing"], 1);
    assert_eq!(layout["entry_spacing"], 0);
    assert_eq!(layout["item_count"], 7);
}

#[test]
fn reports_invalid_csl_as_a_recoverable_error() {
    let error = render_bibliography(
        "@book{sample, title={Sample}, date={2025}}",
        "<not-a-csl-style />",
    )
    .expect_err("invalid CSL should fail");

    assert!(error.contains("CSL parsing failed"));
}

#[test]
fn reports_invalid_biblatex_as_a_recoverable_error() {
    let error = render_bibliography("@book{sample, title={unterminated}", CSL)
        .expect_err("unterminated BibLaTeX entry should fail");

    assert!(error.contains("BibLaTeX parsing failed"));
    let (_, details) = error
        .split_once(" error(s)):\n")
        .expect("the parser error count should precede the preserved details");
    assert!(
        !details.trim().is_empty(),
        "parser details should be preserved after the error count"
    );
}

#[test]
fn reports_empty_bibliography_as_a_recoverable_error() {
    let error = render_bibliography("% no entries\n", CSL)
        .expect_err("an empty bibliography should not produce an empty successful report");

    assert!(error.contains("no bibliography entries"));
}

#[test]
fn reports_a_style_without_bibliography_layout() {
    let csl = r#"
        <?xml version="1.0" encoding="utf-8"?>
        <style xmlns="http://purl.org/net/xbiblio/csl" version="1.0.2"
               class="in-text" default-locale="en-US">
          <info>
            <title>Citation-only test</title>
            <id>https://example.invalid/citation-only-test</id>
          </info>
          <citation><layout><text variable="title"/></layout></citation>
        </style>
    "#;
    let biblatex = "@book{sample, title={Sample}, date={2025}}";
    let error = render_bibliography(biblatex, csl)
        .expect_err("a style without bibliography layout should fail clearly");

    assert!(error.contains("no bibliography layout"));
}

#[test]
fn applies_csl_bibliography_sort_order_not_source_order() {
    let biblatex = r#"
        @book{z-last, title = {Zebra}, date = {2025}}
        @book{a-first, title = {Apple}, date = {2025}}
    "#;
    let csl = r#"
        <?xml version="1.0" encoding="utf-8"?>
        <style xmlns="http://purl.org/net/xbiblio/csl" version="1.0.2"
               class="in-text" default-locale="en-US">
          <info>
            <title>Sort order test</title>
            <id>https://example.invalid/csl-sort-test</id>
          </info>
          <citation><layout><text variable="title"/></layout></citation>
          <bibliography>
            <sort><key variable="title"/></sort>
            <layout><text variable="title"/></layout>
          </bibliography>
        </style>
    "#;

    let output = render_bibliography(biblatex, csl).expect("custom sort CSL should render");
    let items = output["items"]
        .as_array()
        .expect("items should be an array");
    let keys: Vec<&str> = items
        .iter()
        .map(|item| item["key"].as_str().expect("item key"))
        .collect();

    assert_eq!(keys, ["a-first", "z-last"]);
}

#[test]
fn renders_the_first_nbr_6023_2025_reference_models() {
    let output = render_bibliography(REFERENCE_RULES, CSL)
        .expect("NBR 6023 first-tranche fixture should render");
    let items = output["items"]
        .as_array()
        .expect("items should be an array");
    assert_eq!(items.len(), 19);

    let find = |key: &str| {
        items
            .iter()
            .find(|item| item["key"] == key)
            .unwrap_or_else(|| panic!("missing fixture entry {key}"))
    };
    let plain = |key: &str| find(key)["plain"].as_str().unwrap_or_default();
    let html = |key: &str| find(key)["html"].as_str().unwrap_or_default();

    let book = plain("book_basic");
    assert!(book.contains("SILVA, Ana Maria"), "{book}");
    assert!(book.contains("Tradução: João Pereira"), "{book}");
    assert!(book.contains("4. ed."), "{book}");
    assert!(book.contains("São Paulo: Editora Exemplo, 2022"), "{book}");
    assert!(book.contains("320 p."), "{book}");
    assert!(book.contains("ISBN 978-65-00000-00-0"), "{book}");
    assert!(book.contains("DOI: 10.5555/quati.book.2022"), "{book}");

    let volume = plain("book_volume");
    assert!(volume.contains("v. 2"), "{volume}");

    let four_authors = plain("book_four_authors");
    assert!(
        four_authors.contains("ALMEIDA, Beatriz; BARROS, Carlos"),
        "{four_authors}"
    );
    assert!(
        four_authors.contains("COSTA, Daniela; DUARTE, Eduardo"),
        "{four_authors}"
    );

    let authorless = plain("book_without_author");
    assert!(
        authorless.starts_with("O GUIA de preservação"),
        "{authorless}"
    );
    assert!(
        !html("book_without_author").contains("font-weight: bold;"),
        "title-led entries should not receive title emphasis"
    );

    let missing_publication = plain("book_missing_publication_data");
    assert!(
        missing_publication.contains("[S. l.: s. n.]"),
        "{missing_publication}"
    );
    let missing_place = plain("book_missing_place");
    assert!(
        missing_place.contains("[S. l.]: Editora Arquivo"),
        "{missing_place}"
    );
    let missing_publisher = plain("book_missing_publisher");
    assert!(
        missing_publisher.contains("Natal: [s. n.]"),
        "{missing_publisher}"
    );
    let no_access_date = plain("book_online_without_access_date");
    assert!(
        no_access_date.contains("Disponível em:"),
        "{no_access_date}"
    );
    assert!(!no_access_date.contains("Acesso em:"), "{no_access_date}");

    for (key, expected_date) in [
        ("academic_thesis", "Acesso em: 23 dez. 2026"),
        ("online_resource", "Acesso em: 24 dez. 2026"),
        ("chapter_online", "Acesso em: 25 dez. 2026"),
        ("book_online", "Acesso em: 20 dez. 2026"),
        ("journal_article_electronic", "Acesso em: 22 dez. 2026"),
    ] {
        let rendered = plain(key);
        assert!(
            rendered.contains(expected_date),
            "access date must separate day, month, and year: {rendered}"
        );
    }
    let electronic_support = plain("book_electronic_support");
    assert!(
        electronic_support.contains("E-book"),
        "{electronic_support}"
    );
    assert!(
        html("book_electronic_support").contains("font-style: italic;"),
        "the electronic-support description should be italicized"
    );

    let chapter = plain("chapter_in_edited_book");
    assert!(chapter.contains("In:"), "{chapter}");
    assert!(
        chapter.contains("FREITAS, Marcos; GONÇALVES, Laura (ed.)"),
        "{chapter}"
    );
    assert!(
        chapter.contains("Estudos contemporâneos de organização da informação"),
        "{chapter}"
    );
    assert!(
        chapter.contains("p. 41–58") || chapter.contains("p. 41-58"),
        "{chapter}"
    );
    assert!(
        html("chapter_in_edited_book").contains("font-weight: bold;"),
        "the host-work title should receive emphasis"
    );

    let chapter_by_author = plain("chapter_in_book_by_author");
    assert!(
        chapter_by_author.contains("In: PEREIRA, Cláudia; COSTA, Beatriz (ed.)"),
        "{chapter_by_author}"
    );
    assert!(
        chapter_by_author.contains("Introdução aos estudos de memória"),
        "{chapter_by_author}"
    );

    let organized_chapter = plain("chapter_in_organized_book");
    assert!(
        organized_chapter.contains("PINTO, Beatriz; ROCHA, Daniel (org.)"),
        "{organized_chapter}"
    );

    let chapter_online = plain("chapter_online");
    assert!(
        chapter_online.contains("Disponível em: https://example.org/chapters/metadados"),
        "{chapter_online}"
    );
    assert!(chapter_online.contains("Acesso em:"), "{chapter_online}");
    assert!(
        chapter_online.contains("DOI: 10.5555/quati.chapter.2024"),
        "{chapter_online}"
    );
    assert!(chapter_online.contains("PDF"), "{chapter_online}");
    assert!(
        chapter_online.contains("Tradução: Maria Lopes"),
        "{chapter_online}"
    );
    assert!(
        html("chapter_online").contains("font-style: italic;"),
        "the electronic-medium description should be italicized"
    );

    let article = plain("journal_article");
    assert!(
        article.contains("Revista Brasileira de Informação"),
        "{article}"
    );
    assert!(
        article.contains("Brasília"),
        "periodical place should render: {article}"
    );
    assert!(article.contains("v. 19"), "{article}");
    assert!(
        article.contains("p. 15–32") || article.contains("p. 15-32"),
        "{article}"
    );
    assert!(article.contains("18 mar."), "{article}");
    assert!(article.contains("2022"), "{article}");
    assert!(
        article.contains("n. 2"),
        "the issue number from the BibLaTeX number field should render: {article}"
    );

    let electronic_article = plain("journal_article_electronic");
    assert!(
        electronic_article.contains("DOI: 10.5555/quati.article.2025"),
        "{electronic_article}"
    );
    assert!(
        electronic_article.contains("Disponível em:"),
        "{electronic_article}"
    );
    assert!(
        electronic_article.contains("n. 1"),
        "the electronic article issue number should render: {electronic_article}"
    );
    assert!(
        electronic_article.contains("Acesso em:"),
        "{electronic_article}"
    );
    assert!(electronic_article.contains("PDF"), "{electronic_article}");
    assert!(
        electronic_article.contains("Tradução: André Mendes"),
        "{electronic_article}"
    );

    let thesis = plain("academic_thesis");
    assert!(
        thesis.contains("Dissertação (Mestrado em Ciência da Informação)"),
        "{thesis}"
    );
    assert!(
        thesis.contains("Universidade Federal de Minas Gerais"),
        "{thesis}"
    );
    let deposit_year_and_extent = "2023. 180 p.";
    assert_eq!(
        thesis.matches(deposit_year_and_extent).count(),
        1,
        "deposit year and extent should appear once: {thesis}"
    );
    assert!(
        thesis.find(deposit_year_and_extent).unwrap()
            < thesis.find("Dissertação (Mestrado").unwrap(),
        "deposit year and extent should precede the work type: {thesis}"
    );

    let thesis_without_place = plain("academic_thesis_missing_place");
    assert!(
        thesis_without_place.contains("[S. l.]"),
        "{thesis_without_place}"
    );

    let online = plain("online_resource");
    assert!(online.contains("INSTITUTO DE MEMÓRIA DIGITAL"), "{online}");
    assert!(online.contains("2. ed."), "{online}");
    assert!(online.contains("Publicação em rede social"), "{online}");
    assert!(online.contains("Disponível em:"), "{online}");
    assert!(online.contains("Acesso em:"), "{online}");
    assert!(online.contains("10 jun. 2026"), "{online}");

    for item in items {
        let rendered = item["plain"].as_str().unwrap_or_default();
        assert!(!rendered.contains(".."), "duplicate period in {rendered}");
        assert!(!rendered.contains(", ."), "orphan comma in {rendered}");
        assert!(!rendered.contains(": ."), "orphan colon in {rendered}");
        assert!(!rendered.contains("  "), "duplicate space in {rendered}");
    }
}
