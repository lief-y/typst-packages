#import "@preview/nth:0.2.0": nth

#let datedisp(
  weekdayname: true,
  date
) = {
  if type(date) != datetime { 
    date 
  } else { 
    if weekdayname {
      date.display("[weekday repr:long]")
      [,]
      h(0.25em)
    }
    [#date.display("[month repr:long]") #nth(date.day()), #date.year()]
  }
}

#let semester(date) = {
  let semestername = {
    if (date.month() == 1 and date.day() <= 25) {
      "Winter"
    } else if date.month() < 6 {
      "Spring"
    } else if date.month() < 8  {
      "Summer"
    } else {
      "Fall"
    }
  }
  semestername + " " + str(date.year())
}

// #let lines(count) = {
//     for _ in range(count) {
//         block(spacing: 1.6em, line(length:100%, stroke: rgb("#616A6B")) )
//     }
// }

// Global state 
#let show_sol = state("s", false)
#let total_points = state("t", 0)
#let total_bonus = state("b", 0)

#let qstcounter = counter("question-counter");
#let bonuscounter = counter("bonus-counter");

/*
  function for the numbering of the questions and questions
*/
#let questionnumbering = (..args) => {
    let nums = args.pos()
    if nums.len() == 1 {
      numbering("1. ", nums.last())
    } else if nums.len() == 2 {
      numbering("(1) ", nums.last())
    }
  }

/*
  draws a small gray box which indicates the amount of points for that question/question
  points: given points -> needs to be an integer
  plural: if true it displays an s if more than one point
*/

#let pointbox(points, plural: false, total_include: true) = {
  assert.eq(type(points), int)
  if total_include {
    total_points.update(t => t + points)
  }
  box(
    inset: 2pt,
    radius: 0.2em,
    fill: rgb("#98e3fd").lighten(50%),
    {
      set text(weight: "regular")
      set align(center + horizon)
      [#points #smallcaps[pt#if points > 1 [s]]]
    }
  )
}

/*
  template for a grid to display the pointbox on the right side.
*/
#let pointgrid(body, points, bonusqst: false) = {
  grid(
    columns: (100%, 10%),
    gutter: 1em,
    body,
    if points != none {
        pointbox(points, total_include: not bonusqst)
    }
  )
}

#let question(points: none, title: "", bonus: false, content) = {
    pointgrid({
      set text(weight: 600)
      if bonus == false {
        metadata("question")
        qstcounter.step()
        context(qstcounter.display(questionnumbering))
      } else {
        metadata("Bonus")
        bonuscounter.step()
        if points != none { total_bonus.update(b => b + points) }
        [Bonus Question ] + context(bonuscounter.display(questionnumbering))
      } + if title == "" {text(weight: "regular", content)} else {title}
    },
    points, 
    bonusqst: bonus
  )
  if title != "" {
    pad(left: 1em, text(weight: "regular", content))
  }
}

#let part(body, points: none, bonus: false, level: 2) = {
  pointgrid({
      qstcounter.step(level: level) 
      pad(left: 1em, context(qstcounter.display(questionnumbering)) + body)
    },
    points,
    bonusqst: bonus
  )
}

#let _render-part-banner(title, subtitle: none) = align(
  center,
  block(
    above: 0.9em,
    below: 0.8em,
    inset: (x: 1em, y: 0.45em),
    radius: 3pt,
    fill: luma(240),
    stroke: 1pt + black,
  )[
    #text(13pt, weight: "bold")[#title]
    #if subtitle != none [
      #linebreak()
      #text(9.5pt, weight: "regular")[#subtitle]
    ]
  ],
)

#let exam-part(title, short: none, subtitle: none, reset-counter: false) = {
  if reset-counter {
    qstcounter.update(0)
  }
  [#metadata((kind: "exam-part", title: if short != none { short } else { title })) <exam-part>]
  _render-part-banner(title, subtitle: subtitle)
}

