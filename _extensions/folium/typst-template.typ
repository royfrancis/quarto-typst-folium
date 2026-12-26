// typst-folium
// (fontawesome is imported in typst-show.typ)

#let resource-path(path) = path.replace("\\", "")

// colors
#let color-black-dark = rgb("#262626")
#let color-black-light = rgb("#A1A1A1")
#let color-black-lighter = rgb("#F5F5F5")

#let color-text = rgb("#1C2833")
#let color-code = color-black-lighter
#let color-caption = rgb("#496985")
#let color-callout-border = rgb("#DEE2E6")
#let color-table-line = rgb("#DEDEDE")
#let color-primary = rgb("#95B540") // accent: borders, highlights, decoration
#let color-secondary = rgb("#BDD775")
#let color-tertiary = rgb("#E9F2D1")
#let color-tertiary-light = rgb("#F4F8E8")

// corner radius, used by callouts, code blocks and block quotes
#let corner-radius = 4.5pt

#let default-font-size = 12pt
#let default-font = "Lato"
#set par(leading: 0.7em)

// badge
#let badge-primary(body) = box(
  fill: color-primary,
  inset: (x: 4pt, y: 4pt),
  baseline: 4pt,
  radius: corner-radius,
  stroke: none,
  text(size: 0.8em, weight: 600, fill: color-black-lighter, body),
)

#let badge-secondary(body) = box(
  fill: color-secondary,
  inset: (x: 4pt, y: 4pt),
  baseline: 4pt,
  radius: corner-radius,
  stroke: none,
  text(size: 0.8em, weight: 600, fill: color-text, body),
)

#let badge-tertiary(body) = box(
  fill: color-tertiary,
  inset: (x: 4pt, y: 4pt),
  baseline: 4pt,
  radius: corner-radius,
  stroke: none,
  text(size: 0.8em, weight: 600, fill: color-text, body),
)
#let badge = badge-primary

// table
// The header has a thicker line below it, a light background and bold text. The
// rows are separated by thin light lines, and a darker one closes the table.
// There is no line above the first row. Where two rows meet, Typst draws the top
// line of the lower one, so the bottom line only shows on the last row.
#let table-row-line = 0.5pt + color-table-line
#let table-end-line = 0.5pt + color-black-light
#let table-header-line = 1pt + color-black-light
#let table-gap = 1.5pt + white // white space between the columns
#let table-header-fill(_, y) = if y == 0 { color-black-lighter }
#let table-stroke(header) = (_, y) => (
  left: table-gap,
  right: table-gap,
  top: if header and y == 1 { table-header-line } else if y > 0 { table-row-line },
  bottom: if header and y == 0 { table-header-line } else { table-end-line },
)
#let table-header-stroke = table-stroke(true)
#set table(fill: table-header-fill, stroke: table-header-stroke)

// A table without a header has no header style, its first row is data. The fill
// and stroke functions cannot tell, so such a table is rebuilt without them. A
// fill or stroke that the table sets itself is kept.
#show table: it => {
  if it.children.any(child => child.func() == table.header) {
    show table.cell.where(y: 0): set text(weight: 600)
    it
  } else if it.fill == table-header-fill or it.stroke == table-header-stroke {
    let fields = it.fields()
    let children = fields.remove("children")
    let _ = fields.remove("label", default: none)
    if it.fill == table-header-fill { fields.fill = none }
    if it.stroke == table-header-stroke { fields.stroke = table-stroke(false) }
    table(..fields, ..children)
  } else {
    it
  }
}

#show figure.caption: set text(size: 0.9em, fill: color-caption)

// Pandoc emits block quotes as #quote(block: true)[...]
#show quote.where(block: true): it => block(
  width: 100%,
  inset: (x: 1.25em, y: 0.75em),
  fill: color-tertiary-light,
  radius: (left: 0pt, right: corner-radius),
  stroke: (left: 0.25em + color-primary),
  text(fill: color-caption, it.body),
)

