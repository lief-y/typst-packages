#import "@local/moderncv:0.3.0": *

// Visual regression: empty fields leave no gaps, nested and three-digit
// numbering, list spacing, a localised date, and a description that continues
// on the next page instead of being cut off.
#show: resume.with(
  title: "Lebenslauf",
  author: (firstname: "Ada", lastname: "Lovelace", phone: none),
  date: datetime(year: 2026, month: 3, day: 1),
  lang: "de",
)

= Entries

#resume_entry(date: "2024--2027", title: "Grant", organization: "Funder", detail: [\$500,000])
#resume_entry(date: "2016", title: "Title and date only")
#resume_entry(date: "2015", title: "Location only", location: "London, UK")

= Lists

#resume_list[
  - Item
    - Nested item
  / Term: Description
]

#reverse[
  + Second
    + Nested one
    + Nested two
  + First
]

#enum(start: 99, [Ninety-nine], [One hundred])

= Long entry

#resume_entry(date: "2020--2024", title: "Long description", description: lorem(700))
