# moderncv

A compact, customizable curriculum vitae template for Typst 0.15.
Version 0.2.0 merges partial configuration with sensible defaults, fixes entry
alignment and page breaks, and keeps a clean one-page CV free of a footer.

![Preview of the included template](thumbnail.png)

## Quick start

This package lives in the repository's `packages/local` namespace. Point Typst
at the directory that contains the `local` folder, then initialize the template:

```sh
export TYPST_PACKAGE_PATH=/path/to/typst-packages/packages
typst init @local/moderncv:0.2.0 my-cv
cd my-cv
typst compile main.typ
```

If you installed the package under another namespace, change `@local` in the
import in `template/main.typ` accordingly.

The default font is **Libertinus Serif**, which ships with Typst. No extra font
setup is required. To use another installed family, set `theme.fonts` (a string
applies it everywhere; a dictionary selects the heading, body, and name roles).

```typ
#import "@local/moderncv:0.2.0": *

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
  department: "Analytical Engine Laboratory",
  university: "Royal Institution",
  location: "London, UK",
  description: [Led a cross-functional team and delivered three major projects.],
)

= Skills

#resume_list[
  / Programming: Typst, Python, C++
  / Languages: English, French
]
```

`date` is a fixed label or `datetime`; it is never taken from the compile
clock. With the default `layout.footer: "auto"`, the footer appears only when
the CV is longer than one page. Set `footer: true` to show a dated footer on a
one-page CV as well.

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

Only the contact channels you supply are rendered.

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
| `justify` | `false` | Ragged right is the default; set `true` for justified paragraphs. |
| `leading` | `0.78em` | Line spacing. |
| `paragraph_spacing` | `1.45em` | Space between blocks. |
| `list_spacing` | `0.65em` | Space between list/enum items. |
| `footer` | `"auto"` | `"auto"` shows it only on multi-page CVs; `true` always; `false` never. |

`lang` is passed to Typst's text language setting. A `datetime` given as `date`
is shown in the footer as a long English date when the footer is visible.

### `resume_entry`

```typ
resume_entry(
  date: "",
  title: "",
  department: "",
  university: "",
  location: "",
  description: "",
)
```

The date occupies the left column. The title and department form the first
row, the italic university and location the second, and `description` spans
both content columns beneath them. The whole entry is kept together, so a
long entry moves to the next page instead of being split.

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

### `reverse`

Wrap an enumerated list to print its numbers in reverse document order while
leaving the items in place:

```typ
#reverse[
  + Most recent award
  + Earlier award
]
```

## Migrating from 0.1.0

Version 0.1.0 is untouched. To upgrade, copy the template and change the
import to `@local/moderncv:0.2.0`. The changes most likely to affect an
existing document are:

- Partial `author` and `theme` dictionaries now merge with defaults. You no
  longer need to repeat every field, including unused social links.
- The default font is now the embedded `Libertinus Serif` instead of an
  absent-system-font-dependent `Noto Sans`. Set
  `theme: (fonts: "Noto Sans")` if it is installed and you want the old face.
- `date` defaults to `none`, not the compile date. Pass a fixed date to keep
  output reproducible.
- With `layout.footer: "auto"`, a one-page CV has no footer. Set
  `layout: (footer: true)` to restore the always-on footer.
- Paragraphs are ragged right by default. Set `layout: (justify: true)` to
  restore the previous justified body text.
- `"line"` is the canonical name for the line heading style; the old
  `headinglayout: ""` is still accepted as an alias. `"grid"` is unchanged.
- `resume_entry` now gives its content full flexible width, aligns the
  description across both content columns, and prevents entry splitting.
  Page breaks may therefore move to a different place.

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
theme, sparse authors, page breaks, and first-line alignment of fancy enum
markers. From the repository root:

```sh
export TYPST_PACKAGE_PATH="$PWD/packages"
typst compile packages/local/moderncv/0.2.0/tests/grid.typ /tmp/moderncv-grid.pdf
typst compile packages/local/moderncv/0.2.0/tests/sparse.typ /tmp/moderncv-sparse.pdf
typst compile packages/local/moderncv/0.2.0/tests/edge-cases.typ /tmp/moderncv-edge-cases.pdf
typst compile packages/local/moderncv/0.2.0/tests/enum-alignment.typ /tmp/moderncv-enum-alignment.pdf
```

The package itself is licensed under GPL-3.0-only; see [LICENSE](LICENSE).
Icon credits are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