// Code blocks. Quarto's raw block rule sets a 2pt radius, which this overrides.
// Pandoc's highlighting definitions (`Skylighting`) pass the same 2pt radius to
// the block explicitly, and a `set` rule does not override an explicit
// argument, so that block is rebuilt with the corner radius. It is matched by
// the whole of Pandoc's call (radius, inset and width), so that a block of a
// user that merely has a 2pt radius keeps its own fill.
#show raw.where(block: true): set block(fill: color-code, radius: corner-radius)

// A copy of block `it` with some fields changed
#let rebuild-block(it, ..changes) = {
  let fields = it.fields()
  let body = fields.remove("body")
  // `below` is a synthesized field, see `block_with_new_content` in definitions.typ
  let below = fields.at("below", default: auto)
  if below == auto {
    let _ = fields.remove("below", default: none)
  } else {
    fields.below = below.abs
  }
  block.with(..fields, ..changes)(body)
}

#show block.where(radius: 2pt, inset: 8pt, width: 100%): it => rebuild-block(it, fill: color-code, radius: corner-radius)

#let horizontalrule = line(
  length: 100%,
  stroke: 1pt + color-secondary,
)

// Inline code. `highlight` is used rather than `box` because a box cannot
// break across lines: a long span would jump to the next line as a unit and
// leave a gap, and trailing punctuation would land beside its first line.
// `highlight` only paints behind the text and reserves no space, so the
// padding is real horizontal space (`h`) outside plus an equal `extent`.
#let inline-code(body) = {
  h(3pt)
  highlight(fill: color-code, radius: 3pt, extent: 3pt, text(fill: color-caption, body))
  h(3pt)
}

// Callout icons are Font Awesome Free 6.5.1 (CC BY 4.0,
// https://fontawesome.com/license/free), the important icon is custom. Each is
// drawn in the text color.
#let callout-icon-height = 11pt
#let callout-svg(color, view-box, path, fill-rule: "nonzero") = image(
  bytes("<svg xmlns=\"http://www.w3.org/2000/svg\" fill=\"" + color.to-hex() + "\" viewBox=\"" + view-box + "\"><path fill-rule=\"" + fill-rule + "\" d=\"" + path + "\"/></svg>"),
  height: callout-icon-height,
)

#let callout-note-icon(color) = callout-svg(color, "0 0 512 512", "M256 512A256 256 0 1 0 256 0a256 256 0 1 0 0 512zM216 336h24V272H216c-13.3 0-24-10.7-24-24s10.7-24 24-24h48c13.3 0 24 10.7 24 24v88h8c13.3 0 24 10.7 24 24s-10.7 24-24 24H216c-13.3 0-24-10.7-24-24s10.7-24 24-24zm40-208a32 32 0 1 1 0 64 32 32 0 1 1 0-64z")
#let callout-tip-icon(color) = callout-svg(color, "0 0 384 512", "M272 384c9.6-31.9 29.5-59.1 49.2-86.2l0 0c5.2-7.1 10.4-14.2 15.4-21.4c19.8-28.5 31.4-63 31.4-100.3C368 78.8 289.2 0 192 0S16 78.8 16 176c0 37.3 11.6 71.9 31.4 100.3c5 7.2 10.2 14.3 15.4 21.4l0 0c19.8 27.1 39.7 54.4 49.2 86.2H272zM192 512c44.2 0 80-35.8 80-80V416H112v16c0 44.2 35.8 80 80 80zM112 176c0 8.8-7.2 16-16 16s-16-7.2-16-16c0-61.9 50.1-112 112-112c8.8 0 16 7.2 16 16s-7.2 16-16 16c-44.2 0-80 35.8-80 80z")
#let callout-warning-icon(color) = callout-svg(color, "0 0 512 512", "M256 512A256 256 0 1 0 256 0a256 256 0 1 0 0 512zm0-384c13.3 0 24 10.7 24 24V264c0 13.3-10.7 24-24 24s-24-10.7-24-24V152c0-13.3 10.7-24 24-24zM224 352a32 32 0 1 1 64 0 32 32 0 1 1 -64 0z")
#let callout-caution-icon(color) = callout-svg(color, "0 0 512 512", "M256 32c14.2 0 27.3 7.5 34.5 19.8l216 368c7.3 12.4 7.3 27.7.2 40.1S486.3 480 472 480H40c-14.3 0-27.6-7.7-34.7-20.1s-7-27.8 .2-40.1l216-368C228.7 39.5 241.8 32 256 32zm0 128c-13.3 0-24 10.7-24 24V296c0 13.3 10.7 24 24 24s24-10.7 24-24V184c0-13.3-10.7-24-24-24zm32 224a32 32 0 1 0 -64 0 32 32 0 1 0 64 0z")
// the exclamation mark is a hole in the square, which needs the even-odd rule
#let callout-important-icon(color) = callout-svg(color, "0 0 512 512", "M64 0h384a64 64 0 0 1 64 64v384a64 64 0 0 1-64 64H64a64 64 0 0 1-64-64V64A64 64 0 0 1 64 0zM256 112a32 32 0 0 1 32 32v128a32 32 0 0 1-64 0V144a32 32 0 0 1 32-32zM256 336a40 40 0 1 1 0 80a40 40 0 1 1 0-80z", fill-rule: "evenodd")