/*
  solution for a question
  will only be printed if the global state show_sol is true.
  You can achieve this by calling show_sol.update(true) from your document.
  Optional you can give a placeholder which will be printed if show_sol is false.
*/
#let solution(solution, placeholder: []) = {
    context {
      if show_sol.get() == false { placeholder }
    }
    set text(fill: rgb( 55, 43, 251 ))
    context {
      if show_sol.get() == true {
        block(
          width: 100%, 
          inset: 1em,
          stroke: blue+1.5pt,
          radius: 5pt,
          {
            strong[Solution: ]
            solution
          }
        )
      }
    }
}

/*
  body will only be printed if show_sol is false
*/
#let notifso(body) = {
  locate(loc => {
    if show_sol.at(loc) == false { body }
  })
}

#import "@preview/name-it:0.1.1": *

#let pagetotal = context{
  let firstqstpage = {
    if query(metadata.where(value: "question")).len() > 0 {
      query(metadata.where(value: "question")).first().location().page()
    } else {
      query(metadata.where(value: "startofexam")).first().location().page()
    }
  }

  let totalpagesofquestions = {if query(metadata.where(value: "Bonus")).len() > 0 { 
      query(metadata.where(value: "Bonus")).first().location().page() - firstqstpage
    } else {counter(page).final().first() - firstqstpage}
  }

  name-it(totalpagesofquestions)
}

#let questiontotal = context{ name-it(query(metadata.where(value: "question")).len()) }
#let pointtotal = context{
  total_points.final()
}


#set par(leading: 0.55em, first-line-indent: 1.8em, justify: true)

