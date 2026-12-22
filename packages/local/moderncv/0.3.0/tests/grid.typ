#import "@local/moderncv:0.3.0": *

// Visual regression: grid headings, plain lists, reversed numbering, an A4
// page, justified text, a long name, and a footer on a multi-page CV.
#show: resume.with(
  title: "Curriculum Vitae",
  author: (
    firstname: "Alexandria Catherine",
    lastname: "Richardson",
    address: [Department of Computational Science, Example Institute,
      Cambridge, Massachusetts, USA],
    phone: "+1 (617) 555-0142",
    email: "alexandria.richardson@example.org",
    web: "https://example.org/research/alexandria-richardson",
    github: "alexandria-richardson",
    orcid: "https://orcid.org/0000-0002-1825-0097",
    positions: (
      "Computational mathematician",
      "Research software engineer",
      "Scientific computing",
    ),
  ),
  date: datetime(year: 2026, month: 12, day: 19),
  theme: (
    headinglayout: "grid",
    liststyle: "plain",
    primarycolor: rgb("#0b4f6c"),
    accentcolor: rgb("#9a6700"),
  ),
  layout: (
    paper: "a4",
    margin: 1in,
    justify: true,
    footer: "auto",
  ),
)

= Profile

#lorem(75)

= Experience

#resume_entry(
  date: [2022--present],
  title: "Senior Research Fellow in Computational Methods and Scientific Computing",
  department: "Department of Computational and Applied Mathematics",
  university: "Example Institute of Technology",
  location: "Cambridge, Massachusetts, USA",
  description: [
    Lead a cross-functional team developing numerical methods for large-scale
    simulation. The group ships open-source software, publishes reproducibility
    studies, and mentors early-career researchers. A long description should
    wrap across both content columns without disturbing the alignment of the
    department or location above it.
  ],
)

#resume_entry(
  date: [2019--2022],
  title: "Research Scientist",
  department: "Scientific Computing Group",
  university: "Example University",
  location: "Boston, USA",
  description: [Developed adaptive solvers and maintained a widely used
    open-source library for numerical differential equations.],
)

#resume_entry(
  date: [2017--2019],
  title: "Postdoctoral Associate",
  department: "Institute for Applied Mathematics",
  university: "Example State University",
  location: "New York, USA",
  description: [Built reproducible benchmarks and co-authored four
    peer-reviewed papers on high-order discretization methods.],
)

#resume_entry(
  date: [2014--2017],
  title: "Research Assistant",
  department: "Mathematics and Statistics",
  university: "Example University",
  location: "London, UK",
  description: [Implemented symbolic and numerical solvers for a national
    research project, and presented results at two international conferences.],
)

#resume_entry(
  date: [2012--2014],
  title: "Junior Analyst",
  department: "Data Science Unit",
  university: "Example Institute",
  location: "Paris, France",
  description: [Analysed simulation data and prepared technical reports for
    interdisciplinary teams.],
)

= Awards

#reverse[
  + Best Paper Award, International Conference on Computing, 2026
  + Early Career Research Prize, Example Institute, 2022
  + Outstanding Teaching Assistant Award, Example University, 2016
]

= Selected publications

#resume_list[
  - A. C. Richardson and B. Babbage. _Adaptive solvers for multiscale
    simulation_. Journal of Numerical Methods, 2025.
  - A. C. Richardson, C. Turing, and D. Knuth. _Reproducible benchmarks for
    differential equations_. Proceedings of Scientific Computing, 2021.
]