// As in styles.scss, each header uses its theme color tinted 90% toward white;
// the icon and the title are in the text color for every type.
#let callout-types = (
  note: (color: color-primary, icon: callout-note-icon),
  tip: (color: rgb("#6B9F7F"), icon: callout-tip-icon),
  caution: (color: rgb("#CF6A45"), icon: callout-caution-icon),
  warning: (color: rgb("#D4A02F"), icon: callout-warning-icon),
  important: (color: rgb("#B5495B"), icon: callout-important-icon),
)

#let callout-header-scale = 90%
#let tint-color(c, amount) = color.mix((white, amount), (c, 100% - amount), space: rgb)

// Gap between a callout icon and its title or body.
#let callout-icon-gap = 0.35em

// The icon sits in a slot as wide as it is tall, so a title starts at the same
// place whatever the proportions of the icon, and is centered on the cap
// height of the text beside it. Text lines are only as tall as the cap height
// (8.6pt for Lato at 12pt), so an icon aligned to the baseline would stand
// above the text's center.
#let callout-icon-box(icon) = context {
  let cap = measure([H]).height
  box(
    width: callout-icon-height + callout-icon-gap,
    baseline: (callout-icon-height - cap) / 2,
    box(width: callout-icon-height, align(center, icon)),
  )
}

// Quarto passes a default title as `[\nNote\n]`; the leading space would widen
// the gap after the icon, so spaces at either end are dropped. The result is
// still plain content, and an empty title is left as it is.
#let trim-title(title) = {
  if type(title) != content or not title.has("children") { return title }
  let parts = title.children
  while parts.len() > 0 and parts.first().func() == [ ].func() { parts = parts.slice(1) }
  while parts.len() > 0 and parts.last().func() == [ ].func() { parts = parts.slice(0, -1) }
  if parts.len() == 0 { title } else { parts.join() }
}

// callout
//
// Quarto's cross-reference show rule (definitions.typ) rebuilds callouts that
// have an id by position: the title block must hold the icon (optional) and
// the title as its only children, and the title must be plain content, because
// Quarto's `empty()` helper reads a styled element as an empty title. The bold
// title style is therefore applied by a show rule on the title block, marked
// with an imperceptible corner radius that nothing else uses, instead of
// wrapping the title in `text()`. Quarto copies the block's fields when it
// rebuilds it, so the marker survives.
#let callout-title-marker = 0.01pt
#show block.where(radius: callout-title-marker): it => {
  set text(weight: 600)
  it
}

