use std::collections::BTreeSet;

use quati_haya_csl_runner::{HAYAGRIVA_VERSION, render_bibliography};

const BIBLIOGRAPHY: &str =
    include_str!("../../../tests/fixtures/bibliography/hayagriva_mapping.bib");
const CSL: &str = include_str!("../../../src/bibliography/bibliography_style.csl");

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
