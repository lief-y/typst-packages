// moderncv 0.2.0
//
// The public API is `resume`, `resume_entry`, `resume_list`, and `reverse`.
// Everything prefixed with an underscore is an implementation detail.

#let _adaptive_layout = layout

#let _default_font = "Libertinus Serif"

#let _icon_size = 1em
#let _left_column_width = 18%
#let _column_gutter = 1em
#let _parindent = 1.5em

#let _orcid_icon_path = "icons/orcid.svg"
#let _phone_icon_path = "icons/phone-solid.svg"
#let _email_icon_path = "icons/envelope-solid.svg"
#let _web_icon_path = "icons/globe-solid.svg"
#let _github_icon_path = "icons/github-mark.svg"
#let _bookmark_icon_path = "icons/bookmark-solid.svg"

#let _github_link = "https://github.com/"
#let _orcid_link = "https://orcid.org/"

#let _default_author = (
  firstname: "",
  lastname: "",
  email: "",
  address: none,
  positions: (),
  phone: "",
  github: "",
  orcid: "",
  web: "",
)

#let _default_theme = (
  headinglayout: "line",
  primarycolor: rgb("#2e59a7"),
  accentcolor: rgb("#2e59a7"),
  fonts: (
    heading: _default_font,
    body: _default_font,
    // A missing name font falls back to the heading font.
    name: none,
  ),
  liststyle: "fancy",
)

#let _default_layout = (
  paper: "us-letter",
  margin: 1in,
  justify: false,
  leading: 0.78em,
  paragraph_spacing: 1.45em,
  list_spacing: 0.65em,
  footer: "auto",
)

// Values shared with helpers such as `resume_list` and `resume_entry`, which
// are called after `resume` has emitted the body.
#let _style_state = state("moderncv-0.2-style", (
  headinglayout: "line",
  liststyle: "fancy",
  primarycolor: rgb("#2e59a7"),
  leading: 0.78em,
  list_spacing: 0.65em,
))

// Internal helpers ----------------------------------------------------------

#let _filled(value) = {
  value != none and value != "" and repr(value) != "[]"
}

#let _has_scheme(value) = {
  value.starts-with("https://") or value.starts-with("http://")
}

#let _normalize_author(author) = {
  let supplied = if author == none { (:) } else { author }
  assert(type(supplied) == dictionary, message: "author must be a dictionary")

  let normalized = _default_author + supplied
  let positions = normalized.positions
  if positions == none {
    positions = ()
  } else if type(positions) == str {
    positions = (positions,)
  }
  assert(type(positions) == array, message: "author.positions must be a string or an array")
  positions = positions.filter(position => position != none and position != "")

  normalized + (positions: positions)
}

#let _normalize_theme(theme) = {
  let supplied = if theme == none { (:) } else { theme }
  assert(type(supplied) == dictionary, message: "theme must be a dictionary")

  let normalized = _default_theme + supplied

  // An empty headinglayout was the line-style default in 0.1.0. Accept it
  // as an alias while requiring all other values to be valid.
  let headinglayout = if normalized.headinglayout == "" {
    "line"
  } else {
    normalized.headinglayout
  }
  assert(
    headinglayout in ("line", "grid"),
    message: "theme.headinglayout must be \"line\" or \"grid\"",
  )

  let liststyle = if normalized.liststyle == "" { "plain" } else { normalized.liststyle }
  assert(
    liststyle in ("plain", "fancy"),
    message: "theme.liststyle must be \"plain\" or \"fancy\"",
  )

  let fonts = if type(normalized.fonts) == dictionary {
    let merged = _default_theme.fonts + normalized.fonts
    if merged.name == none {
      merged = merged + (name: merged.heading)
    }
    merged
  } else if type(normalized.fonts) == str or type(normalized.fonts) == array {
    (
      heading: normalized.fonts,
      body: normalized.fonts,
      name: normalized.fonts,
    )
  } else {
    assert(false, message: "theme.fonts must be a font family, a font stack, or a dictionary")
  }

  assert(
    fonts.heading != none and fonts.body != none and fonts.name != none,
    message: "theme.fonts must define heading, body, and name fonts",
  )
  assert(type(normalized.primarycolor) == color, message: "theme.primarycolor must be a color")
  // When only primarycolor is overridden, keep the palette coherent. An
  // explicit accentcolor can still be chosen independently.
  let accentcolor = if supplied.at("accentcolor", default: none) == none {
    normalized.primarycolor
  } else {
    normalized.accentcolor
  }
  assert(type(normalized.accentcolor) == color, message: "theme.accentcolor must be a color")

  normalized + (
    headinglayout: headinglayout,
    liststyle: liststyle,
    fonts: fonts,
    accentcolor: accentcolor,
  )
}

