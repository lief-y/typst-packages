#import "@local/moderncv:0.3.0": *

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
    footer: "auto", // one page: date only; several pages: full footer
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
  detail: "Analytical Engine Laboratory",
  organization: "Royal Institution",
  location: "London, UK",
  description: [Lead a cross-functional team and deliver three major research
    projects. Designed the laboratory's open-source computing curriculum.],
)

#resume_entry(
  date: [2018--2022],
  title: "Research Associate",
  detail: "Computing Group",
  organization: "University of London",
  location: "London, UK",
  description: [Developed numerical methods for symbolic computation and
    co-authored four peer-reviewed papers.],
)

= Education

#resume_entry(
  date: [2014--2018],
  title: "PhD in Mathematics",
  detail: "Department of Mathematics",
  organization: "University of London",
  location: "London, UK",
)

= Selected publications

// Entries are grouped by type, newest first, with your name in bold.
#publications(read("publications.yml"))

= Skills

#resume_list[
  / Programming: Typst, Python, C++, Julia
  / Languages: English, French
]
