#import "@local/moderncv:0.3.0": *

// Visual regression: BibTeX, the grid layout, and custom groups. Expect
// "Papers" (4, 3), "Preprints" (2, the arXiv export), and "Further work" (1).
#show: resume.with(
  title: "Curriculum Vitae",
  author: (firstname: "Ada", lastname: "Lovelace"),
  theme: (headinglayout: "grid"),
)

= Publications

#publications(
  read("publications.bib"),
  groups: (
    (title: "Papers", types: ("article", "inproceedings")),
    (title: "Preprints", types: ("preprint",)),
  ),
  other_title: "Further work",
)