#let _normalize_layout(layout) = {
  let supplied = if layout == none or (type(layout) == str and layout == "") {
    (:)
  } else {
    layout
  }
  assert(type(supplied) == dictionary, message: "layout must be a dictionary")

  let normalized = _default_layout + supplied
  assert(
    normalized.footer == "auto" or type(normalized.footer) == bool,
    message: "layout.footer must be true, false, or \"auto\"",
  )
  assert(type(normalized.justify) == bool, message: "layout.justify must be a boolean")
  normalized
}

// Recolor every six-digit SVG fill. This works for both the Font Awesome icons
// and the GitHub mark, which use different source colors.
#let _icon(path, color: none, size: _icon_size) = {
  let source = if color == none {
    path
  } else {
    bytes(read(path).replace(regex("#[0-9A-Fa-f]{6}"), color.to-hex()))
  }
  box(baseline: 15%, height: size, image(source, height: size))
}

#let _icon_link(icon, url, label) = {
  link(url)[#icon#h(0.35em)#label]
}

#let _website_url(value) = {
  if _has_scheme(value) { value } else { "https://" + value }
}

#let _display_url(value) = {
  value.replace("https://", "").replace("http://", "")
}

#let _datetime_to_text(value) = {
  if type(value) == datetime {
    value.display("[month repr:long] [day], [year]")
  } else {
    value
  }
}

