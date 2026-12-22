# moderncv

A compact, customizable curriculum vitae template for Typst 0.14 or later.
Version 0.3.0 adds grouped publication lists from YAML or BibTeX, lets long
entries continue on the next page, and produces accessible PDFs. Documents
written for 0.2.0 work unchanged; see [Migrating from 0.2.0](#migrating-from-020).

![Preview of the included template](thumbnail.png)

## Quick start

This package lives in the repository's `packages/local` namespace. Point Typst
at the directory that contains the `local` folder, then initialize the template:

```sh
export TYPST_PACKAGE_PATH=/path/to/typst-packages/packages
typst init @local/moderncv:0.3.0 my-cv
cd my-cv
typst compile main.typ
```

If you installed the package under another namespace, change `@local` in the
import in `template/main.typ` accordingly.

The default font is **Libertinus Serif**, which ships with Typst. No extra font
setup is required. To use another installed family, set `theme.fonts` (a string
applies it everywhere; a dictionary selects the heading, body, and name roles).

```typ
#import "@local/moderncv:0.3.0": *

#show: resume.with(
  title: "Curriculum Vitae",
  author: (
    firstname: "Ada",
    lastname: "Lovelace",
    email: "ada@example.com",
    positions: ("Mathematician", "Computer pioneer"),
  ),
  theme: (primarycolor: rgb("#2e59a7")),
  date: [December 2026],
)

= Profile

A short professional summary goes here.

= Experience

#resume_entry(
  date: [2022--present],
  title: "Senior Research Fellow",
  detail: "Analytical Engine Laboratory",
  organization: "Royal Institution",
  location: "London, UK",
  description: [Led a cross-functional team and delivered three major projects.],
)

= Publications

#publications(read("publications.yml"))

= Skills

#resume_list[
  / Programming: Typst, Python, C++
  / Languages: English, French
]
```

`date` is a fixed label or `datetime`; it is never taken from the compile
clock. With the default `layout.footer: "auto"`, a one-page CV shows only the
date, if you set one, and a longer CV shows the full footer. Set `footer: true`
for the full footer on every CV, or `footer: false` for none.

## API

### `resume`

```typ
resume(
  title: "",
  author: (:),
  date: none,
  theme: (:),
  layout: (:),
  lang: "en",
  body,
)
```

Use it as `#show: resume.with(...)`. Sections are ordinary Typst level-one
headings (`= Experience`), and `resume_entry` / `resume_list` go below them.
Level-two headings are also styled for sub-sections.

Every field of `author` is optional:

| Field | Behaviour |
| --- | --- |
| `firstname`, `lastname` | Displayed in the header and footer. |
| `positions` | A string or an array of strings, shown under the name. |
| `address` | Content shown at the upper right. |
| `phone` | Displayed as a `tel:` link. |
| `email` | Displayed as a `mailto:` link. |
| `web` | Bare domain or URL; `https://` is added for the link and hidden in the label. |
| `github` | Handle, `@handle`, or full profile URL. |
| `orcid` | ORCID iD or full ORCID URL. |

Only the contact channels you supply are rendered. A misspelled key in `author`,
`theme`, or `layout` stops compilation with a list of the valid names.

`theme` accepts any subset of these keys:

| Key | Default | Notes |
| --- | --- | --- |
| `headinglayout` | `"line"` | `"line"` draws a fading rule under the heading; `"grid"` puts a bar in the left column. |
| `liststyle` | `"fancy"` | `"fancy"` uses colored bookmark markers; `"plain"` uses ordinary bullets/numbers. |
| `primarycolor` | `rgb("#2e59a7")` | Headings, name, and emphasis. |
| `accentcolor` | follows `primarycolor` unless set | Positions, icons, and footer. |
| `fonts` | `"Libertinus Serif"` | A family name, a fallback stack, or `(heading: ..., body: ..., name: ...)`. Missing `name` falls back to `heading`. |

Fonts must be available to the Typst compiler. For example:

```typ
theme: (
  primarycolor: rgb("#1f3a5f"),
  headinglayout: "grid",
  liststyle: "plain",
  fonts: (
    heading: "Noto Sans",
    body: "Noto Sans",
    name: "Noto Sans",
  ),
)
```

`layout` accepts:

| Key | Default | Notes |
| --- | --- | --- |
| `paper` | `"us-letter"` | Any Typst paper name, e.g. `"a4"`. |
| `margin` | `1in` | Any Typst margin value. |
| `font_size` | `11pt` | Body text size. |
| `justify` | `false` | Ragged right is the default; set `true` for justified paragraphs. |
| `leading` | `0.78em` | Line spacing. |
| `paragraph_spacing` | `1.45em` | Space between paragraphs and blocks. |
| `list_spacing` | `auto` | Space between list items. `auto` uses `0.65em` for enums, `1em` for publications, and `paragraph_spacing` in `resume_list`. A length applies to all of them. |
| `footer` | `"auto"` | `"auto"` shows the full footer on multi-page CVs and only the date on one page; `true` always shows it in full; `false` never. |
| `date_format` | `auto` | How a `datetime` is written. `auto` follows `lang`; a pattern such as `"[day].[month].[year]"` or a function also works. |

`lang` is passed to Typst's text language setting. It also decides how a
`datetime` is written, unless `layout.date_format` is set.

### `resume_entry`

```typ
resume_entry(
  date: none,
  title: none,
  organization: none,
  detail: none,
  location: none,
  description: none,
)
```

The date occupies the left column, with the title and the italic organization
beside it. `detail` and `location` share the right column; `detail` suits a
department, a grant amount, or a course code. `description` spans both content
columns beneath them and continues on the next page when it is long. Fields you
leave out take up no space.

`university` and `department` are the older names for `organization` and
`detail`, and still work. In a string, `"2020--2024"` is printed with an en dash.

### `resume_list`

```typ
resume_list[
  - First bullet
  - Second bullet
]

resume_list[
  / Programming: Typst, Python, C++
  / Languages: English, French
]
```

Use it with a Typst `list` or `terms` list. Items are aligned to the same
columns as `resume_entry`, and the current `theme.liststyle` controls the
markers.

### `publications`

```typ
publications(
  source,
  style: "association-for-computing-machinery",
  groups: (...),
  other_title: "Other",
  highlight: auto,
  reversed: true,
)
```

Prints a numbered publication list, grouped by type and newest first, with your
name in bold. `source` is the content of a bibliography file in either format
that Typst supports:

```typ
#publications(read("publications.yml")) // Hayagriva YAML
#publications(read("publications.bib")) // BibTeX
```

`publications(yaml("publications.yml"))` works too.

| Option | Notes |
| --- | --- |
| `style` | Any citation style name that Typst's `cite` accepts, e.g. `"ieee"` or `"apa"`. |
| `groups` | An array of `(title: ..., types: (...))`, which sets the headings, their order, and the types in each. `none` gives one ungrouped list. |
| `other_title` | Heading for types that no group lists. |
| `highlight` | `auto` finds the CV's author. Pass a string or regex to choose the text, or `none` to turn it off. |
| `reversed` | `true` gives the newest item the highest number; `false` counts up. |

Types use their BibTeX names, such as `article`, `inproceedings`, and `book`.
YAML types are translated: an `Article` becomes `article`, `inproceedings`, or
`preprint` depending on its `parent`. arXiv papers count as `preprint` in both
formats. For example, to translate the headings:

```typ
#publications(
  read("publications.yml"),
  groups: (
    (title: "Zeitschriftenartikel", types: ("article",)),
    (title: "Konferenzbeiträge", types: ("inproceedings",)),
  ),
  other_title: "Weitere",
)
```

Limits:

- Call it once per document, and without a separate `bibliography`.
- With BibTeX, the tested styles leave out the school of a thesis. In YAML, put
  it in `organization`.
- Some styles shorten first names. A co-author with your surname and initial is
  then in bold too.

### `reverse`

Wrap an enumerated list to print its numbers in reverse document order while
leaving the items in place:

```typ
#reverse[
  + Most recent award
  + Earlier award
]
```

Nested lists inside it count up as usual.

## Migrating from 0.2.0

Change the import to `@local/moderncv:0.3.0`. No other edit is needed, and
0.2.0 stays available for documents that still import it. You may notice:

- `resume_entry` accepts `organization` and `detail`, which also suit grants,
  teaching, and service. `university` and `department` remain as aliases.
- A long description now continues on the next page. Entries without a
  description no longer leave a gap below them.
- The lines of a `resume_entry` are spaced like ordinary text, following
  `leading`, and its left and right columns line up. Entries are slightly
  taller than before.
- `paragraph_spacing` now applies to paragraphs as well as blocks, so
  consecutive paragraphs are slightly further apart by default. An explicit
  `list_spacing` now applies to `resume_list` and plain bullet lists too.
- A one-page CV with a `date` shows that date in the footer. Set
  `layout: (footer: false)` to hide it.
- Number badges use the full primary color for contrast.
- A `datetime` follows `lang` in English, German, French, Spanish, Italian,
  Dutch, and Portuguese. Other languages use `2026-03-01`.
- Misspelled `author`, `theme`, and `layout` keys, which used to be ignored, are
  now errors.

## Migrating from 0.1.0

Version 0.1.0 is untouched. To upgrade, change the import to
`@local/moderncv:0.3.0`. Besides the changes above, the ones most likely to
affect an existing document are:

- Partial `author` and `theme` dictionaries now merge with defaults. You no
  longer need to repeat every field, including unused social links.
- The default font is now the embedded `Libertinus Serif` instead of an
  absent-system-font-dependent `Noto Sans`. Set
  `theme: (fonts: "Noto Sans")` if it is installed and you want the old face.
- `date` defaults to `none`, not the compile date. Pass a fixed date to keep
  output reproducible.
- With `layout.footer: "auto"`, a one-page CV has no full footer. Set
  `layout: (footer: true)` to restore the always-on footer.
- Paragraphs are ragged right by default. Set `layout: (justify: true)` to
  restore the previous justified body text.
- `"line"` is the canonical name for the line heading style; the old
  `headinglayout: ""` is still accepted as an alias. `"grid"` is unchanged.
- `resume_entry` now gives its content full flexible width, aligns the
  description across both content columns, and keeps the title row with the
  start of the description. Page breaks may therefore move to a different place.

To get the old look explicitly:

```typ
#show: resume.with(
  author: (...),
  date: [December 2026],
  layout: (justify: true, footer: true),
  theme: (headinglayout: "line", fonts: "Noto Sans"),
)
```

Names beginning with an underscore, including the icon helpers, are now
internal implementation details. Customize colors, icons, layout, and fonts
through the options above rather than importing those helpers.

## Tests and preview

The `tests` directory contains visual regression documents for the grid/plain
theme, sparse authors, page breaks, entries and lists, publications in both
formats, and first-line alignment of fancy enum markers. From the repository
root:

```sh
export TYPST_PACKAGE_PATH="$PWD/packages"
for test in packages/local/moderncv/0.3.0/tests/*.typ; do
  typst compile "$test" "/tmp/moderncv-$(basename "$test" .typ).pdf"
done
```

The package itself is licensed under GPL-3.0-only; see [LICENSE](LICENSE).
Icon credits are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
