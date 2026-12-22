// moderncv 0.3.0
//
// The public API is `resume`, `resume_entry`, `resume_list`, `publications`,
// and `reverse`. Everything prefixed with an underscore is an implementation
// detail.

#let _adaptive_layout = layout

#let _default_font = "Libertinus Serif"

#let _icon_size = 1em
#let _left_column_width = 18%
#let _column_gutter = 1em
#let _parindent = 1.5em

// List markers are laid out in the space left over after the body indent, so a
// relative width comes out slightly short of the grid column used by
// `resume_entry`. This adds the difference back and keeps the columns aligned.
#let _marker_column_width = (
  _left_column_width + _left_column_width / 100% * _column_gutter
)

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
  font_size: 11pt,
  justify: false,
  leading: 0.78em,
  paragraph_spacing: 1.45em,
  // `auto` keeps enums compact and gives `resume_list` items the paragraph
  // spacing. A length applies to every list.
  list_spacing: auto,
  footer: "auto",
  // `auto` follows the document language. A datetime pattern such as
  // "[day].[month].[year]" or a function from datetime to content also works.
  date_format: auto,
)

// Values shared with helpers such as `resume_list` and `resume_entry`, which
// are called after `resume` has emitted the body.
#let _make_style(author, theme, layout) = (
  firstname: author.firstname,
  lastname: author.lastname,
  headinglayout: theme.headinglayout,
  liststyle: theme.liststyle,
  primarycolor: theme.primarycolor,
  leading: layout.leading,
  paragraph_spacing: layout.paragraph_spacing,
  list_spacing: layout.list_spacing,
  date_format: layout.date_format,
)

#let _style_state = state(
  "moderncv-0.3-style",
  _make_style(_default_author, _default_theme, _default_layout),
)

// Publication groups in display order, by BibTeX type. YAML types are mapped to
// these names. Types that are not listed here are collected under "Other".
#let _default_publication_groups = (
  (title: "Journal Articles", types: ("article",)),
  (title: "Conference Papers", types: ("inproceedings", "conference", "proceedings")),
  (title: "Books and Chapters", types: ("book", "inbook", "incollection", "collection")),
  (title: "Preprints", types: ("preprint", "misc", "online", "unpublished")),
  (title: "Theses", types: ("phdthesis", "mastersthesis", "thesis")),
  (title: "Technical Reports", types: ("techreport", "report")),
)

// Typst can only spell out month names in English.
#let _month_names = (
  de: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"),
  es: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"),
  fr: ("janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"),
  it: ("gennaio", "febbraio", "marzo", "aprile", "maggio", "giugno", "luglio", "agosto", "settembre", "ottobre", "novembre", "dicembre"),
  nl: ("januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"),
  pt: ("janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"),
)

// Internal helpers ----------------------------------------------------------

#let _filled(value) = {
  value not in (none, "", [])
}

// Reject misspelled options, which would otherwise be ignored silently.
#let _check_keys(supplied, defaults, name) = {
  for key in supplied.keys() {
    assert(
      key in defaults,
      message: "unknown " + name + " option \"" + key + "\"; expected one of: " + defaults.keys().join(", "),
    )
  }
}

#let _has_scheme(value) = {
  value.starts-with("https://") or value.starts-with("http://")
}

#let _normalize_author(author) = {
  let supplied = if author == none { (:) } else { author }
  assert(type(supplied) == dictionary, message: "author must be a dictionary")

  _check_keys(supplied, _default_author, "author")

  let normalized = _default_author + supplied
  // Treat `none` like a field that was left out.
  for (key, default) in _default_author {
    if default == "" and normalized.at(key) == none {
      normalized.insert(key, "")
    }
  }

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

  _check_keys(supplied, _default_theme, "theme")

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
    _check_keys(normalized.fonts, _default_theme.fonts, "theme.fonts")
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
    panic("theme.fonts must be a font family, a font stack, or a dictionary")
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
  assert(type(accentcolor) == color, message: "theme.accentcolor must be a color")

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

  _check_keys(supplied, _default_layout, "layout")

  let normalized = _default_layout + supplied
  assert(
    normalized.footer == "auto" or type(normalized.footer) == bool,
    message: "layout.footer must be true, false, or \"auto\"",
  )
  assert(type(normalized.justify) == bool, message: "layout.justify must be a boolean")
  assert(type(normalized.font_size) == length, message: "layout.font_size must be a length")
  assert(
    normalized.list_spacing == auto or type(normalized.list_spacing) == length,
    message: "layout.list_spacing must be auto or a length",
  )
  assert(
    normalized.date_format == auto or type(normalized.date_format) in (str, function),
    message: "layout.date_format must be auto, a datetime pattern, or a function",
  )
  normalized
}

