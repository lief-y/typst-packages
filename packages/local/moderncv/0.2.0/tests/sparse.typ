#import "@local/moderncv:0.2.0": *

// Visual regression: a partial author and partial theme. Only the GitHub link
// is supplied; it should sit flush with the right margin. No date or footer
// should be generated, apart from the explicitly required always-on footer.
#show: resume.with(
  author: (
    firstname: "Grace",
    lastname: "Hopper",
    github: "gracehopper",
  ),
  theme: (primarycolor: rgb("#7a1f3d")),
  date: [Last updated: December 2026],
  layout: (footer: true),
)

= Profile

This sparse CV sets only the name and GitHub account. The accent colour follows
the single primary-colour override, and the absent phone, email, address,
website, ORCID, and positions add neither blank rows nor unwanted gaps.

= Experience

#resume_entry(
  date: [2024--present],
  title: "Principal Engineer",
  department: "Compilers Group",
  university: "Example Laboratory",
  location: "Arlington, USA",
  description: [Working on dependable compilers and clear technical writing.],
)

#resume_list[
  - One short publication.
  - Another short publication.
]
