#import "@local/moderncv:0.2.0": *

// Visual regression: a wrapped fancy enum item must center its numbered badge
// on the first line, at both the default size and an enlarged text size.
#let award = [Best Paper Award, International Conference on Computing, 2026,
  for work on adaptive solvers for multiscale simulation and reproducible
  numerical benchmarks. This item intentionally wraps across several lines.]

#show: resume.with(
  title: "Curriculum Vitae",
  author: (
    firstname: "Ada",
    lastname: "Lovelace",
  ),
  theme: (
    headinglayout: "line",
    liststyle: "fancy",
  ),
  layout: (
    justify: false,
  ),
)

= Awards

#reverse(
  enum(
    award,
    award,
    award,
  )
)

= Larger text

#text(size: 18pt)[
  #reverse(enum(award, award))
]
