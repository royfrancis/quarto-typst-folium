# quarto-typst-folium <span><a href="https://github.com/royfrancis/quarto-typst-folium"><img src="assets/favicon.png" style="height:30px;vertical-align:middle;"></a></span>

[![ci_badge](https://github.com/royfrancis/quarto-typst-folium/workflows/deploy/badge.svg)](https://github.com/royfrancis/quarto-typst-folium/actions?workflow=deploy)  

This is a Quarto extension that provides a Typst template for NBIS PDF reports. The template is designed for A4 paper only. This is part of the Folium collection. For project website template, see [folium](https://github.com/royfrancis/folium) and for a single-page folium project report, see [folium-webpage](https://github.com/royfrancis/folium-webpage).

## Features

- Cover page with contributors grouped by role
- Customizable logo and background images
- Structured layout for NBIS reports on A4 paper
- Callouts (default, simple and minimal appearance), block quotes and code blocks styled to match the folium website
- Support for Font Awesome icons
  - See Font Awesome icons [here](https://fontawesome.com/search?ip=classic&ic=free-collection)

## Usage

Requires Quarto 1.9 or later (1.9.36, the first stable 1.9 release). Install the extension:

```bash
# install as extension (for an existing folium project)
quarto add royfrancis/quarto-typst-folium
# install as template (for a new project, adds quarto project files)
quarto use template royfrancis/quarto-typst-folium
```

To use this extension, create a `.qmd` file and specify the format:

```yaml
format:
  folium-typst: default
```

## Configuration

The extension supplies the report layout and presentation defaults. Settings under `format.folium-typst` or `folium` override them.

The template supports the standard Quarto `title`, `subtitle`, `description` and `date` fields. Skip the `author` field as persons are specified under `nbis.contributors`.

Supply all NBIS-specific report data under `nbis`. The extension provides no defaults for this key:

```yaml
title: "Title"
subtitle: "Subtitle"
description: "Description"
date: "20 DEC 2025"

nbis:
  id: "5426"                   # Support issue ID
  contributors:
    - name: "Person A"
      email: "name@nbis.se"
      affiliation: "NBIS"
      roles: "NBIS Staff"
    - name: "Person B"
      email: "name@nbis.se"
      affiliation: "NBIS"
      roles: "NBIS Staff"
    - name: "Name"
      email: "name@email.com"
      affiliation: "Some university"
      roles: "User"
    - name: "Name"
      email: "name@email.com"
      affiliation: "Some university"
      roles: "Principal Investigator"
```

`name` is required. `email` is optional and becomes a `mailto:` link on the cover, while `affiliation` and `roles` each accept either a string or a list. Contributors without a role are grouped under `Contributor`. Role groups and people retain their order from the YAML. Quote the `id`: YAML reads an unquoted `0042` as the number 42 and drops the leading zeros.

The cover defaults to class `NBIS REPORT`, the bundled NBIS logo and background, a logo height of `0.8cm`, and a font size of `12pt`. Override only the presentation values you need under `folium`; every value that is omitted or left blank retains its extension default:

```yaml
folium:
  class: "NBIS PROJECT PLAN"
  logo:
    path: "path/to/logo.svg"
  logo-height: 1cm
  font-size: 11pt
  background:
    path: "path/to/bg.jpg"
```

`logo` and `background` also accept a plain path, `logo: path/to/logo.svg`, as a shorthand for `path:`. To leave out the logo or the background image, set it to `false`:

```yaml
folium:
  logo: false
  background: false
```

A `folium` key in a report replaces the whole `folium` key set in `_quarto.yml`, because Quarto does not merge top-level keys. A report that sets only `folium: {class: ...}` therefore does not get a `logo` that `_quarto.yml` sets, and uses the extension default instead; repeat the values the report needs. `nbis` works the same way. Only the extension defaults are filled in for omitted values.

Standard Quarto format options can override the extension defaults under `format.folium-typst`. Only the options you specify are changed. For example:

```yaml
format:
  folium-typst:
    columns: 2
    number-sections: false
    margin:
      x: 2cm
      y: 3cm
```

**A4 only.** A4 is the default paper size and the only one supported: the cover, its background image and the position of the logo are designed for it. Do not change `papersize`.

The page margins are `1.25in` on every side by default. Change them with the `margin` map, which takes any of `x`, `y`, `left`, `right`, `top` and `bottom`; a side that the map does not name gets Typst's own default (2.5 cm) and not `1.25in`, so give both `x` and `y`. The flat keys `margin-left`, `margin-right`, `margin-top` and `margin-bottom` have no effect on a PDF. In a document with a margin column (`.aside`, `.column-margin`), Quarto lays the page out from `margin.left` and `margin.right` (or `x`): the left margin is the space left of the text and the right margin is the distance of the margin column from the page edge. The main column of such a document is therefore narrower than that of a document without one. Set the top and bottom margins of such a document with `top` and `bottom`, because Quarto ignores `y` there.

These standard options are honoured: `margin` (as a map), `columns`, `mainfont`, `font-paths`, `number-sections`, `section-numbering`, `lang`, `region`, `fontsize` (an alias of `folium.font-size`, which wins when both are set), `codefont`, `mathfont`, `linestretch` (a multiplier of the template's line spacing, so `1` is the default), `keywords`, `toc`, `toc-depth` and `toc-title`. Other options that style the document, such as `abstract` or `linkcolor`, have no effect. Options that Quarto handles outside the template, such as `bibliography`, `csl` and `bibliographystyle`, work as usual.

`toc: true` adds a contents page after the cover, on a page of its own and in one column even when `columns: 2`. `toc-depth` limits the levels and `toc-title` sets the title, which Quarto translates for `lang` otherwise. To put the contents elsewhere, leave `toc` off and add `#outline()` as raw Typst (see `reports/usage.qmd`).

To use a custom font:

```yaml
format:
  folium-typst:
    mainfont: "Lato"
    font-paths: assets/fonts  # add your own font directory here; merges with the extension's bundled fonts
```

## Documentation

See project website [here](https://royfrancis.github.io/quarto-typst-folium) for examples and documentation.

---

2026 • Roy Francis