// A callout stays in one piece on a page, but one that is taller than a page
// cannot, and would lose what does not fit. The outer block of a callout is
// marked with a corner radius that nothing else uses, and this rule makes it
// breakable when it is taller than the page text. The block is rebuilt with the
// real radius, so that the rule does not apply to it again.
#let callout-block-marker = corner-radius + 0.01pt
#show block.where(radius: callout-block-marker): it => context layout(size => {
  let whole = rebuild-block(it, radius: corner-radius, breakable: false)
  let tall = measure(whole, width: size.width).height > size.height
  rebuild-block(it, radius: corner-radius, breakable: tall)
})

// Blocks inside the figure that Quarto makes of a callout with an id are
// unbreakable by default, which would keep the body of a tall one in one piece.
#show figure: it => {
  if type(it.kind) == str and it.kind.starts-with("quarto-callout-") {
    set block(breakable: true)
    it
  } else {
    it
  }
}

// The callout type ("note", "tip", ...) is not in Quarto's call of `callout`,
// which passes only the colors of the type. folium-callout.lua therefore puts
// `callout-kind("<type>")` first in the body of each callout that Quarto
// writes, and `callout` reads it and takes it out. A callout without one, or
// of a type that is not listed, such as the generic callout, keeps the colors
// and the icon that Quarto passes.
#let callout-kind(kind) = metadata((folium-callout-kind: kind))
#let is-callout-kind(item) = item.func() == metadata and type(item.value) == dictionary and "folium-callout-kind" in item.value

#let callout(
  body: [],
  title: "Callout",
  background_color: color-tertiary,
  icon: none,
  icon_color: color-black-dark,
  body_background_color: white,
) = {
  let items = body.fields().at("children", default: (body,))
  let marker = items.find(is-callout-kind)
  let kind = if marker == none { none } else { marker.value.at("folium-callout-kind") }
  if type(kind) != str or kind not in callout-types { kind = none }
  if marker != none { body = items.filter(item => not is-callout-kind(item)).join(default: []) }
  let header-color = if kind == none { background_color } else { tint-color(callout-types.at(kind).color, callout-header-scale) }
  // a callout of an unknown type, such as the generic one, keeps Quarto's icon
  let rendered-icon = if icon == none {
    none
  } else if kind == none {
    icon
  } else {
    (callout-types.at(kind).icon)(color-text)
  }
  block(
    breakable: false,
    fill: header-color,
    stroke: 0.75pt + color-callout-border,
    radius: callout-block-marker,
    clip: true,
    width: 100%,
    block(
      inset: 1pt,
      width: 100%,
      below: 0pt,
      // Icon and title are adjacent, with no whitespace between them.
      block(
        fill: header-color,
        width: 100%,
        inset: 5pt,
        radius: callout-title-marker,
      )[#if rendered-icon != none {
          callout-icon-box(text(fill: color-text, rendered-icon))
        }#trim-title(title)],
    )
      + if (body != []) {
        block(
          inset: 1pt,
          width: 100%,
          block(
            fill: body_background_color,
            width: 100%,
            inset: 8pt,
            body,
          ),
        )
      },
  )
}

// A simple callout has no header: the icon and the body text sit side by side,
// all in the text color, inside the same border as the other callouts. A title,
// when there is one, takes a bold line with the icon above the body. Quarto's
// Typst writer does not pass the appearance on, so folium-callout.lua calls
// this for simple and minimal callouts (no icon: only the body).
#let callout-simple(kind: none, icon: true, title: none, body: []) = {
  let drawn = if icon and kind != none and kind in callout-types {
    (callout-types.at(kind).icon)(color-text)
  }
  block(
    breakable: false,
    stroke: 0.75pt + color-callout-border,
    radius: callout-block-marker,
    // the site pads 0.4em and adds 0.25rem above the first line and 0.5em below the last
    inset: (x: 0.7em, y: 0.65em),
    width: 100%,
    if title != none {
      // the body is indented to start under the title text, past the icon
      block(
        below: 0.5em,
        text(weight: 600)[#if drawn != none { callout-icon-box(drawn) }#trim-title(title)],
      ) + pad(left: if drawn != none { callout-icon-height + callout-icon-gap } else { 0pt }, body)
    } else if drawn != none {
      context {
        let cap = measure([H]).height
        grid(
          columns: (callout-icon-height + callout-icon-gap, 1fr),
          // raised so its center is the center of the first line, which is only as tall as the cap height
          move(dy: (cap - callout-icon-height) / 2, box(width: callout-icon-height, align(center, drawn))),
          body,
        )
      }
    } else {
      body
    },
  )
}

