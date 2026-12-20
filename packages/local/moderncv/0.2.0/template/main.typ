#import "@local/moderncv:0.2.0": *

#show: resume.with(
  title: "Curriculum Vitae",
  author: (
    firstname: "Ada",
    lastname: "Lovelace",
    address: [London, United Kingdom],
    phone: "+44 20 7946 0958",
    email: "ada@example.com",
    web: "example.com",
    github: "adalovelace",
    orcid: "0000-0002-1825-0097",
    positions: ("Mathematician", "Computer pioneer"),
  ),
  // Every theme key is optional. Override just the ones you need.
  theme: (
    primarycolor: rgb("#2e59a7"),
    headinglayout: "line", // or "grid"
    liststyle: "fancy", // or "plain"
    // fonts: (heading: "Noto Sans", body: "Noto Sans", name: "Noto Sans"),
  ),
  // A fixed date keeps the PDF reproducible.
  date: [Updated December 2026],
  layout: (
    paper: "us-letter",
    margin: 1in,
    justify: false,
    footer: "auto", // show the footer only when the CV exceeds one page
  ),
)

= Profile

Mathematician and computer pioneer with a strong record of turning abstract
ideas into practical methods. I work at the intersection of numerical analysis,
programming, and technical communication, and I enjoy leading teams that ship
well-documented tools.

= Experience

#resume_entry(
  date: [2022--present],
  title: "Senior Research Fellow",
  department: "Analytical Engine Laboratory",
  university: "Royal Institution",
  location: "London, UK",
  description: [Lead a cross-functional team and deliver three major research
    projects. Designed the laboratory's open-source computing curriculum.],
)

#resume_entry(
  date: [2018--2022],
  title: "Research Associate",
  department: "Computing Group",
  university: "University of London",
  location: "London, UK",
  description: [Developed numerical methods for symbolic computation and
    co-authored four peer-reviewed papers.],
)

= Education

#resume_entry(
  date: [2014--2018],
  title: "PhD in Mathematics",
  department: "Department of Mathematics",
  university: "University of London",
  location: "London, UK",
)

= Selected publications

#resume_list[
  - A. Lovelace, B. Babbage, and C. Turing. _Notes on the analytical engine_.
    Journal of Symbolic Computation, 2024.
  - A. Lovelace and C. Turing. _Symbolic methods for mechanical computation_.
    Proceedings of the Computing Society, 2022.
]

= Skills

#resume_list[
  / Programming: Typst, Python, C++, Julia
  / Languages: English, French
  / Methods: numerical analysis, symbolic computation, teaching
]