#let _enum_marker(n, liststyle, headinglayout, primarycolor) = {
  let marker_width = if headinglayout == "grid" { _left_column_width } else { _parindent }

  if liststyle == "fancy" {
    // The hidden strut gives the marker the same line box as the first line
    // of the item. Centering the badge in that box keeps it aligned with that
    // line for any font family or size, without a magic baseline offset.
    box(width: marker_width, {
      hide[Ag]
      place(
        horizon + left,
        dx: if headinglayout == "grid" { _column_gutter / 2 } else { 0em },
        rect(
          radius: 0.3em,
          width: 1em,
          height: 1em,
          fill: primarycolor.lighten(30%),
          align(
            center + horizon,
            text(fill: white, weight: "bold", size: 0.8em)[#n],
          ),
        ),
      )
    })
  } else {
    box(
      baseline: 12.5%,
      width: marker_width,
    )[#n.]
  }
}

// Public API ----------------------------------------------------------------

#let resume(
  title: "",
  author: (:),
  date: none,
  theme: (:),
  layout: (:),
  lang: "en",
  body,
) = context {
  let author = _normalize_author(author)
  let theme = _normalize_theme(theme)
  let layout = _normalize_layout(layout)

  let primary_color = theme.primarycolor
  let accent_color = theme.accentcolor
  let headinglayout = theme.headinglayout
  let liststyle = theme.liststyle

  let display_name = (author.firstname, author.lastname)
    .filter(part => part != "")
    .join(" ")

  set text(
    font: theme.fonts.body,
    lang: lang,
    size: 11pt,
    fallback: true,
  )
  set document(
    author: display_name,
    title: title,
  )
  set page(
    paper: layout.paper,
    margin: layout.margin,
  )

  _style_state.update((
    headinglayout: headinglayout,
    liststyle: liststyle,
    primarycolor: primary_color,
    leading: layout.leading,
    list_spacing: layout.list_spacing,
  ))

  set block(spacing: layout.paragraph_spacing)
  set par(
    leading: layout.leading,
    justify: layout.justify,
    justification-limits: (tracking: (min: -0.01em, max: 0.02em)),
  )

  // A footer is shown on every page when enabled, but stays out of the way
  // of a one-page CV with the default "auto" setting.
  let footer_mode = layout.footer
  let footer_date = if date == none { none } else { _datetime_to_text(date) }
  let footer_right = if title != "" {
    smallcaps[#author.firstname #author.lastname #sym.dot.c #title]
  } else {
    smallcaps[#author.firstname #author.lastname]
  }
  set page(footer: context {
    let total = counter(page).final().first()
    if footer_mode == true or (footer_mode == "auto" and total > 1) {
      set text(fill: accent_color, size: 8.5pt)
      set par(justify: false)
      grid(
        columns: (1fr, auto, 1fr),
        column-gutter: 1em,
        align: (left, center, right),
        if footer_date != none { smallcaps[#footer_date] } else { [] },
        counter(page).display("1 / 1", both: true),
        footer_right,
      )
    }
  })

  set heading(numbering: none, outlined: false)
  show heading: set text(font: theme.fonts.heading)

  show heading.where(level: 1): it => block(
    above: 1.25em,
    below: 0.65em,
    breakable: false,
    {
      set text(weight: "bold", fill: primary_color)
      if headinglayout == "grid" {
        grid(
          columns: (_left_column_width, 1fr),
          column-gutter: _column_gutter,
          align(
            horizon,
            line(
              stroke: 5pt + gradient.linear(primary_color, primary_color.lighten(20%), angle: 0deg),
              length: 100%,
            ),
          ),
          pad(left: -0.5em, it.body),
        )
      } else {
        box(
          width: 100%,
          baseline: 40%,
          stroke: (bottom: 3pt + gradient.linear(primary_color, white, angle: 0deg)),
          inset: (bottom: 0.5em),
          it.body,
        )
      }
    },
  )

  show heading.where(level: 2): it => block(
    above: 0.95em,
    below: 0.35em,
    breakable: false,
    {
      set text(
        size: 1.1em,
        style: "normal",
        fill: primary_color,
        weight: "semibold",
      )
      if headinglayout == "grid" {
        grid(
          columns: (_left_column_width, 1fr),
          align: (right, left),
          column-gutter: _column_gutter,
          [],
          pad(left: -0.25em, it.body),
        )
      } else {
        it.body
      }
    },
  )

  set enum(
    numbering: n => _enum_marker(n, liststyle, headinglayout, primary_color),
    indent: if headinglayout == "grid" { 0em } else { _parindent },
    body-indent: if headinglayout == "grid" {
      _column_gutter + 0.25em
    } else {
      _column_gutter / 2
    },
    spacing: layout.list_spacing,
    tight: false,
  )

  // Header ----------------------------------------------------------------

  let name = block(breakable: false, {
    set par(justify: false)
    set text(
      font: theme.fonts.name,
      size: 2.5em,
      weight: "bold",
      fill: primary_color,
      hyphenate: false,
    )
    display_name
  })

  let positions = if author.positions.len() > 0 {
    {
      set par(justify: false)
      set text(
        fill: accent_color,
        size: 0.8em,
        weight: "regular",
        hyphenate: false,
      )
      smallcaps(author.positions.join([ · ]))
    }
  } else {
    none
  }

  let identity = if positions != none {
    stack(dir: ttb, spacing: 0.55em, name, positions)
  } else {
    name
  }

  let contact_items = ()
  if author.phone != "" {
    let tel_href = "tel:" + author.phone.replace(regex("[^0-9+]"), "")
    contact_items.push(_icon_link(
      _icon(_phone_icon_path, color: accent_color),
      tel_href,
      author.phone,
    ))
  }
  if author.email != "" {
    contact_items.push(_icon_link(
      _icon(_email_icon_path, color: accent_color),
      "mailto:" + author.email,
      author.email,
    ))
  }

  let contactinfo = if contact_items.len() > 0 {
    align(right, {
      set par(justify: false)
      set text(size: 0.9em)
      contact_items.join(linebreak())
    })
  } else {
    none
  }
  let address = if _filled(author.address) {
    align(right, {
      set par(justify: false)
      set text(size: 0.9em)
      author.address
    })
  } else {
    none
  }

  let meta = if address != none and contactinfo != none {
    stack(dir: ttb, spacing: 0.65em, address, contactinfo)
  } else if address != none {
    address
  } else if contactinfo != none {
    contactinfo
  } else {
    none
  }

  // Size the header from its contents. A long name or a multi-line address
  // gets a full-width block instead of a greedy column that squeezes the name
  // into fragments or makes the address overlap its neighbour.
  let header_grid = _adaptive_layout(size => {
    let gap = measure(h(1.5em)).width
    if meta == none {
      identity
    } else if measure(identity).width + gap + measure(meta).width <= size.width {
      grid(
        columns: (1fr, auto),
        column-gutter: 1.5em,
        align: (left + top, right + top),
        identity,
        meta,
      )
    } else {
      stack(dir: ttb, spacing: 0.85em, identity, align(right, meta))
    }
  })

  // Only emit the links that exist. Empty grid tracks used to leave their
  // gutters behind and pull a lone link away from the right margin.
  let social_links = ()
  if author.web != "" {
    social_links.push(_icon_link(
      _icon(_web_icon_path, color: accent_color),
      _website_url(author.web),
      _display_url(author.web),
    ))
  }
  if author.orcid != "" {
    let is_url = _has_scheme(author.orcid)
    social_links.push(_icon_link(
      _icon(_orcid_icon_path),
      if is_url { author.orcid } else { _orcid_link + author.orcid },
      if is_url { "ORCID" } else { author.orcid },
    ))
  }
  if author.github != "" {
    let is_url = _has_scheme(author.github)
    let handle = if is_url {
      author.github
    } else if author.github.starts-with("@") {
      author.github.slice(1)
    } else {
      author.github
    }
    social_links.push(_icon_link(
      _icon(_github_icon_path, color: accent_color),
      if is_url { author.github } else { _github_link + handle },
      if is_url { _display_url(author.github) } else { handle },
    ))
  }

  let socialinfo = if social_links.len() > 0 {
    align(right, {
      set par(justify: false)
      set text(size: 0.9em)
      social_links.join(h(1.25em))
    })
  } else {
    none
  }

  if socialinfo != none {
    stack(dir: ttb, spacing: 0.65em, header_grid, socialinfo)
  } else {
    header_grid
  }

  body
}

// A resume list uses the left column for its marker or term.
#let resume_list(body) = context {
  let style = _style_state.get()
  set text(size: 1em, weight: 400)
  set list(spacing: style.list_spacing, tight: false)

  show terms.item: it => {
    grid(
      columns: (_left_column_width, 1fr),
      align: (right, left),
      column-gutter: _column_gutter,
      it.term,
      it.description,
    )
  }

  show list.item: it => {
    grid(
      columns: (_left_column_width, 1fr),
      align: (right, left),
      column-gutter: _column_gutter,
      if style.liststyle == "fancy" {
        box(
          baseline: -12.5%,
          inset: (right: 0.25em),
          width: _left_column_width,
          _icon(
            _bookmark_icon_path,
            color: style.primarycolor.lighten(30%),
            size: 0.75em,
          ),
        )
      } else {
        [$bullet$]
      },
      it.body,
    )
  }

  body
}

#let resume_entry(
  date: "",
  title: "",
  department: "",
  university: "",
  location: "",
  description: "",
) = context {
  let style = _style_state.get()
  let has_description = _filled(description)

  // The middle column is flexible. The right column follows the width of the
  // department/location text, up to 30% of the page, and the description spans
  // both content columns. A long department cannot squeeze the title column.
  block(breakable: false, _adaptive_layout(size => {
    let natural_meta = calc.max(measure(department).width, measure(location).width)
    let meta_width = calc.min(natural_meta, size.width * 0.30)

    grid(
      columns: (size.width * 0.18, 1fr, meta_width),
      align: (right + top, left + top, right + top),
      column-gutter: _column_gutter,
      row-gutter: 0.65 * style.leading,
      grid.cell(rowspan: if has_description { 2 } else { 1 }, {
        set par(justify: false)
        date
      }),
      {
        set par(justify: false)
        grid(
          columns: 1fr,
          row-gutter: 0.55 * style.leading,
          strong(title),
          emph(university),
        )
      },
      {
        set par(justify: false)
        set text(size: 0.9em)
        stack(
          dir: ttb,
          spacing: 0.55 * style.leading,
          department,
          location,
        )
      },
      if has_description {
        grid.cell(colspan: 2, description)
      },
    )
  }))
}

// Reverse the numbering of enum items. The visual numbering is reversed while
// the document order remains unchanged.
#let reverse(enumlist) = context {
  let style = _style_state.get()
  let len = enumlist.children.filter(child => child.func() == enum.item).len()

  set enum(
    indent: if style.headinglayout == "grid" { 0em } else { _parindent },
    body-indent: if style.headinglayout == "grid" {
      _column_gutter + 0.25em
    } else {
      _column_gutter / 2
    },
    numbering: n => _enum_marker(
      1 + len - n,
      style.liststyle,
      style.headinglayout,
      style.primarycolor,
    ),
    spacing: style.list_spacing,
    tight: false,
  )

  enumlist
}
