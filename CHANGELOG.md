## Versions

### v0.3.0

- 26-Dec-2026
- Minimum Quarto version is 1.9.36, the first stable 1.9 release. Quarto 1.8 lacks a function that the template needs
- The documentation states that the template is for A4 paper only
- A `folium` key, or a value under it, that is left blank uses the extension default. A blank `folium` dropped the class, logo and background before, and a blank `logo` or `background` stopped the render
- Apostrophes and quotation marks are kept in the PDF keywords and in the `mailto:` links of contributor emails, and an email is shown as typed
- Tables have thin light lines between the rows, a darker line at the bottom, a slightly thicker one below the header and none above it. The header has a very light grey background, and the alternating row shading is gone
- A table without a header has no header style; its first row was bold before
- Documentation: `inside` and `outside` are no longer listed as margin keys, because Quarto rejects them, and a document with a margin column takes `top` and `bottom` instead of `y`
- The Typst figure in the demos continues the numbering of the other figures
- The Versions link in the navigation bar works in a project created with `quarto use template`

### v0.2.0

- Styling follows the folium website: semibold (weight 600) headings, and rounded corners on callouts, code blocks and block quotes
- Block quotes have a light green background and a green left border, with square left corners and rounded right corners
- Code blocks have rounded corners, including syntax-highlighted ones
- Callout headers keep the color of the callout type, and notes use the brand green; icons and titles are in the text color; the border is thinner and lighter
- New icon for important callouts, replacing the skull
- Callout icons are vertically centered on the title text; they sat above its center before
- The gap between a callout icon and its title is smaller and the same in every callout; default titles had an extra space before
- `appearance="simple"` callouts show the icon beside the text with no header or default title, and `appearance="minimal"` callouts show only the text; a title is shown only when one is given
- The `callout-appearance` document option is honored
- Added `folium-callout.lua`, which passes the callout appearance on to Typst
- Cross-referenced callouts and callouts in the margin keep the default layout, whatever their appearance
- A callout without a type (`.callout`) is a simple callout and no longer shows the title "None"
- A callout that is taller than a page now breaks across pages instead of silently losing the content that did not fit; callouts that fit stay in one piece
- The cover is measured to fit the page: a long title or description moves down, below the logo, instead of running over it, and the contributor columns are limited so that long emails do not overlap
- A cover that cannot fit even so stops the render with a message that gives the overflow in points, instead of dropping contributors off the page
- A block of your own with a 2pt corner radius is no longer restyled as a code block
- `logo` and `background` under `folium` also accept a plain path, as a shorthand for `path:`
- The standard options `fontsize` (an alias of `folium.font-size`), `codefont`, `mathfont`, `linestretch` and `keywords` are honoured; the README lists which standard options work
- The footer label `PAGE` and the group `Contributor` follow `lang` (English and Swedish, English for other languages). The title of a contents page follows `lang` too: Quarto supplies it with `toc: true`, and Typst with `#outline()`
- The type of a callout is passed on by `folium-callout.lua` and no longer guessed from the colors Quarto uses for it, so callouts keep their look when those colors change or a `_brand.yml` sets its own
- Contributor emails on the cover are `mailto:` links, and look as they did
- `toc: true` adds a contents page after the cover, on a page of its own and in one column even with `columns: 2`; `toc-depth` and `toc-title` are honoured too. `#outline()` still works for a contents page placed by hand
- The documentation describes the page margins as they are: Quarto's default of 1.25in on every side, changed with a `margin` map such as `margin: {x: 2cm, y: 3cm}` (a side the map does not name gets Typst's own default, so give both `x` and `y`). The flat keys `margin-left`, `margin-right`, `margin-top` and `margin-bottom` are removed from the extension, because Quarto never used them for a PDF
- Smaller extension: the background image is a JPEG, and the Lato weights Hairline, Thin and Light, which the template does not use, are removed
- `quarto use template` no longer copies `.DS_Store`, PDFs, a folder named `test` or the images in `assets/` that nothing uses; the patterns in `.quartoignore` begin with `**/` so that they match in subfolders too
- Documentation: a `folium` or `nbis` key in a report replaces the one in `_quarto.yml` instead of merging with it, `id` should be quoted, and heading levels and the `content-visible` samples are consistent in the demos

### v0.1.0

- Separated presentation settings under `folium` from report data under `nbis`
- Added recursive extension defaults for partial `folium` overrides
- Removed extension defaults from `nbis`; users provide all NBIS report data
- Font Awesome assets defined under `folium-assets` key in extension
- Vendored Font Awesome now takes precedence over the copy Quarto injects for callouts, so the same icon set is used in every document
- `logo: false` and `background: false` under `folium` leave out the logo and background image
- Section numbers are applied with Typst's built-in heading numbering; `number-sections: false` turns them off
- Removed the `toc` and `toc-depth` defaults, which the template never used; add a contents page with `#outline()`
- `lang` and `region` are passed on to Typst, and the PDF title is set from `title`
- Block quotes are styled through Typst's `quote` element
- Cross-referenceable callouts (ids such as `nte-…`) keep their icon and title, which were dropped before
- Inline code breaks across lines like ordinary text; it was drawn in an unbreakable box before, which left gaps and misplaced trailing punctuation
- Text size classes `.largest`, `.larger`, `.large`, `.small`, `.smaller` and `.smallest` work in PDF output
- Removed the unused `.article` div handler
- Logo position follows the page margin when it is set with `x`/`y`, `inside` or `rest`
- Header, footer and badge text scale with `font-size`; the template default font size is 12pt, matching the extension default
- Demo reports are included when the project is installed as a template
- Minimum Quarto version is 1.8.0

### v0.0.2

- Updated configuration files for font paths and installation instructions
- Default format settings are defined in the extension itself
- Background image, logo and related settings are also included in the extension

### v0.0.1

- 28-Sep-2026
- Contributors shortcode added (since replaced by contributors rendered from `nbis.contributors`)
- Fonts Lato and Font Awesome are included
- Added documentation website