// header/footer text style
#let hf = body => text(size: 0.8em, fill: color-black-light, tracking: 0.08em, body)

// Labels the template writes itself, chosen by `lang`. A language without an
// entry falls back to English; add a line here to translate one.
#let labels = (
  en: (page: "PAGE", contributor: "Contributor"),
  sv: (page: "SIDA", contributor: "Medverkande"),
)

// outline: the title is Typst's own, which follows `lang`. The extra room
// below it is given in the heading rule in `folium`.
#set outline(title: auto)

#let single-column(body) = {
  set page(columns: 1)
  body
}

// A page margin is a single length, auto, or a dictionary that may use any of
// left/right/top/bottom, x/y, inside/outside or rest. This takes the first key
// present, in order of precedence. 2.5cm is the margin Typst uses for `auto` on
// A4, the only paper size that this template supports.
#let margin-side(margin, keys) = {
  if type(margin) != dictionary { return if margin == auto { 2.5cm } else { margin } }
  let key = keys.find(k => k in margin)
  if key == none or margin.at(key) == auto { 2.5cm } else { margin.at(key) }
}

// cover page setup
#let setup-cover-page(
  background,
  logo,
  logo-height,
  body,
) = {
  let logo-block = if logo == none { none } else {
    context {
      let margin-left = margin-side(page.margin, ("left", "inside", "x", "rest"))
      let margin-top = margin-side(page.margin, ("top", "y", "rest"))
      place(
        dx: margin-left,
        dy: margin-top,
        image(resource-path(logo.path), height: logo-height),
      )
    }
  }

  set page(
    columns: 1,
    background: if background != none {
      place(center + top, image(resource-path(background.path), height: 100%, width: 100%, fit: "cover"))
    },
    foreground: logo-block,
    footer: none,
  )

  body
}

// body page setup
#let setup-body-page(
  id,
  page-label,
  body,
) = {
  set page(
    foreground: none,
    header: if id != none {
      context {
        let idbox = box(hf(id))
        stack(
          dir: ttb,
          spacing: 1fr,
          align(right, rect(width: measure(idbox).width, height: 4pt, fill: color-secondary)),
          align(right, idbox),
        )
      }
    },
    footer: context align(right, hf([
      #page-label #counter(page).display("1/1", both: true)
    ])),
  )
  body
}

