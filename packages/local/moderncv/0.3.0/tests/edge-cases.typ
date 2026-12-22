#import "@local/moderncv:0.3.0": *

// Visual regression: a very long name and address, multi-line department
// names, long unbroken URLs, a partial font dictionary, and a block after a
// forced page break. No element should overflow the margin or split.
#show: resume.with(
  title: "Curriculum Vitae",
  author: (
    firstname: "Maximilian Alexander",
    lastname: "von Example-With-a-Long-Surname",
    address: [Department of Applied Mathematics, Example Institute of
      Technology, 77 Long Street, Cambridge, MA 02139, USA],
    phone: "+1 (617) 555-0199",
    email: "maximilian.alexander.von.example@example-institute.example",
    web: "https://example.org/a/very/long/research/profile/address",
    github: "https://github.com/example-research-organisation",
    positions: ("Applied mathematician", "Numerical analyst", "Educator"),
  ),
  theme: (
    primarycolor: rgb("#3d5a40"),
    headinglayout: "line",
    fonts: (
      heading: "New Computer Modern",
      body: "Libertinus Serif",
    ),
  ),
  layout: (paper: "us-letter", margin: 1in),
  date: [December 2026],
)

= Profile

The name font should fall back to the heading font while body text uses the
second font. All links in the header remain on the page and right-aligned.
Long email addresses and URLs may wrap, but must stay inside the page.

= Experience

#resume_entry(
  date: [2022--present],
  title: "Senior Research Fellow in Computational Methods and Scientific Computing",
  department: "Department of Computational and Applied Mathematics",
  university: "Example Institute of Technology",
  location: "Cambridge, Massachusetts, USA",
  description: [The right-hand metadata column is capped so this long title
    and department wrap naturally. The description spans both content columns
    and ends with a deliberately long URL: https://example.org/research/projects/computational-methods/reproducibility/2026.],
)

#resume_entry(
  date: [2018--2022],
  title: "Research Associate",
  department: "Computing Group",
  university: "University of London",
  location: "London, UK",
  description: [A shorter entry with no long metadata.],
)

#pagebreak()

#resume_entry(
  date: [2014--2018],
  title: "Doctoral Researcher",
  department: "Department of Mathematics and Statistics",
  university: "University of London",
  location: "London, UK",
  description: [This entry begins a new page as one block. It should not be
    split from its date, title, or metadata.],
)