// The exam function defines how your document looks.
#let exam(
  kind: "Exam", // indicates the type of exam -> Class Test | Pop Quiz | Short Test
  date: datetime.today(),  // date of the exam
  coursenumber: "", // course number
  coursetitle: "", // course title name
  college: "", // displays the school's name in text or logo in image.
  version: "A", //Letter or Number
  instructor: "", // instructor name
  lhead: "",
  chead: "",
  rhead: "",
  lfoot: "", 
  rfoot: "",
  intro: none,  // used to display a hint about clean writing and if grammar is valued, etc...
  sol: false, // show solutions
  coverpage: true, // show name and grade box
  gradetable: true,
  gradetable-by-part: false,
  body
) = {
  let show-gradetable = gradetable != false
  let split-by-part = show-gradetable and (gradetable-by-part or gradetable == "parts")
  // Cover page

  if coverpage {
    set text(size: 11pt)
    let cell(content) = {
      set align(left)
      rect(
        width: 100%,
        height: 100%,
        inset: 0.5em,
        stroke: 1.5pt, //(left: 1pt, right: 1pt),
        [
          #set text(14pt, weight: "medium")
          #content
        ]
      )
    }
    set page(
      margin: (top: 1.2in),
      header:   grid(
        columns: (1fr, 1fr, 1fr),
        align: top,
        rows: (0.6in),
        cell()[#smallcaps("Name (PRINT):")],
        cell()[#smallcaps("ID:")],
        cell()[#smallcaps("Signature:")],
      ),
      footer: {
          grid(
            align: (left+horizon, center+horizon, right+horizon),
            columns: (1fr, 1fr,1fr),
            strong(semester(datetime.today())),
            lfoot,
            if rfoot != "" {strong(rfoot)} else {instructor}
          )
        }
    )


  align(center, text(18pt, weight: "semibold", {
    if coursenumber != "" { coursenumber }
    if coursetitle != "" {
      linebreak()
      coursetitle
      linebreak()
    }
    if kind != "" {kind}
  }))

  if intro != none {
    block(
      // fill: rgb("#98e3fd").lighten(70%),
      above: 1em,
      inset: 0.5em, 
      width: 100%, 
      radius: 0.3em, 
      stroke: none
    )[
      #set text(12pt)
      #set par(
        leading: 0.8em,
        justify: true
      )    
      #pad(x: 0.5em)[
        #text(14pt, weight: "bold")[Instructions and Policies]
        
        #intro
      ]
    ]
  } 
    
// create grading table
  if show-gradetable {
    context {
      let start-loc = query(metadata.where(value: "startofexam")).first().location()
      let end-loc = query(metadata.where(value: "endofexam")).first().location()
      let q-locs = query(metadata.where(value: "question").after(start-loc).before(end-loc)).map(m => m.location())
      let b-locs = query(metadata.where(value: "Bonus").after(start-loc).before(end-loc)).map(m => m.location())

      let qscores = ()
      let qnums = ()
      for i in range(q-locs.len()) {
        let loc = q-locs.at(i)
        let next-loc = if i + 1 < q-locs.len() { q-locs.at(i + 1) } else { end-loc }
        qscores.push(total_points.at(next-loc) - total_points.at(loc))
        qnums.push(qstcounter.at(loc).first() + 1)
      }

      let bscores = ()
      let bnums = ()
      for j in range(b-locs.len()) {
        let loc = b-locs.at(j)
        let next-loc = if j + 1 < b-locs.len() { b-locs.at(j + 1) } else { end-loc }
        bscores.push(total_bonus.at(next-loc) - total_bonus.at(loc))
        bnums.push(bonuscounter.at(loc).first() + 1)
      }

      let fmt-q(num, pts) = [*Q#num*\ (#pts pts)]
      let fmt-b(num, pts) = [*Bonus #num*\ (#pts pts)]

      let parts = ()
      let has-named-part = false
      if split-by-part {
        let events = query(
          selector
            .or(
              heading.where(level: 1),
              <exam-part>,
              metadata.where(value: "question"),
              metadata.where(value: "Bonus"),
            )
            .after(start-loc)
            .before(end-loc),
        )
        let has-cur = false
        let cur-title = none
        let cur-items = ()
        let cur-reg = 0
        let cur-bonus = 0
        let qi = 0
        let bi = 0

        for ev in events {
          let f = ev.func()
          if f == heading {
            if has-cur {
              parts.push((title: cur-title, items: cur-items, regular-pts: cur-reg, bonus-pts: cur-bonus))
            }
            has-cur = true
            has-named-part = true
            cur-title = ev.body
            cur-items = ()
            cur-reg = 0
            cur-bonus = 0
          } else if f == metadata and type(ev.value) == dictionary and ev.value.at("kind", default: none) == "exam-part" {
            if has-cur {
              parts.push((title: cur-title, items: cur-items, regular-pts: cur-reg, bonus-pts: cur-bonus))
            }
            has-cur = true
            has-named-part = true
            cur-title = ev.value.title
            cur-items = ()
            cur-reg = 0
            cur-bonus = 0
          } else if f == metadata and ev.value == "question" {
            if not has-cur {
              has-cur = true
              cur-title = none
              cur-items = ()
              cur-reg = 0
              cur-bonus = 0
            }
            let pts = qscores.at(qi)
            cur-items.push(fmt-q(qnums.at(qi), pts))
            cur-reg += pts
            qi += 1
          } else if f == metadata and ev.value == "Bonus" {
            if not has-cur {
              has-cur = true
              cur-title = none
              cur-items = ()
              cur-reg = 0
              cur-bonus = 0
            }
            let pts = bscores.at(bi)
            cur-items.push(fmt-b(bnums.at(bi), pts))
            cur-bonus += pts
            bi += 1
          }
        }
        if has-cur {
          parts.push((title: cur-title, items: cur-items, regular-pts: cur-reg, bonus-pts: cur-bonus))
        }
      }
      let non-empty-parts = parts.filter(p => p.items.len() > 0)

      v(1fr)
      if split-by-part and has-named-part and non-empty-parts.len() > 0 {
        let cells = ()
        let row-heights = ()
        for p in non-empty-parts {
          let p-title = if p.title != none { p.title } else { [General] }
          let subtotal-content = if p.regular-pts == 0 and p.bonus-pts > 0 {
            [#text(9.5pt)[Bonus:] #h(1fr) / +#strong[#p.bonus-pts]]
          } else {
            [#text(9.5pt)[Subtotal:] #h(1fr) / #strong[#p.regular-pts]]
          }
          cells.push(table.cell(colspan: 4, align: left + horizon, inset: (x: 0.7em, y: 0.35em), fill: luma(235), text(weight: "bold")[#p-title]))
          cells.push(table.cell(colspan: 2, align: right + horizon, inset: (x: 0.6em, y: 0.35em), fill: white, subtotal-content))
          row-heights.push(2.5em)

          let part-rows = calc.ceil(p.items.len() / 6)
          for r in range(part-rows) {
            let start = r * 6
            let end = calc.min(start + 6, p.items.len())
            let slice = p.items.slice(start, end)
            cells += slice + ([],) * (6 - slice.len()) + ([],) * 6
            row-heights += (3em, 3em)
          }
        }
        row-heights.push(3em)

        table(
          columns: (1fr, ) * 6,
          align: center+horizon,
          stroke: 1.5pt,
          rows: row-heights,
          ..cells,
          table.cell(colspan: 2, align: right, stroke: (left: none, bottom: none))[],
          table.cell(colspan: 2, inset: 0.5em, text(1.6em)[*Total Score :*]),
          table.cell(colspan: 2, inset: 0.5em, [#h(1fr) / #pointtotal])
        )
      } else {
        let all-items = (
          range(q-locs.len()).map(i => fmt-q(qnums.at(i), qscores.at(i)))
          + range(b-locs.len()).map(j => fmt-b(bnums.at(j), bscores.at(j)))
        )
        let totalofall = all-items.len()
        let rows = calc.ceil(totalofall / 6)
        let cells = ()
        for r in range(rows) {
          let start = r * 6
          let end = calc.min(start + 6, totalofall)
          let slice = all-items.slice(start, end)
          cells += slice + ([],) * (6 - slice.len()) + ([],) * 6
        }

        table(
          columns: (1fr, ) * 6,
          align: center+horizon,
          stroke: 1.5pt,
          rows: (3em, 3em) * rows + (3em,),
          ..cells,
          table.cell(colspan: 2, align: right, stroke: (left: none, bottom: none))[],
          table.cell(colspan: 2, inset: 0.5em, text(1.6em)[*Total Score :*]),
          table.cell(colspan: 2, inset: 0.5em, [#h(1fr) / #pointtotal])
        )
      }
      v(0.5em)
    }
  }
  
  pagebreak()

  set page(header: none, footer: none)
  
  pagebreak()
  counter(page).update(1)
}



  // Set page, headers and footers for the main body

  set page(
    header: {
      set block(spacing: 0.5em)
      set text(12pt, weight: "bold")
      if college != "" {
        align(center)[#college];
      } else {}
      grid(
        columns: (1fr, 2.5fr, 1fr),
        align: (left, center, right),
        if lhead != none {
            if lhead != "" {lhead} else {semester(date)}
        },
        text(14pt)[
              #if chead != "" {chead} else if coursetitle != "" [#coursetitle #if college!= "" {} else {linebreak()} #kind] else [#kind]
        ],
        if rhead != none {
            if rhead != "" {rhead} else {"Ver. " + version}
        }
      )
      line(length: 100%)
    },
    header-ascent: 15%,
    // footer-descent: 40%,
    footer: {
      set text(10pt, weight: "bold")
      grid(
        columns:(1fr, 5em, 1fr),
        align: (left+horizon, center+horizon, right+horizon),
        if lfoot != none {
            if lfoot != "" { lfoot } else { datedisp(date) }
          },
        context(counter(page).display("1 / 1", both: true)),
        if rfoot != none {
            if rfoot != "" {rfoot} else { instructor }
          }
      )
    }
  )
  
  // Update global state show solution
    
  show_sol.update(sol)

  

  // End before-body
  
  // Main body.

  show heading.where(level: 1): it => _render-part-banner(it.body)

  show heading.where(level: 2): it => {
    set block(above: 1.2em, below: 1em)
    set text(weight: 600)
    question[#it.body]
  }
  
  show heading.where(level: 3): it => {
    set text(weight: "regular")
    part(points: none)[#it.body]
  }


  let inline_list(counter-fmt, it) = {
    if it.tight {
      grid(
        columns: (1fr,) * calc.min(it.children.len(), 4),
        column-gutter: 0.5em,
        row-gutter: 1.8em,
        ..it.children
            .enumerate()
            .map(((n, item)) => grid(
              columns: (auto, 1fr),
              column-gutter: .5em,
              counter-fmt(n + 1),
              item.body,
            ))
      )
    } else {
      it
    }
  }

  // show list: inline_list.with(_ => sym.bullet)
  show enum: inline_list.with(numbering.with("1)"))

  // Content-Body

  metadata("startofexam")

  body

  metadata("endofexam")
}