// folium definition
#let folium(
  class: none,
  title: none,
  subtitle: none,
  description: none,
  id: none,
  date: none,
  contributors: none,
  background: none,
  logo: none,
  logo-height: 0.8cm,
  font-size: default-font-size,
  mainfont: default-font,
  codefont: none,
  mathfont: none,
  linestretch: none,
  keywords: (),
  toc: false,
  toc-depth: none,
  toc-title: none,
  lang: "en",
  region: none,
  sectionnumbering: none,
  body,
) = {
  // `content-to-string` is defined by Quarto (definitions.typ)
  set document(title: title, keywords: keywords.map(content-to-string).filter(it => it != none))
  set text(font: mainfont, fill: color-text, size: font-size, lang: lang, region: region)
  set par(leading: linestretch * 0.7em) if linestretch != none
  show raw: set text(font: codefont) if codefont != none
  show math.equation: set text(font: mathfont) if mathfont != none
  set heading(numbering: sectionnumbering)
  let label = labels.at(lang.split("-").first(), default: labels.en)

  let font-size-base = font-size
  let font-size-h1 = font-size-base * 1.802
  let font-size-h2 = font-size-base * 1.602
  let font-size-h3 = font-size-base * 1.424
  let font-size-h4 = font-size-base * 1.266
  let font-size-h5 = font-size-base * 1.125
  let font-size-h6 = font-size-base
  let font-size-headings = (font-size-h1, font-size-h2, font-size-h3, font-size-h4, font-size-h5, font-size-h6)

  let font-size-class = font-size-base * 1.1
  let font-size-title = font-size-h1 * 1.2
  let font-size-subtitle = font-size-h3
  let font-size-description = font-size-h5
  let font-size-author-label = font-size-base * 0.8
  let font-size-author-value = font-size-base * 0.9

  // a link that carries the label `<folium-plain-link>` keeps the look of the
  // text around it (the emails on the cover)
  show link: it => if it.at("label", default: none) == <folium-plain-link> { it } else {
    underline(text(fill: color-primary, it))
  }
  // The title of the contents page is a level 1 heading that is neither outlined
  // nor numbered (only a heading that is both unnumbered and unlisted looks the
  // same); it keeps more room below it than the other headings.
  show heading: it => {
    set text(size: font-size-headings.at(calc.min(it.level, 6) - 1), weight: 600, fill: color-text)
    set block(below: if not it.outlined and it.numbering == none and it.level == 1 { 1.5em } else { 0.5em })
    it
  }

  // top-block
  let top-items = (
    if class == none { none } else {
      text(size: font-size-class, weight: 600, tracking: 0.12em, fill: color-text, class)
    },
    if title == none { none } else {
      pad(
        bottom: 5pt,
        text(size: font-size-title, weight: 600, fill: color-text, par(
          leading: font-size-title * 0.6,
          title,
        )),
      )
    },
    if description == none { none } else {
      pad(
        bottom: 5pt,
        text(size: font-size-description, fill: color-text, description),
      )
    },
  ).filter(it => it != none)

  let top-block = grid(
    columns: 1fr,
    row-gutter: 18pt,
    ..top-items
  )

  // middle block
  let middle-block = grid(
    columns: 1fr,
    row-gutter: if (subtitle != none) and (date != none) { 10pt } else { 0pt },
    if subtitle == none { [] } else { text(size: font-size-subtitle, weight: 600, fill: color-text, subtitle) },
    if date == none { [] } else { text(size: font-size-h5, weight: 500, fill: color-text, date) }
  )

  let to-array(v) = if v == none { () } else if type(v) == array { v } else { (v,) }

  let contributor = person => {
    let name = person.at("name", default: none)
    let email = person.at("email", default: none)
    let affiliations = to-array(person.at("affiliation", default: none))
    // `content-to-string` is defined by Quarto (definitions.typ)
    let address = if email == none { none } else { content-to-string(email) }
    let details = (
      if name == none { none } else { text(weight: 600, name) },
      if address != none and address.contains("@") {
        [#link("mailto:" + address, email)<folium-plain-link>]
      } else {
        email
      },
      ..affiliations,
    ).filter(it => it != none)

    block(
      par(
        leading: font-size-base * 0.5,
        text(
          size: font-size-author-value,
          fill: color-text,
          details.join(linebreak()),
        ),
      ),
    )
  }

  let people = to-array(contributors).filter(person => person.at("name", default: none) != none)
  let contributor-roles(person) = {
    let roles = to-array(person.at("roles", default: none))
    if roles.len() == 0 { ([#label.contributor],) } else { roles }
  }
  let role-order = people.fold((), (roles, person) => {
    contributor-roles(person).fold(roles, (roles, role) => {
      if roles.contains(role) { roles } else { roles + (role,) }
    })
  })
  let role-people(role) = people.filter(person => contributor-roles(person).contains(role))
  let largest-role = calc.max(1, ..role-order.map(role => role-people(role).len()))

  // `cols` is the same for every role, so that the people of different roles line up
  let role-block(role, cols) = {
    let person-blocks = role-people(role).map(contributor)
    grid(
      columns: 1fr,
      row-gutter: 10pt,
      text(
        size: font-size-author-label,
        weight: 800,
        tracking: 0.08em,
        fill: color-black-light,
        upper(role),
      ),
      grid(
        columns: (1fr,) * cols,
        column-gutter: 8pt,
        row-gutter: 16pt,
        ..person-blocks,
      ),
    )
  }

  // cover page
  //
  // The three blocks are placed, not laid out in the flow, so they are measured
  // here and kept between the logo and the bottom of the page. Where they fit they
  // sit as they always did: the title block ends, and the contributors block
  // starts, 50pt from the vertical center of the page, and the subtitle and date
  // are centered between them. Otherwise the blocks move apart as far as they
  // need to, and a cover that is still too tall stops the render with an error
  // instead of losing text off the page.
  let cover-block-offset = 50pt
  let cover-block-gap = 24pt
  let cover-logo-gap = 18pt
  let cover-page-edge = 1cm
  let cover-max-cols = 4
  let cover-column-gutter = 8pt

  setup-cover-page(
    background,
    logo,
    logo-height,
    context layout(size => {
      let w = size.width
      let h = size.height
      // The cover has no footer, so the contributors may run into the bottom
      // margin, down to a small distance from the edge of the page.
      let margin-bottom = if type(page.height) != length { 0pt } else {
        let side = margin-side(page.margin, ("bottom", "y", "rest"))
        if type(side) == relative { side.length + side.ratio * page.height } else if type(side) == ratio { side * page.height } else { side }
      }
      let limit = h + calc.max(0pt, margin-bottom - cover-page-edge)
      let framed(item) = block(width: w, item)
      let height-of(item) = measure(framed(item)).height

      // An email cannot break across lines, so the columns are limited to a
      // width the widest one fits in; the people of a role wrap onto new rows.
      let widest-email = calc.max(
        0pt,
        ..people.map(person => {
          let email = person.at("email", default: none)
          if email == none { 0pt } else { measure(text(size: font-size-author-value, email)).width }
        }),
      )
      let fitting-cols = calc.floor((w + cover-column-gutter) / (widest-email + cover-column-gutter))
      let cols = calc.max(1, calc.min(cover-max-cols, largest-role, fitting-cols))
      let bottom-block = block(grid(
        columns: 1fr,
        row-gutter: 25pt,
        ..role-order.map(role => role-block(role, cols)),
      ))

      let top-h = height-of(top-block)
      let middle-h = height-of(middle-block)
      let bottom-h = height-of(bottom-block)
      let logo-end = if logo == none { 0pt } else { logo-height + cover-logo-gap }

      let top-end-min = logo-end + top-h
      let bottom-start-max = limit - bottom-h
      let required = middle-h + 2 * cover-block-gap
      if bottom-start-max - top-end-min < required {
        let overflow = top-end-min + required - bottom-start-max
        panic(
          "The cover does not fit on the page: it is " + str(calc.ceil(overflow.pt())) + "pt too tall. "
            + "Shorten the title or description, use fewer roles or shorter affiliations, "
            + "or reduce folium.font-size."
        )
      }
      // clamp the preferred positions to what is free
      let top-end = calc.min(calc.max(h / 2 - cover-block-offset, top-end-min), bottom-start-max - required)
      let bottom-start = calc.min(calc.max(h / 2 + cover-block-offset, top-end + required), bottom-start-max)
      let middle-start = (top-end + bottom-start - middle-h) / 2

      place(top + left, dy: top-end - top-h, framed(top-block))
      place(top + left, dy: middle-start, framed(middle-block))
      place(top + left, dy: bottom-start, framed(bottom-block))
    }),
  )

  // body content on new pages without background
  pagebreak()

  setup-body-page(
    id,
    label.page,
    {
      // the contents page is one column, like the cover, even in a report of two
      if toc {
        single-column({
          outline(title: if toc-title == none { auto } else { toc-title }, depth: toc-depth)
          pagebreak()
        })
      }
      body
    },
  )
}