// Recolor every six-digit SVG fill. This works for both the Font Awesome icons
// and the GitHub mark, which use different source colors. An icon without `alt`
// is decorative and hidden from assistive technology.
#let _icon(path, color: none, size: _icon_size, alt: none) = {
  let source = if color == none {
    path
  } else {
    bytes(read(path).replace(regex("#[0-9A-Fa-f]{6}"), color.to-hex()))
  }
  let icon = box(baseline: 15%, height: size, image(source, height: size, alt: alt))
  if alt == none { pdf.artifact(icon) } else { icon }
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

// Format a date for display. Strings are kept, except that "--" becomes an en
// dash as it would in markup.
#let _format_date(value, lang, format) = {
  if type(value) == str {
    value.replace("--", "–")
  } else if type(value) != datetime {
    value
  } else if type(format) == function {
    format(value)
  } else if type(format) == str {
    value.display(format)
  } else if lang == "en" {
    value.display("[month repr:long] [day padding:none], [year]")
  } else if lang in _month_names {
    let day = str(value.day())
    let month = _month_names.at(lang).at(value.month() - 1)
    let year = str(value.year())
    if lang == "de" {
      day + ". " + month + " " + year
    } else if lang in ("es", "pt") {
      day + " de " + month + " de " + year
    } else if lang == "fr" and day == "1" {
      "1er " + month + " " + year
    } else {
      day + " " + month + " " + year
    }
  } else {
    value.display("[year]-[month]-[day]")
  }
}

// Black or white, whichever stays readable on the given background.
#let _text_color_on(background) = {
  if oklab(background).components().first() > 70% { black } else { white }
}

#let _enum_marker(n, liststyle, headinglayout, primarycolor) = {
  let grid_layout = headinglayout == "grid"
  let marker_width = if grid_layout { _marker_column_width } else { _parindent }
  let side = if grid_layout { right } else { left }

  if liststyle == "fancy" {
    // The hidden strut gives the marker the same line box as the first line
    // of the item. Centering the badge in that box keeps it aligned with that
    // line for any font family or size, without a magic baseline offset.
    box(width: marker_width, {
      hide[Ag]
      place(horizon + side, context {
        let label = text(
          fill: _text_color_on(primarycolor),
          weight: "bold",
          size: 0.8em,
        )[#n]
        // Square for short numbers, wider when the number needs the room.
        let width = calc.max(1em.to-absolute(), measure(label).width + 0.3em.to-absolute())
        box(
          radius: 0.3em,
          width: width,
          height: 1em,
          fill: primarycolor,
          align(center + horizon, label),
        )
      })
    })
  } else {
    box(width: marker_width, align(side)[#n.])
  }
}

// Read entry keys, types, and years from BibTeX source. Formatting is left to
// Typst's own citation engine.
#let _bibtex_entries(source) = {
  let heads = source.matches(regex(`(?m)^[ \t]*@([A-Za-z]+)\s*[{(]\s*([^\s,{}()=]+)\s*,`.text))
  let entries = ()
  for (index, head) in heads.enumerate() {
    let (kind, key) = head.captures
    kind = lower(kind)
    if kind in ("comment", "preamble", "string") { continue }

    let end = if index + 1 < heads.len() { heads.at(index + 1).start } else { source.len() }
    let fields = source.slice(head.end, end)
    let year = fields.match(regex(`(?i)\b(?:year|date)\s*=\s*[{"]?\s*(\d{4})`.text))
    // Google Scholar exports arXiv papers as journal articles.
    if kind == "article" and fields.contains(regex(`(?i)\bjournal(?:title)?\s*=\s*[{"]?\s*arxiv`.text)) {
      kind = "preprint"
    }
    entries.push((
      key: key,
      kind: kind,
      // Undated entries are usually forthcoming, so they sort as newest.
      year: if year == none { 9999 } else { int(year.captures.first()) },
    ))
  }
  entries
}

// Read the same facts from Hayagriva YAML, translating types to their BibTeX
// names. An article's group depends on what it appeared in.
#let _yaml_entries(data) = {
  let get_year(item) = {
    let date = item.at("date", default: "")
    if type(date) == datetime { return date.year() }
    let found = str(date).match(regex(`\d{4}`.text))
    if found == none { none } else { int(found.text) }
  }
  let is_arxiv(item) = lower(repr((
    item.at("serial-number", default: none),
    item.at("url", default: none),
  ))).contains("arxiv")

  data.pairs().map(((key, entry)) => {
    assert(
      type(entry) == dictionary,
      message: "publications: YAML entry \"" + key + "\" is not a dictionary",
    )
    let parents = entry.at("parent", default: ())
    if type(parents) != array { parents = (parents,) }
    parents = parents.filter(parent => type(parent) == dictionary)
    let parent_types = parents.map(parent => lower(parent.at("type", default: "")))
    let in_proceedings = parent_types.any(kind => kind in ("proceedings", "conference"))
    let in_journal = parents.any(parent => (
      lower(parent.at("type", default: "")) in ("periodical", "newspaper")
        and not lower(repr(parent.at("title", default: ""))).contains("arxiv")
    ))
    let arxiv = is_arxiv(entry) or parents.any(parent => (
      lower(parent.at("type", default: "")) == "repository"
        or lower(repr(parent.at("title", default: ""))).contains("arxiv")
    ))

    let kind = lower(entry.at("type", default: "misc"))
    if kind in ("article", "anthos", "chapter", "entry") and in_proceedings {
      kind = "inproceedings"
    } else if kind in ("anthos", "chapter", "entry") {
      kind = "incollection"
    } else if kind in ("article", "manuscript", "misc", "web") and arxiv and not in_journal {
      kind = "preprint"
    } else if kind == "manuscript" {
      kind = "unpublished"
    }

    // The date may be given on the parent, such as the proceedings.
    let year = (entry, ..parents).map(get_year).find(year => year != none)
    (key: key, kind: kind, year: if year == none { 9999 } else { year })
  })
}

