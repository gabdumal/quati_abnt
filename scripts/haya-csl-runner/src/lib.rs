//! Direct BibLaTeX-to-CSL rendering for Quati's bibliography diagnostics.

use hayagriva::citationberg::IndependentStyle;
use hayagriva::{
    BibliographyDriver, BibliographyRequest, BufWriteFormat, CitationItem, CitationRequest,
};
use serde_json::{Value, json};

/// Hayagriva version pinned by this runner's Cargo manifest.
pub const HAYAGRIVA_VERSION: &str = "0.10.1";

/// Parse BibLaTeX and render every entry with the supplied independent CSL style.
///
/// Each entry is registered as a visible citation, matching the generated Typst
/// probe in `scripts/haya.py`. The style's default locale is used, and the same
/// embedded locale archive used by Typst is made available to citeproc.
pub fn render_bibliography(biblatex: &str, csl_xml: &str) -> Result<Value, String> {
    let library = hayagriva::io::from_biblatex_str(biblatex).map_err(|errors| {
        let details = errors
            .iter()
            .enumerate()
            .map(|(index, error)| format!("  {}. {error:?}", index + 1))
            .collect::<Vec<_>>()
            .join("\n");
        format!(
            "BibLaTeX parsing failed ({} error(s)):\n{}",
            errors.len(),
            details
        )
    })?;
    if library.iter().next().is_none() {
        return Err("BibLaTeX parsing produced no bibliography entries".to_owned());
    }

    let style = IndependentStyle::from_xml(csl_xml)
        .map_err(|error| format!("CSL parsing failed: {error}"))?;
    let locales = hayagriva::archive::locales();
    let mut driver = BibliographyDriver::new();

    for entry in library.iter() {
        let items = vec![CitationItem::with_entry(entry)];
        driver.citation(CitationRequest::from_items(items, &style, &locales));
    }

    let rendered = driver.finish(BibliographyRequest {
        style: &style,
        locale: None,
        locale_files: &locales,
    });
    let bibliography = rendered
        .bibliography
        .ok_or_else(|| "CSL style has no bibliography layout".to_owned())?;

    let mut items = Vec::with_capacity(bibliography.items.len());
    for item in bibliography.items {
        let mut plain = String::new();
        item.content
            .write_buf(&mut plain, BufWriteFormat::Plain)
            .map_err(|error| {
                format!("could not serialize plain text for {:?}: {error}", item.key)
            })?;

        let mut html = String::new();
        item.content
            .write_buf(&mut html, BufWriteFormat::Html)
            .map_err(|error| format!("could not serialize HTML for {:?}: {error}", item.key))?;

        let first_field = if let Some(field) = item.first_field {
            let mut first_field_plain = String::new();
            field
                .write_buf(&mut first_field_plain, BufWriteFormat::Plain)
                .map_err(|error| {
                    format!(
                        "could not serialize first field for {:?}: {error}",
                        item.key
                    )
                })?;
            Some(first_field_plain)
        } else {
            None
        };

        items.push(json!({
            "key": item.key,
            "plain": plain,
            "html": html,
            "first_field_plain": first_field,
        }));
    }

    Ok(json!({
        "hayagriva_version": HAYAGRIVA_VERSION,
        "style_title": style.info.title.value,
        "bibliography": {
            "hanging_indent": bibliography.hanging_indent,
            "line_spacing": bibliography.line_spacing.get(),
            "entry_spacing": bibliography.entry_spacing,
            "second_field_align": bibliography.second_field_align.map(|value| format!("{value:?}")),
            "item_count": items.len(),
        },
        "items": items,
    }))
}
