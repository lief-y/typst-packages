#import "@local/moderncv:0.3.0": *

// Visual regression: Hayagriva YAML. Expect continuous reversed numbering over
// Journal Articles (forthcoming first), Conference Papers, Books and Chapters,
// Preprints, Theses, and Other. "A. M. Lovelace" is bold, "B. A. Lovelace" is
// not.
#show: resume.with(
  title: "Curriculum Vitae",
  author: (firstname: "Ada", lastname: "Lovelace"),
)

= Publications

#publications(read("publications.yml"))