// Accept file contents or parsed YAML. Returns the entries together with the
// bytes that Typst's `bibliography` expects.
#let _read_publications(source) = {
  let data = if type(source) == dictionary {
    source
  } else {
    assert(
      type(source) in (str, bytes),
      message: "publications expects file contents, for example read(\"publications.yml\") or read(\"publications.bib\")",
    )
    let content = str(source)
    // No YAML key can start with "@", so this tells the formats apart.
    if content.contains(regex(`(?m)^[ \t]*@[A-Za-z]+\s*[{(]`.text)) {
      return (entries: _bibtex_entries(content), bytes: bytes(content))
    }
    yaml(bytes(content))
  }
  assert(
    type(data) == dictionary and data.len() > 0,
    message: "publications found no entries; expected BibTeX or Hayagriva YAML",
  )
  (entries: _yaml_entries(data), bytes: bytes(yaml.encode(data)))
}

// Embolden one author in formatted references. Handles "Ada M. Lovelace",
// "A. M. Lovelace", "Lovelace, Ada M.", and "Lovelace, A. M.".
#let _embolden_author(firstname, lastname, body) = {
  if firstname == "" or lastname == "" { return body }
  let escape(value) = value.replace(regex(`[\\.+*?()|\[\]{}^$]`.text), it => "\\" + it.text)
  let given = firstname.split(regex(`\s+`.text)).first()
  let initial = given.clusters().first()
  let first = escape(given)
  let last = escape(lastname)
  let initials = `(?:\p{Lu}\.[\s\-]*)`.text

  show regex(first + `\s+`.text + initials + "*" + last + `\b`.text): strong
  show regex(last + `,\s+(?:`.text + first + `\b|`.text + escape(initial) + `\.)(?:[\s\-]*\p{Lu}\.)*`.text): strong
  // Match all leading initials, so that "B. A. Lovelace" is not mistaken for
  // "A. Lovelace".
  show regex(initials + "+" + last + `\b`.text): it => {
    if it.text.starts-with(initial) { strong(it) } else { it }
  }
  body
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
  if display_name == none { display_name = "" }

  set text(
    font: theme.fonts.body,
    lang: lang,
    size: layout.font_size,
    fallback: true,
  )
  set document(
    author: display_name,
    title: if _filled(title) { title } else { display_name },
  )
  set page(
    paper: layout.paper,
    margin: layout.margin,
  )

  _style_state.update(_make_style(author, theme, layout))

  set block(spacing: layout.paragraph_spacing)
  set par(
    leading: layout.leading,
    spacing: layout.paragraph_spacing,
    justify: layout.justify,
    justification-limits: (tracking: (min: -0.01em, max: 0.02em)),
  )

  // A footer is shown on every page when enabled. With the default "auto"
  // setting, a one-page CV shows only the date, if there is one.
  let footer_mode = layout.footer
  let footer_date = if _filled(date) {
    _format_date(date, lang, layout.date_format)
  }
  let footer_right = if _filled(title) {
    smallcaps[#display_name #sym.dot.c #title]
  } else {
    smallcaps[#display_name]
  }
  set page(footer: context {
    let total = counter(page).final().first()
    let full = footer_mode == true or (footer_mode == "auto" and total > 1)
    let date_only = footer_mode == "auto" and not full and footer_date != none

    set text(fill: accent_color, size: 8.5pt)
    set par(justify: false)
    if full {
      grid(
        columns: (1fr, auto, 1fr),
        column-gutter: 1em,
        align: (left, center, right),
        if footer_date != none { smallcaps[#footer_date] } else { [] },
        counter(page).display("1 / 1", both: true),
        footer_right,
      )
    } else if date_only {
      smallcaps[#footer_date]
    }
  })

  set heading(numbering: none, outlined: false, bookmarked: true)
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

  set list(spacing: layout.list_spacing)
  set enum(
    numbering: n => _enum_marker(n, liststyle, headinglayout, primary_color),
    indent: if headinglayout == "grid" { 0em } else { _parindent },
    body-indent: if headinglayout == "grid" {
      _column_gutter
    } else {
      _column_gutter / 2
    },
    spacing: if layout.list_spacing == auto { 0.65em } else { layout.list_spacing },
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
      _icon(_phone_icon_path, color: accent_color, alt: "Phone"),
      tel_href,
      author.phone,
    ))
  }
  if author.email != "" {
    contact_items.push(_icon_link(
      _icon(_email_icon_path, color: accent_color, alt: "Email"),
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
      _icon(_web_icon_path, color: accent_color, alt: "Website"),
      _website_url(author.web),
      _display_url(author.web),
    ))
  }
  if author.orcid != "" {
    let is_url = _has_scheme(author.orcid)
    social_links.push(_icon_link(
      _icon(_orcid_icon_path, alt: "ORCID"),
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
      _icon(_github_icon_path, color: accent_color, alt: "GitHub"),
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
  let item_spacing = if style.list_spacing == auto {
    style.paragraph_spacing
  } else {
    style.list_spacing
  }
  set text(size: 1em, weight: 400)

  let marker = if style.liststyle == "fancy" {
    _icon(
      _bookmark_icon_path,
      color: style.primarycolor.lighten(30%),
      size: 0.75em,
    )
  } else {
    [•]
  }
  set list(
    // Nested items get a plain bullet and stay inside the content column.
    marker: (box(width: _marker_column_width, align(right, marker)), [•]),
    indent: 0em,
    body-indent: _column_gutter,
    spacing: item_spacing,
  )

  show terms.item: it => block(
    spacing: item_spacing,
    grid(
      columns: (_left_column_width, 1fr),
      align: (right, left),
      column-gutter: _column_gutter,
      it.term,
      it.description,
    ),
  )

  body
}

// One dated entry: a position, degree, grant, course, talk, or service role.
//
// `organization` appears below the title. `detail` and `location` share the
// right column; `detail` suits a department, a grant amount, or a course code.
// `university` and `department` are the 0.2.0 names for `organization` and
// `detail`, and still work.
#let resume_entry(
  date: none,
  title: none,
  organization: none,
  detail: none,
  location: none,
  description: none,
  university: none,
  department: none,
) = context {
  assert(
    not (_filled(organization) and _filled(university)),
    message: "use either organization or university, not both",
  )
  assert(
    not (_filled(detail) and _filled(department)),
    message: "use either detail or department, not both",
  )
  let organization = if _filled(organization) { organization } else { university }
  let detail = if _filled(detail) { detail } else { department }

  let style = _style_state.get()
  let has_description = _filled(description)

  // Rows are spaced like lines of text. The absolute length keeps the gap the
  // same in the smaller right column. Empty fields take up no space.
  let line_gap = style.leading.to-absolute()
  let rows(..parts) = stack(
    dir: ttb,
    spacing: line_gap,
    ..parts.pos().filter(_filled),
  )
  let main = rows(
    if _filled(title) { strong(title) },
    if _filled(organization) { emph(organization) },
  )
  // Give the smaller text the line height of the body, so that both columns
  // share their baselines.
  let meta = {
    set par(leading: line_gap)
    text(size: 0.9em, top-edge: measure[H].height, rows(detail, location))
  }

  // The middle column is flexible. The right column follows the width of the
  // detail/location text, up to 30% of the page, so that a long department
  // cannot squeeze the title column.
  //
  // This block never breaks and stays with the description. The description is
  // a separate block, so a long one continues on the next page.
  block(breakable: false, sticky: has_description, _adaptive_layout(size => {
    set par(justify: false)
    let meta_width = calc.min(measure(meta).width, size.width * 30%)
    grid(
      columns: (_left_column_width, 1fr, meta_width),
      align: (right + top, left + top, right + top),
      column-gutter: _column_gutter,
      if _filled(date) { _format_date(date, text.lang, style.date_format) },
      main,
      meta,
    )
  }))
  if has_description {
    v(line_gap, weak: true)
    pad(left: _left_column_width + _column_gutter, description)
  }
}

// A publication list, grouped by type and newest first. It accepts the two
// formats that Typst's `bibliography` does, Hayagriva YAML and BibTeX:
//
//   #publications(read("publications.yml"))
//   #publications(read("publications.bib"))
//
// Already parsed YAML, as in `publications(yaml("publications.yml"))`, works
// too.
//
// - style: any citation style that `cite` accepts.
// - groups: an array of (title: .., types: (..)) dictionaries that sets the
//   headings, their order, and the BibTeX types in each. Use `none` for one
//   ungrouped list.
// - other_title: the heading for types that no group lists.
// - highlight: `auto` emboldens the CV's author. A string or regex emboldens
//   that text instead, and `none` turns this off.
// - reversed: count down, so that the newest item has the highest number.
//
// Call this once per document, and without a separate `bibliography`.
#let publications(
  source,
  style: "association-for-computing-machinery",
  groups: _default_publication_groups,
  other_title: "Other",
  highlight: auto,
  reversed: true,
) = context {
  let style_values = _style_state.get()
  let data = _read_publications(source)

  // Sorting is stable, so entries from the same year keep their file order.
  let entries = data.entries.sorted(key: entry => -entry.year)
  assert(entries.len() > 0, message: "publications found no entries")

  let sections = if groups == none {
    ((title: none, entries: entries),)
  } else {
    let known = groups.map(group => group.types).flatten()
    groups.map(group => (
      title: group.title,
      entries: entries.filter(entry => entry.kind in group.types),
    )) + ((
      title: other_title,
      entries: entries.filter(entry => entry.kind not in known),
    ),)
  }

  let reference(entry) = {
    // Numeric styles add their own label, such as "[1]". The list numbers the
    // entries already.
    show regex(`^(?:\[\d+\]|\(\d+\)|\d{1,3}\.)\s*`.text): none
    let body = cite(label(entry.key), form: "full", style: style)
    if highlight == auto {
      _embolden_author(style_values.firstname, style_values.lastname, body)
    } else if highlight != none {
      show highlight: strong
      body
    } else {
      body
    }
  }

  let position = 0
  for section in sections {
    if section.entries.len() == 0 { continue }
    if section.title != none { heading(level: 2, section.title) }
    // References usually wrap, so they need more room than short items.
    set enum(spacing: 1em) if style_values.list_spacing == auto
    enum(..section.entries.enumerate().map(((index, entry)) => {
      let number = position + index
      enum.item(
        if reversed { entries.len() - number } else { number + 1 },
        reference(entry),
      )
    }))
    position += section.entries.len()
  }

  // `cite` needs a bibliography in the document, but it must not be printed.
  show bibliography: none
  bibliography(data.bytes, title: none)
}

// Reverse the numbering of enum items. The visual numbering is reversed while
// the document order remains unchanged. Nested lists count up as usual.
#let reverse(enumlist) = {
  set enum(reversed: true)
  show enum: it => {
    set enum(reversed: false)
    it
  }
  enumlist
}
