#import "@preview/touying:0.7.0": *
#import "@preview/cetz:0.4.2": canvas, draw
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: none,
  footer-progress: false,
  footer-right: none,
  slide-counter: none,
  // Smaller top/bottom margins than the theme's 2em, so content has room
  config-page(margin: (top: 0.45cm, bottom: 1.1cm, x: 0.78cm)),
  footer: (self) => {
    block(
      width: 100%,
      fill: rgb("#0f172a"),
      inset: (x: 1em, y: 0.5em),
    )[
      #set text(font: "Lato", size: 14pt, fill: white)
      #grid(
        columns: (1fr, 1fr, 1fr, auto),
        align(left)[Dimitris Skondras Mexis],
        align(center)[BSc Thesis -- Fall '26],
        align(center)[NKUA],
        align(right)[#context counter(page).display()]
      )
    ]
  }
)

#set text(font: "Lato", size: 18pt)

// Review notes: visible in the PDF; set `show-todos` to false to hide them all
#let show-todos = true
#let todo(body) = if show-todos {
  box(fill: rgb("#dc2626"), inset: (x: 0.4em), outset: (y: 0.25em), radius: 3pt,
    text(size: 12pt, weight: "bold", fill: white)[TODO: #body])
}

// References, numbered in order of first appearance in the talk.
// `cite("key")` prints the number as a small grey [n]; the References slide
// at the end lists them all.
#let references = (
  ("nvd", [NIST. National Vulnerability Database. #raw("nvd.nist.gov").]),
  ("cgc", [DARPA. Cyber Grand Challenge, 2014–2016.]),
  ("aixcc", [DARPA. AI Cyber Challenge (AIxCC), 2023–2025.]),
  ("apeg", [D. Brumley, P. Poosankam, D. Song, J. Zheng. Automatic Patch-Based Exploit Generation is Possible. IEEE S&P 2008.]),
  ("aeg", [T. Avgerinos, S. K. Cha, B. L. T. Hao, D. Brumley. AEG: Automatic Exploit Generation. NDSS 2011.]),
  ("mayhem", [S. K. Cha, T. Avgerinos, A. Rebert, D. Brumley. Unleashing Mayhem on Binary Code. IEEE S&P 2012.]),
  ("q", [E. J. Schwartz, T. Avgerinos, D. Brumley. Q: Exploit Hardening Made Easy. USENIX Security 2011.]),
  ("majorca", [A. Nurmukhametov et al. MAJORCA: Multi-Architecture JOP and ROP Chain Assembler. ISPRAS 2021.]),
  ("riscyrop", [T. Cloosters et al. RiscyROP: Automated Return-Oriented Programming Attacks on RISC-V and ARM64. RAID 2022.]),
  ("ropbot", [K. Zeng et al. ropbot, 2026.]),
  ("ropper", [S. Schirra. Ropper. #raw("github.com/sashs/Ropper").]),
  ("valgrind", [N. Nethercote, J. Seward. Valgrind: A Framework for Heavyweight Dynamic Binary Instrumentation. PLDI 2007.]),
  ("angr", [Y. Shoshitaishvili et al. SoK: (State of) The Art of War: Offensive Techniques in Binary Analysis. IEEE S&P 2016.]),
)
#let cite(key) = {
  let i = references.position(((k, _)) => k == key)
  assert(i != none, message: "unknown reference: " + key)
  text(size: 14pt, weight: "regular", fill: luma(45%))[\[#(i + 1)\]]
}

// Corrected slide-title function
#let slide-title(title) = block(
  width: 100%,
  fill: rgb("#0f172a"),
  inset: (x: 0.6em, y: 0.5em),
  radius: 2pt,
)[
  #set text(font: "Lato", size: 30pt, fill: white, weight: "bold")
  #title
]

#let info-box(body, width, inset: 1em) = block(
  fill: rgb("#f8fafc"),
  stroke: rgb("#cbd5e1"),
  radius: 6pt,
  inset: inset,
  width: width,
)[#body]

#let title-info-box(title, body, width) = block(
  fill: rgb("#f8fafc"),
  stroke: rgb("#cbd5e1"),
  radius: 6pt,
  inset: 0.5em,
  width: width,
)[
  #text(weight: "bold", size: 1.1em)[#title]

  #body
]

// A titled box with an explicit width and height (see `box-row`)
#let sized-box(title, body, w, h) = block(
  width: w,
  height: h,
  fill: rgb("#f8fafc"),
  stroke: rgb("#cbd5e1"),
  radius: 6pt,
  inset: 0.5em,
)[
  #text(weight: "bold", size: 1.1em)[#title]

  #body
]

// A row of boxes that all have the same width and the same height.
// `items` is an array of (title, body) pairs. If `arrow` is given, it is
// placed between consecutive boxes. Items whose index is in `hidden` keep
// their place but are not shown (used to build the page-by-page reveals).
#let box-row(items, arrow: none, hidden: (), gutter: 8pt) = layout(size => {
  let n = items.len()
  let arrow-w = if arrow == none { 0pt } else { measure(arrow).width }
  let gaps = if arrow == none {
    (n - 1) * gutter
  } else {
    (n - 1) * arrow-w + (2 * n - 2) * gutter
  }
  let bw = (size.width - gaps) / n
  let h = items
    .map(it => measure(sized-box(it.at(0), it.at(1), bw, auto)).height)
    .fold(0pt, (a, b) => if b > a { b } else { a })
  let cols = ()
  let cells = ()
  for (i, it) in items.enumerate() {
    let hide-it = i in hidden
    if i > 0 and arrow != none {
      cols.push(auto)
      let a = align(horizon + center, arrow)
      cells.push(if hide-it { hide(a) } else { a })
    }
    cols.push(bw)
    let b = sized-box(it.at(0), it.at(1), bw, h)
    cells.push(if hide-it { hide(b) } else { b })
  }
  grid(columns: cols, column-gutter: gutter, ..cells)
})

// An SVEX listing with line numbers. Indented lines continue the statement
// above them, so they get no number.
#let svex(code, start: 1) = {
  let lines = code.split("\n")
  show raw.line: it => {
    let number = if it.text.starts-with(" ") { none } else {
      start - 1 + lines.slice(0, it.number).filter(l => not l.starts-with(" ")).len()
    }
    box(width: 1.7em, text(fill: luma(55%))[#number])
    it.body
  }
  raw(block: true, code)
}

#let stage-box(body) = box(
  width: 3cm, height: 1.1cm, radius: 3pt,
  fill: rgb("#e8eef9"), stroke: 1pt + black,
  align(center + horizon, text(size: 12pt, weight: "bold", body)),
)

#let data-box(body) = box(
  width: 2.1cm, height: 0.9cm, radius: 2pt,
  fill: luma(97%),
  stroke: (paint: luma(40%), thickness: 0.7pt, dash: "dashed"),
  align(center + horizon, text(size: 10pt, body)),
)

#let io(body) = text(size: 10pt, style: "italic", align(center, body))

// Four-year CVE growth chart (horizontal bars, 2026 hatched as partial year).
#let cve-chart(w: 11.5, h: 5.8) = canvas({
  import draw: *
  let data = (
    (2016, 6517, "6,517", false),
    (2020, 19222, "19,222", false),
    (2024, 40704, "40,704", false),
    (2026, 84553, "84,553", true),
  )
  let maxv = 90000
  let x0 = 1.5
  let x1 = w - 2.4
  let bar-h = 0.72
  let gap = 0.34
  let top = h - 0.8
  let bottom = 0.8
  let plot-w = x1 - x0

  // gridlines and scale
  for v in (0, 20000, 40000, 60000, 80000) {
    let x = x0 + plot-w * v / maxv
    line((x, bottom), (x, top), stroke: (paint: luma(88%), thickness: 0.6pt, dash: "dashed"))
    content((x, bottom - 0.2), text(size: 14pt, fill: luma(45%), if v == 0 [0] else [#(v / 1000)k]), anchor: "north")
  }
  line((x0, bottom), (x0, top), stroke: 0.8pt + rgb("#475569"))

  for (i, (year, v, txt, partial)) in data.enumerate() {
    let y1 = top - i * (bar-h + gap)
    let y0 = y1 - bar-h
    let xb = x0 + plot-w * v / maxv
    if partial {
      rect((x0, y0), (xb, y1), fill: rgb("#ffedd5"), stroke: 0.8pt + rgb("#c2410c"))
      // diagonal hatch inside the 2026 bar
      let spacing = 0.25
      let bmin = y0 - xb
      let bmax = y1 - x0
      let steps = int((bmax - bmin) / spacing)
      for k in range(steps + 1) {
        let b = bmin + k * spacing
        let xl = calc.max(x0, y0 - b)
        let xr = calc.min(xb, y1 - b)
        if xr > xl + 0.01 {
          line((xl, xl + b), (xr, xr + b), stroke: 0.7pt + rgb("#ea580c"))
        }
      }
    } else {
      rect((x0, y0), (xb, y1), fill: rgb("#64748b"), stroke: none)
    }
    content((x0 - 0.15, (y0 + y1) / 2), text(size: 15pt, weight: "bold", fill: if partial { rgb("#c2410c") } else { rgb("#0f172a") }, str(year)), anchor: "east")
    content((xb + 0.12, (y0 + y1) / 2), text(size: 14pt, weight: if partial { "bold" } else { "regular" }, fill: if partial { rgb("#c2410c") } else { rgb("#0f172a") }, txt + if partial { " *" } else { "" }), anchor: "west")
  }
})

// A milestone timeline: an axis with year markers above a row of
// equal-height cards (heights follow the content). Each milestone has
// year, name, authors and body; `hot: true` marks it in orange and `badge`
// adds a small tag after the name. Milestones whose index is in `hidden`
// keep their place but are not shown.
#let milestone-timeline(mile, hidden: ()) = layout(size => {
  let n = mile.len()
  let gap = 0.45cm
  let cw = (size.width - (n - 1) * gap) / n
  let is-hot(m) = m.at("hot", default: false)
  let card-body(m) = {
    let hot = is-hot(m)
    text(size: 18pt, weight: "bold", fill: if hot { rgb("#c2410c") } else { rgb("#0f172a") })[#m.name]
    let badge = m.at("badge", default: none)
    if badge != none {
      h(0.4em)
      box(fill: rgb("#ea580c"), inset: (x: 0.3em, y: 0.15em), radius: 2pt,
        text(size: 14pt, fill: white, weight: "bold", badge))
    }
    linebreak()
    text(size: 14pt, fill: luma(45%))[#m.authors]
    v(0.1em)
    text(size: 18pt)[#m.body]
  }
  let card(m, h) = {
    let hot = is-hot(m)
    block(
      width: cw, height: h, radius: 5pt, inset: 0.45em,
      fill: if hot { rgb("#fff7ed") } else { rgb("#eff6ff") },
      stroke: 1pt + if hot { rgb("#ea580c") } else { rgb("#3b82f6") },
      card-body(m),
    )
  }
  let h = mile.map(m => measure(card(m, auto)).height).fold(0pt, calc.max)

  // axis: year labels, a horizontal line, a dot and a connector per card
  let axis-h = 1.35cm
  let line-y = 0.95cm
  block(width: size.width, height: axis-h, spacing: 0pt, {
    place(dy: line-y, line(length: 100%, stroke: 1.4pt + rgb("#64748b")))
    for (i, m) in mile.enumerate() {
      if i in hidden { continue }
      let xc = cw / 2 + i * (cw + gap)
      let hot = is-hot(m)
      place(dx: xc - 2cm, dy: 0cm, box(width: 4cm, align(center,
        text(size: 18pt, weight: "bold", fill: if hot { rgb("#c2410c") } else { rgb("#0f172a") }, m.year))))
      place(dx: xc, dy: line-y, line(end: (0pt, axis-h - line-y), stroke: 0.9pt + rgb("#64748b")))
      place(dx: xc - 4pt, dy: line-y - 4pt, circle(radius: 4pt, fill: rgb("#0f172a")))
    }
  })
  grid(columns: (cw,) * n, column-gutter: gap,
    ..mile.enumerate().map(((i, m)) => if i in hidden { hide(card(m, h)) } else { card(m, h) }))
})

// Previous work on automated code reuse (slide "Previous Work").
#let previous-work-timeline(hidden: ()) = milestone-timeline((
  (year: "2011", name: "Q", authors: [Schwartz et al. #cite("q")], body: [First end-to-end ROP chain generator.]),
  (year: "2021", name: "MAJORCA", authors: [Nurmukhametov et al. #cite("majorca")], body: [Chaining as a *graph search*, any architecture.]),
  (year: "2022", name: "RiscyROP", authors: [Cloosters et al. #cite("riscyrop")], body: [Automated ROP chains on *RISC-V* and *ARM64*.]),
  (year: "2026", name: "ropbot", authors: [Zeng et al. #cite("ropbot")], hot: true, badge: "SOTA", body: [*ROPBlocks*: graph search from $O(2^n)$ to $O(n)$.]),
), hidden: hidden)

// Upper lane of "Previous Work": the automatic exploit generation (AEG)
// lineage as small chips, with an orange fork line from AEG down to Q's year
// in the code-reuse timeline below. `n` chips are shown; `fork` shows the
// fork line. Hidden parts keep their place.
#let aeg-lane(n: 3, fork: true) = layout(size => {
  // one line per chip: name, first author and year
  let chips = (
    ("APEG", [Brumley et al. · 2008 #cite("apeg")]),
    ("AEG", [Avgerinos et al. · 2011 #cite("aeg")]),
    ("Mayhem", [Cha et al. · 2012 #cite("mayhem")]),
  )
  let chip-h = 0.95cm
  let lane-h = 1.6cm
  let arrow = text(size: 20pt, fill: rgb("#64748b"))[$arrow.r$]
  let aw = measure(arrow).width + 0.3cm
  // the three chips share the full width
  let chip-w = (size.width - 2 * aw) / 3
  let shown(on, x) = if on { x } else { hide(x) }
  // the Q card is the first of four columns in the timeline below
  let q-x = (size.width - 3 * 0.45cm) / 4 / 2
  block(width: size.width, height: lane-h, spacing: 0pt, {
    for (i, (name, sub)) in chips.enumerate() {
      let x = i * (chip-w + aw)
      place(dx: x, shown(i < n, block(
        width: chip-w, height: chip-h, radius: 5pt, inset: (x: 0.5em, y: 0.3em),
        fill: rgb("#f1f5f9"), stroke: 1pt + rgb("#94a3b8"),
        align(center + horizon)[
          #text(size: 18pt, weight: "bold")[#name]
          #h(0.3em)
          #text(size: 14pt, fill: luma(45%))[#sub]
        ],
      )))
      if i > 0 {
        place(dx: x - aw + 0.15cm, dy: chip-h / 2 - 0.4cm, shown(i < n, arrow))
      }
    }
    // fork: down from AEG, left to above Q's year label, then down
    let ax = chip-w + aw + chip-w / 2
    let mid = chip-h + 0.32cm
    let c = rgb("#ea580c")
    let st = 1.4pt + c
    shown(fork, {
      place(dx: ax, dy: chip-h, line(end: (0pt, mid - chip-h), stroke: st))
      place(dx: q-x, dy: mid, line(end: (ax - q-x, 0pt), stroke: st))
      place(dx: q-x, dy: mid, line(end: (0pt, lane-h - mid + 0.05cm), stroke: st))
      place(dx: q-x - 4pt, dy: lane-h, polygon(fill: c, (0pt, 0pt), (8pt, 0pt), (4pt, 6pt)))
      place(dx: ax + 0.25cm, dy: mid - 0.22cm,
        text(size: 14pt, weight: "bold", fill: c)[fork: ROP automation])
    })
  })
})

// Automating security in general (slide "Automating Security").
// More systems will be added here later.
#let automation-timeline(hidden: ()) = milestone-timeline((
  (year: "2016", name: "Cyber Grand Challenge", authors: [DARPA #cite("cgc")], body: [Machines find, patch and exploit bugs, unaided.]),
  (year: "2023–25", name: "AIxCC", authors: [DARPA #cite("aixcc")], body: [AI finds and fixes bugs in open-source software.]),
  (year: "Today", name: "Agentic tools", authors: "industry and research", hot: true, body: [Find bugs in *minutes*, faster than we can check.]),
), hidden: hidden)

// "What These Tools Do": bug -> defenses -> reuse code -> exploit, as
// equal-height boxes with titles on top. Boxes whose index is in `hidden`
// keep their place but are not shown.
#let tools-pipeline(hidden: ()) = layout(size => {
  // captions are kept to one line, so the 2x2 grid is even
  let chip(name, cap) = block(
    width: 100%, radius: 4pt, inset: (x: 0.4em, y: 0.3em),
    fill: white, stroke: 0.8pt + rgb("#fb923c"),
    align(center)[
      #text(size: 16pt, weight: "bold")[#name] \
      #text(size: 14pt, fill: rgb("#334155"))[#cap]
    ],
  )
  let boxes = (
    ([Bug], [the attacker can hijack the program], rgb("#fee2e2"), rgb("#dc2626")),
    ([Defenses in the way], [
      #grid(columns: (1fr, 1fr), gutter: 0.35em,
        chip[DEP][no injected code],
        chip[ASLR][random addresses],
        chip[PIE][random code base],
        chip[Canaries][guard the stack],
      )
      #v(0.15em)
      #text(size: 14pt, fill: rgb("#7c2d12"))[beaten by an info leak + code reuse]
    ], rgb("#ffedd5"), rgb("#ea580c")),
    ([Reuse existing code], [pick *gadgets*: short snippets already in the binary], rgb("#e0f2fe"), rgb("#0284c7")),
    ([Exploit], [gadgets chained into a working attack], rgb("#dcfce7"), rgb("#16a34a")),
  )
  let n = boxes.len()
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.15cm
  // the defenses box is wider: it holds four chips
  let weights = (0.8, 1.75, 1, 0.85)
  let unit = (size.width - (n - 1) * (aw + 2 * gap)) / weights.sum()
  let bws = weights.map(w => w * unit)
  let card((title, body, fill, stroke-c), bw, h) = {
    let head = align(center, text(size: 20pt, weight: "bold", title))
    let desc = align(center + horizon, text(size: 16pt, fill: rgb("#334155"), body))
    block(
      width: bw, height: h, radius: 6pt, inset: 0.6em, fill: fill, stroke: 1pt + stroke-c,
      if h == auto { stack(spacing: 0.5em, head, desc) } else {
        grid(rows: (auto, 1fr), row-gutter: 0.5em, head, desc)
      },
    )
  }
  let h = boxes.enumerate().map(((i, b)) => measure(card(b, bws.at(i), auto)).height).fold(0pt, calc.max)
  let cells = ()
  for (i, b) in boxes.enumerate() {
    let show-it(x) = if i in hidden { hide(x) } else { x }
    if i > 0 { cells.push(show-it(align(center + horizon, arrow))) }
    cells.push(show-it(card(b, bws.at(i), h)))
  }
  let cols = range(2 * n - 1).map(i => if calc.even(i) { bws.at(int(i / 2)) } else { aw })
  grid(columns: cols, column-gutter: gap, ..cells)
})

// "Introducing Sunacchi": each limitation of earlier tools (greyed, left)
// with Sunacchi's answer (green, right). The last two limitations share one
// answer card. `n` answer groups are shown (1: open source, 2: queryable,
// 3: high fidelity); hidden rows keep their place.
#let limits-to-answers(n: 3) = {
  let limit-card(title, cap) = block(
    width: 100%, height: 100%, radius: 5pt, inset: (x: 0.6em, y: 0.35em),
    fill: luma(96%), stroke: 0.8pt + luma(80%),
    align(horizon)[
      #text(size: 18pt, weight: "bold", fill: luma(45%))[#title] \
      #text(size: 14pt, fill: luma(50%))[#cap]
    ],
  )
  let answer-card(title, cap) = block(
    width: 100%, height: 100%, radius: 5pt, inset: (x: 0.7em, y: 0.35em),
    fill: rgb("#dcfce7"), stroke: 1pt + rgb("#16a34a"),
    align(horizon)[
      #text(size: 20pt, weight: "bold", fill: rgb("#166534"))[#title] \
      #text(size: 16pt, fill: rgb("#334155"))[#cap]
    ],
  )
  let arrow = align(center + horizon, text(size: 24pt, fill: rgb("#334155"))[$arrow.r$])
  // row i belongs to answer group g
  let group = (1, 2, 3, 3)
  let shown(i, x) = if group.at(i) <= n { x } else { hide(x) }
  let limits = (
    ("Closed source", "cannot be inspected or extended"),
    ("UI / UX limits", "hard to fit into real workflows"),
    ("Gadgets left behind", "leaves available gadgets unchecked"),
    ("Missing features", "ignores flags and other assembly semantics"),
  )
  grid(
    columns: (1fr, auto, 1.25fr),
    rows: (1.75cm,) * 4,
    column-gutter: 0.5em,
    row-gutter: 0.3em,
    shown(0, limit-card(..limits.at(0))), shown(0, arrow),
    shown(0, answer-card[Open source][inspect it, extend it]),
    shown(1, limit-card(..limits.at(1))), shown(1, arrow),
    shown(1, answer-card[Flexible and queryable][an interactive shell: describe a gadget, get the matches]),
    shown(2, limit-card(..limits.at(2))), shown(2, arrow),
    grid.cell(rowspan: 2, shown(2, answer-card[High fidelity][every gadget Ropper finds is lifted, with flags and full semantics in SVEX])),
    shown(3, limit-card(..limits.at(3))), shown(3, arrow),
  )
}

// "Binary Lifter – Interface": gadget (address + bytes) -> Binary Lifter ->
// SVEX, as one row. `step` 1: the lifter; 2: adds the input; 3: adds the
// output. Hidden parts keep their place.
#let lifter-interface(step: 3) = layout(size => {
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.3cm
  let shown(on, x) = if on { x } else { hide(x) }
  let card(title, body, caption, fill, stroke-c, w) = block(
    width: w, radius: 6pt, inset: 0.7em, fill: fill, stroke: 1pt + stroke-c,
  )[
    #align(center, text(size: 20pt, weight: "bold", title))
    #v(0.2em)
    #body
    #v(0.2em)
    #align(center, text(size: 14pt, fill: luma(40%), caption))
  ]
  let input = card(
    [Gadget],
    text(size: 16pt)[
      address #h(1fr) #raw("0x401000") \
      bytes #h(1fr) #raw("50 5b c3")
    ],
    [#raw("push rax; pop rbx; ret")],
    rgb("#e8eef9"), rgb("#1e3a8a"), 6.4cm,
  )
  let output = card(
    [SVEX],
    text(size: 16pt, svex("[Sub64(rsp,0x8)] = rax\nrbx = rax\nrip = [rsp]\nrsp = Add64(rsp,0x8)")),
    [stored in the database for queries],
    rgb("#dcfce7"), rgb("#16a34a"), 8.4cm,
  )
  let lw = size.width - 6.4cm - 8.4cm - 2 * aw - 4 * gap
  let lifter = block(width: lw, height: 3cm, radius: 6pt, fill: rgb("#0f172a"),
    align(center + horizon, text(size: 22pt, weight: "bold", fill: white)[Binary \ Lifter]))
  grid(
    columns: (6.4cm, aw, lw, aw, 8.4cm), column-gutter: gap, align: horizon,
    shown(step >= 2, input), shown(step >= 2, arrow), lifter,
    shown(step >= 3, arrow), shown(step >= 3, output),
  )
})

// A short gadget chain ending in ret, followed by the next gadget.
#let gadget-chain-diagram() = align(center, scale(127%, reflow: false, canvas({
  import draw: *
  let arrow = (mark: (end: "stealth", fill: rgb("#334155")), stroke: 1pt + rgb("#334155"))
  let chip(x0, x1, code) = {
    rect((x0, 1.85), (x1, 2.9), radius: 4pt, fill: rgb("#f1f5f9"), stroke: 0.9pt + rgb("#64748b"))
    content(((x0 + x1) / 2, 2.375), text(size: 15pt, raw(code)))
  }
  chip(0.3, 3.2, "pop rdi")
  chip(3.6, 6.5, "pop rsi")
  chip(6.9, 9.5, "ret")
  line((3.25, 2.375), (3.55, 2.375), ..arrow)
  line((6.55, 2.375), (6.85, 2.375), ..arrow)
  content((4.9, 3.18), text(size: 11.5pt, fill: luma(50%))[existing bytes in the binary], anchor: "south")
  line((0.3, 1.5), (9.5, 1.5), stroke: 1pt + rgb("#64748b"))
  line((0.3, 1.65), (0.3, 1.5), stroke: 1pt + rgb("#64748b"))
  line((9.5, 1.65), (9.5, 1.5), stroke: 1pt + rgb("#64748b"))
  content((4.9, 1.32), text(size: 12pt)[*One gadget:* instructions ending in a control transfer], anchor: "north")
  line((9.8, 2.375), (14.2, 2.375), ..arrow)
  content((12.0, 2.56), text(size: 12pt, style: "italic", fill: luma(45%))[address on stack], anchor: "south")
  rect((14.5, 1.85), (20.7, 2.9), radius: 4pt, fill: rgb("#fff7ed"), stroke: (paint: rgb("#fb923c"), thickness: 0.9pt, dash: "dashed"))
  content((17.6, 2.375), text(size: 14pt, fill: rgb("#7c2d12"))[next gadget])
  content((17.6, 1.45), text(size: 12pt, fill: luma(45%))[chained without injecting code], anchor: "north")
})))

// Threat model as three equal-height panels: given inputs, target
// assumptions, Sunacchi output; an out-of-scope banner underneath.
#let threat-model-diagram() = layout(size => {
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.15cm
  // the middle panel is wider so its rows stay on one line
  let pw = (size.width - 2 * aw - 4 * gap) / 3.3
  let pws = (pw, pw * 1.3, pw)
  let title(body, fill: rgb("#0f172a")) = text(size: 20pt, weight: "bold", fill: fill, body)
  let item(head, detail) = [
    #text(size: 18pt, weight: "bold")[#head] \
    #text(size: 16pt, fill: luma(40%))[#detail]
  ]
  let panels = (
    (
      fill: rgb("#fff7ed"),
      stroke: (paint: rgb("#fb923c"), thickness: 1pt, dash: "dashed"),
      body: [
        #title(fill: rgb("#9a3412"))[Given (out of scope)]
        #v(0.3em)
        #item[Memory-corruption bug][hijacks the instruction pointer]
        #v(0.3em)
        #item[Information leak][leaks stack, heap, libc addresses]
      ],
    ),
    (
      fill: rgb("#f8fafc"),
      stroke: 1pt + rgb("#cbd5e1"),
      body: [
        #title[Target binary]
        #v(0.3em)
        #grid(
          columns: (auto, 1fr), column-gutter: 0.5em, row-gutter: 0.8em,
          align: left + horizon,
          ..(
            ([DEP on], [reuse existing code]),
            ([PIE off], [fixed addresses]),
            ([No canaries], [no CFI, CET, PAC]),
            ([Readable], [attacker can read it]),
          ).map(((k, d)) => (text(size: 18pt, weight: "bold", k), text(size: 16pt, fill: luma(40%), d))).flatten()
        )
      ],
    ),
    (
      fill: rgb("#f8fafc"),
      stroke: 1pt + rgb("#cbd5e1"),
      body: [
        #title[Sunacchi]
        #v(0.3em)
        #text(size: 18pt)[Analyses the binary in isolation.]
        #v(0.3em)
        #align(center, box(fill: rgb("#0f172a"), radius: 4pt, inset: (x: 0.8em, y: 0.4em),
          text(size: 18pt, weight: "bold", fill: white)[gadgets + addresses]))
        #v(0.3em)
        #align(center, text(size: 16pt, fill: luma(40%))[same for local and remote attackers])
      ],
    ),
  )
  let panel(p, w, h) = block(width: w, height: h, radius: 6pt, inset: 0.6em,
    fill: p.fill, stroke: p.stroke, p.body)
  let h = panels.enumerate().map(((i, p)) => measure(panel(p, pws.at(i), auto)).height).fold(0pt, calc.max)
  let cells = ()
  for (i, p) in panels.enumerate() {
    if i > 0 { cells.push(align(center + horizon, arrow)) }
    cells.push(panel(p, pws.at(i), h))
  }
  grid(columns: (pws.at(0), aw, pws.at(1), aw, pws.at(2)), column-gutter: gap, ..cells)

  v(0.6em)
  block(width: 100%, radius: 5pt, inset: 0.5em, fill: rgb("#f8fafc"),
    stroke: (paint: rgb("#94a3b8"), thickness: 0.8pt, dash: "dashed"),
    align(center, text(size: 18pt)[
      *Also out of scope:* building the chain from the gadgets
    ]))
})

// Gadget finder interface: executable + config -> Ropper -> gadget list.
// `step` 1: input; 2: adds Ropper; 3: adds the output. Hidden parts are
// drawn transparent so nothing moves between steps.
#let gadget-finder-diagram(step: 3) = align(center, scale(120%, reflow: false, canvas({
  import draw: *
  let vis(c, on) = if on { c } else { c.transparentize(100%) }
  let arrow(on) = (mark: (end: "stealth", fill: vis(rgb("#334155"), on)), stroke: 1.1pt + vis(rgb("#334155"), on))
  let s2 = step >= 2
  let s3 = step >= 3

  // input
  rect((0.2, 1.7), (5.8, 3.9), radius: 5pt, fill: rgb("#e8eef9"), stroke: 1pt + rgb("#1e3a8a"))
  content((3.0, 3.18), text(size: 15pt, weight: "bold")[Executable + Config])
  content((3.0, 2.55), text(size: 12pt, fill: luma(45%))[target binary + parameters])

  line((6.0, 2.8), (7.3, 2.8), ..arrow(s2))

  // Ropper
  rect((7.5, 1.2), (13.9, 4.4), radius: 5pt, fill: vis(rgb("#0f172a"), s2), stroke: 1pt + vis(rgb("#0f172a"), s2))
  content((10.7, 3.1), text(size: 18pt, weight: "bold", fill: vis(white, s2))[Ropper])
  content((10.7, 2.5), text(size: 12pt, fill: vis(luma(85%), s2))[gadget finder])

  line((14.1, 2.8), (15.5, 2.8), ..arrow(s3))

  // output
  rect((15.7, 1.7), (22.6, 3.9), radius: 5pt, fill: vis(rgb("#f8fafc"), s3), stroke: 1pt + vis(rgb("#cbd5e1"), s3))
  content((16.05, 3.45), text(size: 12pt, weight: "bold", fill: vis(luma(40%), s3))[list of (address, assembly)], anchor: "west")
  content((16.05, 2.82), text(size: 12pt, fill: vis(black, s3), raw("0x401000  pop rdi; ret")), anchor: "west")
  content((16.05, 2.35), text(size: 12pt, fill: vis(black, s3), raw("0x401004  pop rsi; pop r15; ret")), anchor: "west")
})))

// Binary lifter overview as a four-stage pipeline of equal-height boxes.
// Stages whose index is in `hidden` keep their place but are not shown.
#let lifter-overview-diagram(hidden: ()) = layout(size => {
  let stages = (
    ("VEX IR", (box[Valgrind IR #cite("valgrind"),], box[used by angr #cite("angr")]), rgb("#f1f5f9"), rgb("#64748b")),
    ("SVEX IR", ("fewer statements,", "same information"), rgb("#e0f2fe"), rgb("#0284c7")),
    ("+ Flags", ("features VEX", "leaves implicit"), rgb("#f3e8ff"), rgb("#9333ea")),
    ("Optimizations", ("copy propagation", "temporary elimination", "dead-code elimination", "algebraic simplification"), rgb("#dcfce7"), rgb("#16a34a")),
  )
  let n = stages.len()
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.2cm
  // the Optimizations box is wider so its full names fit on one line each
  let weights = (0.95, 1.0, 0.85, 1.45)
  let unit = (size.width - (n - 1) * (aw + 2 * gap)) / weights.sum()
  let bws = weights.map(w => w * unit)
  // Titles sit at the top of every box, so they line up across the row;
  // the description is centred in the space below
  let stage((title, lines, fill, stroke-c), bw, h) = {
    let head = align(center, text(size: 22pt, weight: "bold")[#title])
    // a box with several items (Optimizations) gets a bulleted list,
    // left-aligned inside the centred box
    let desc = align(center + horizon, text(size: 18pt, fill: rgb("#334155"), if lines.len() > 2 {
      box(align(left, list(spacing: 0.35em, indent: 0pt, ..lines)))
    } else {
      lines.join(linebreak())
    }))
    block(
      width: bw, height: h, radius: 6pt, inset: 0.5em, fill: fill, stroke: 1pt + stroke-c,
      if h == auto { stack(spacing: 0.6em, head, desc) } else {
        grid(rows: (auto, 1fr), row-gutter: 0.6em, head, desc)
      },
    )
  }
  let h = calc.max(5cm, stages.enumerate().map(((i, st)) => measure(stage(st, bws.at(i), auto)).height).fold(0pt, calc.max))
  let cells = ()
  for (i, st) in stages.enumerate() {
    let show-it(x) = if i in hidden { hide(x) } else { x }
    if i > 0 { cells.push(show-it(align(center + horizon, arrow))) }
    cells.push(show-it(stage(st, bws.at(i), h)))
  }
  let cols = range(2 * n - 1).map(i => if calc.even(i) { bws.at(int(i / 2)) } else { aw })
  grid(columns: cols, column-gutter: gap, ..cells)
})

// Search engine filter: database -> include gate -> exclude gate -> matches,
// as equal-height boxes. Boxes whose index is in `hidden` keep their place
// but are not shown.
#let search-filter-diagram(hidden: ()) = layout(size => {
  let boxes = (
    ([Database $D$], [\[(address, assembly, SVEX)\]], rgb("#f8fafc"), rgb("#cbd5e1"), rgb("#0f172a"), rgb("#334155")),
    ([Include list $I$], [all must match], rgb("#ecfdf5"), rgb("#16a34a"), rgb("#166534"), rgb("#166534")),
    ([Exclude list $E$], [none may match], rgb("#fef2f2"), rgb("#dc2626"), rgb("#991b1b"), rgb("#991b1b")),
    ([$D'$], [matching gadgets], rgb("#0f172a"), rgb("#0f172a"), white, luma(85%)),
  )
  let n = boxes.len()
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.2cm
  // Each box gets the width its text needs on one line; what is left over
  // is shared equally, so the Database box is wider than D'
  let inset = 0.7em
  let natural((title, sub, ..rest)) = calc.max(
    measure(text(size: 22pt, weight: "bold", title)).width,
    measure(text(size: 16pt, sub)).width,
  ) + 2 * inset.to-absolute()
  let free = size.width - (n - 1) * (aw + 2 * gap)
  let nat = boxes.map(natural)
  let extra = (free - nat.sum()) / n
  let bws = nat.map(w => w + extra)
  // Titles sit at the top of every box, so they line up across the row;
  // the caption is centred in the space below
  let card((title, sub, fill, stroke-c, title-c, sub-c), bw, h) = {
    let head = align(center, text(size: 22pt, weight: "bold", fill: title-c, title))
    let desc = align(center + horizon, text(size: 16pt, fill: sub-c, sub))
    block(
      width: bw, height: h, radius: 6pt, inset: inset, fill: fill, stroke: 1pt + stroke-c,
      if h == auto { stack(spacing: 0.5em, head, desc) } else {
        grid(rows: (auto, 1fr), row-gutter: 0.5em, head, desc)
      },
    )
  }
  let h = calc.max(3.2cm, boxes.enumerate().map(((i, b)) => measure(card(b, bws.at(i), auto)).height).fold(0pt, calc.max))
  let cells = ()
  for (i, b) in boxes.enumerate() {
    let show-it(x) = if i in hidden { hide(x) } else { x }
    if i > 0 { cells.push(show-it(align(center + horizon, arrow))) }
    cells.push(show-it(card(b, bws.at(i), h)))
  }
  let cols = range(2 * n - 1).map(i => if calc.even(i) { bws.at(int(i / 2)) } else { aw })
  grid(columns: cols, column-gutter: gap, ..cells)
})

// Translate a query into SVEX, with visual annotations for casts.
// `step` 1: the query; 2: its SVEX form; 3: the zero-extension note (and its
// highlight); 4: the truncation note. Hidden parts are drawn transparent so
// nothing moves between steps.
#let query-svex-diagram(step: 4) = align(center, scale(110%, reflow: false, canvas({
  import draw: *
  let vis(c, on) = if on { c } else { c.transparentize(100%) }
  let arrow(on) = (mark: (end: "stealth", fill: vis(rgb("#334155"), on)), stroke: 1pt + vis(rgb("#334155"), on))
  let dotted(c, on) = (mark: (end: "stealth", fill: vis(c, on)), stroke: (paint: vis(c, on), thickness: 0.9pt, dash: "dotted"))
  let s2 = step >= 2
  let s3 = step >= 3
  let s4 = step >= 4
  let hl(c, on, code) = box(fill: vis(c, on), inset: (x: 1.5pt, y: 1pt), radius: 1pt, raw(code))

  // input query
  rect((5.0, 6.55), (17.5, 7.65), radius: 5pt, fill: rgb("#e8eef9"), stroke: 1pt + rgb("#1e3a8a"))
  content((11.25, 7.1), text(size: 16pt, raw("eax = eax + ebx")))
  content((11.25, 7.82), text(size: 14pt, fill: luma(45%))[query in the include list], anchor: "south")
  line((11.25, 6.45), (11.25, 5.98), ..arrow(s2))

  // SVEX expression with highlighted pieces
  rect((0.7, 4.85), (21.8, 5.95), radius: 5pt, fill: vis(rgb("#f8fafc"), s2), stroke: 1pt + vis(rgb("#cbd5e1"), s2))
  content((11.25, 5.4), text(size: 15.5pt, fill: vis(black, s2))[#raw("rax = ")#hl(rgb("#fde68a"), s3, "32Uto64")#raw("(Add32(")#hl(rgb("#bfdbfe"), s4, "64to32(rax)")#raw(",")#hl(rgb("#bfdbfe"), s4, "64to32(rbx)")#raw("))")])

  // annotation: 32-bit result zero-extended
  rect((0.7, 1.35), (10.9, 4.35), radius: 5pt, fill: vis(rgb("#fffbeb"), s3), stroke: 1pt + vis(rgb("#f59e0b"), s3))
  content((5.8, 2.85), box(width: 9.3cm, inset: 0pt, align(left)[
    #text(size: 14pt, fill: vis(black, s3))[
      #text(weight: "bold", fill: vis(rgb("#92400e"), s3))[32-bit result → zero-extended] \
      `32Uto64(...)` stores the result in the lower 32 bits of `rax`;
      the upper 32 bits become zero.
    ]
  ]))
  line((8.4, 4.38), (7.6, 4.85), ..dotted(rgb("#d97706"), s3))

  // annotation: operands use only lower 32 bits
  rect((11.6, 1.35), (21.8, 4.35), radius: 5pt, fill: vis(rgb("#eff6ff"), s4), stroke: 1pt + vis(rgb("#3b82f6"), s4))
  content((16.7, 2.85), box(width: 9.3cm, inset: 0pt, align(left)[
    #text(size: 14pt, fill: vis(black, s4))[
      #text(weight: "bold", fill: vis(rgb("#1e40af"), s4))[Only the lower 32 bits are used] \
      `64to32(rax)` and `64to32(rbx)` truncate both operands before
      the 32-bit addition.
    ]
  ]))
  line((14.3, 4.38), (15.1, 4.85), ..dotted(rgb("#2563eb"), s4))
})))

// Future work roadmap: three equal-height cards connected by arrows.
// Cards whose index is in `hidden` keep their place but are not shown,
// so the row can be revealed one card at a time.
#let future-work-diagram(hidden: ()) = layout(size => {
  let cards = (
    ("1", "Chain generation", ("SVEX model of syscall", "search across gadgets"), rgb("#eff6ff"), rgb("#3b82f6"), "under way"),
    ("2", "More architectures", ("Ropper + VEX are portable", "extend SVEX to RISC"), rgb("#f0fdf4"), rgb("#22c55e"), none),
    ("3", "From bug to exploit", ("bug-finding tools (e.g. AFL++)", "use Sunacchi's API to exploit", "programs directly"), rgb("#fff7ed"), rgb("#fb923c"), none),
  )
  let arrow = text(size: 24pt, fill: rgb("#334155"))[$arrow.r$]
  let aw = measure(arrow).width
  let gap = 0.25cm
  let cw = (size.width - 2 * aw - 4 * gap) / 3
  let card((num, title, lines, fill, stroke-c, badge), h) = block(
    width: cw, height: h, radius: 6pt, inset: 0.8em, fill: fill, stroke: 1pt + stroke-c,
    align(center)[
      #box(width: 1.6em, height: 1.6em, radius: 50%, fill: rgb("#0f172a"),
        align(center + horizon, text(size: 16pt, weight: "bold", fill: white, num)))
      #v(0.2em)
      #text(size: 20pt, weight: "bold")[#title]
      #v(0.2em)
      #text(size: 16pt, fill: rgb("#334155"), lines.join(linebreak()))
      #if badge != none {
        v(0.2em)
        box(fill: rgb("#fed7aa"), radius: 3pt, inset: (x: 0.4em, y: 0.2em),
          text(size: 14pt, weight: "bold", fill: rgb("#9a3412"), upper(badge)))
      }
    ],
  )
  let h = cards.map(c => measure(card(c, auto)).height).fold(0pt, calc.max)
  let cells = ()
  for (i, c) in cards.enumerate() {
    let show-it(x) = if i in hidden { hide(x) } else { x }
    if i > 0 { cells.push(show-it(align(center + horizon, arrow))) }
    cells.push(show-it(card(c, h)))
  }
  grid(columns: (cw, aw, cw, aw, cw), column-gutter: gap, ..cells)
})

// Flags from `calc`: the instruction feeds `calc`, which fans out to the
// four flags. Only the first `n-flags` flags are shown; `callout` shows the
// note on Add33. Hidden parts are drawn transparent so nothing moves.
#let calc-flags-diagram(base: true, calc-on: true, n-flags: 4, callout: true) = align(center, scale(115%, reflow: true, canvas({
  import draw: *
  let ink = rgb("#334155")
  let vis(c, on) = if on { c } else { c.transparentize(100%) }
  let arrow(on) = (mark: (end: "stealth", fill: vis(ink, on)), stroke: 1pt + vis(ink, on))
  let wire(on) = 1pt + vis(ink, on)

  // instruction and calc are aligned to the left edge so the full calc
  // expression fits, leaving room for the note on the right. The trunk
  // (at cx) stays well clear of the SF branch at 8.625, so the two lines
  // never nearly overlap.
  let bx0 = 0.2
  let bx1 = 14.6
  let cx = (bx0 + bx1) / 2
  rect((bx0, 5.7), (bx1, 6.8), radius: 5pt, fill: vis(rgb("#e8eef9"), base), stroke: 1pt + vis(rgb("#1e3a8a"), base))
  content((cx, 6.25), text(size: 18pt, fill: vis(black, base), raw("add dword ptr [rbp+0xf], esi")))
  line((cx, 5.65), (cx, 4.95), ..arrow(calc-on))

  // calc
  rect((bx0, 3.8), (bx1, 4.9), radius: 5pt, fill: vis(rgb("#0f172a"), calc-on), stroke: none)
  content((cx, 4.35), text(size: 18pt, fill: vis(white, calc-on), raw("calc = Add33([Add64(rbp,0xf)], esi)")))

  // flags
  let flags = (
    ("ZF", "low 32 bits = 0", rgb("#e0f2fe"), rgb("#0284c7")),
    ("SF", "bit 31 (sign)", rgb("#f3e8ff"), rgb("#9333ea")),
    ("OF", "signed overflow", rgb("#fee2e2"), rgb("#dc2626")),
    ("CFout", "bit 32 (carry)", rgb("#dcfce7"), rgb("#16a34a")),
  )
  line((cx, 3.8), (cx, 3.2), stroke: wire(n-flags > 0))
  for (i, (name, cap, fill, stroke-c)) in flags.enumerate() {
    let on = i < n-flags
    let xc = 2.875 + i * 5.75
    line((cx, 3.2), (xc, 3.2), stroke: wire(on))
    line((xc, 3.2), (xc, 2.4), ..arrow(on))
    rect((xc - 2.2, 1.3), (xc + 2.2, 2.35), radius: 5pt, fill: vis(fill, on), stroke: 1pt + vis(stroke-c, on))
    content((xc, 1.825), text(size: 20pt, weight: "bold", fill: vis(black, on), raw(name)))
    content((xc, 1.1), text(size: 16pt, fill: vis(rgb("#334155"), on), cap), anchor: "north")
  }

  // note on Add33, beside calc
  let dash(c) = (paint: vis(c, callout), thickness: 0.9pt, dash: "dashed")
  let nx0 = bx1 + 0.8
  line((bx1 + 0.05, 4.35), (nx0 - 0.05, 4.35), stroke: dash(rgb("#d97706")))
  rect((nx0, 3.6), (23.0, 5.1), radius: 5pt, fill: vis(rgb("#fffbeb"), callout), stroke: dash(rgb("#f59e0b")))
  content(((nx0 + 23.0) / 2, 4.35), text(size: 16pt, fill: vis(black, callout))[
    #text(size: 18pt, weight: "bold", fill: vis(rgb("#92400e"), callout), raw("Add33")): one bit wider \
    so bit 32 keeps the carry
  ])
})))

// Highlighted IR listing (used for the VEX IR examples)
#let ir-colors = (
  reg: rgb("#bbf7d0"),   // register read/write
  sp: rgb("#bfdbfe"),    // stack pointer arithmetic
  mem: rgb("#fed7aa"),   // memory access
  flow: rgb("#e9d5ff"),  // control flow
  abi: rgb("#e2e8f0"),   // ABI hint
)

// `lines` is an array of (text, kind) pairs; kind is `none` or a key of ir-colors
#let ir-block(lines) = info-box(
  text(size: 14pt, stack(
    spacing: 0pt,
    ..lines.map(((txt, kind)) => block(
      width: 100%,
      spacing: 0pt,
      fill: if kind == none { none } else { ir-colors.at(kind) },
      inset: (x: 0.3em, y: 0.15em),
      raw(if txt == "" { " " } else { txt }),
    )),
  )),
  100%,
  inset: 0.5em,
)

#let ir-legend = {
  let item(kind, label) = box(
    fill: ir-colors.at(kind),
    inset: (x: 0.4em, y: 0.2em),
    radius: 3pt,
    label,
  )
  set text(size: 14pt)
  item("reg", [register]); h(0.5em)
  item("sp", [stack pointer]); h(0.5em)
  item("mem", [memory]); h(0.5em)
  item("flow", [control flow]); h(0.5em)
  item("abi", [ABI hint])
}

// TITLE SLIDE
#title-slide[
  #align(left + horizon)[
    #text(font: "Crimson Text", size: 40pt, weight: "bold")[
      Sunacchi: A Code-Reuse Gadget Search Engine
    ]

    #text(size: 18pt, fill: gray)[National and Kapodistrian University of Athens]

    #line(length: 100%, stroke: 1pt + rgb("#cbd5e1"))

    #text(font: "Crimson Text", size: 27pt, weight: "medium")[Dimitris Skondras Mexis]
  ]
]

// Slide 1: Motivation -- Bugs Keep Growing
#slide[
  #slide-title[Motivation -- Bugs Keep Growing]
  #v(0.5em)
  // Boxes on the right whose index is in `hidden` keep their place but are
  // not shown, so they can appear one per subslide after the chart
  #let bugs-grid(hidden: ()) = {
    let boxes = (
      block(width: 100%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"), radius: 6pt, inset: 0.65em)[
        #text(size: 32pt, weight: "bold", fill: rgb("#c2410c"))[13×]
        #v(-0.1em)
        #text(size: 18pt)[more CVE records in 2026 than in 2016]
      ],
      block(width: 100%, fill: white, stroke: rgb("#cbd5e1"), radius: 6pt, inset: 0.65em)[
        #text(size: 18pt)[
          Agentic tools find bugs in *minutes*; engineers cannot check
          them by hand.
        ]
      ],
      block(width: 100%, fill: rgb("#fff7ed"), stroke: rgb("#fb923c"), radius: 6pt, inset: 0.65em)[
        #text(size: 18pt)[
          *Automating exploitation* is essential: it shows which bugs
          can really be exploited, and what that means for robustness.
        ]
      ],
    )
    grid(
      columns: (1.12fr, 0.88fr),
      column-gutter: 1em,
      align: left + horizon,
      [
        #cve-chart(w: 14.5, h: 5.4)
        #v(-0.1em)
        #text(size: 14pt, fill: luma(45%))[
          CVE records published per year (NVD #cite("nvd"); 2026 data through 18 October).
        ]
      ],
      stack(
        dir: ttb,
        spacing: 0.65em,
        ..boxes.enumerate().map(((i, b)) => if i in hidden { hide(b) } else { b }),
      ),
    )
  }
  // Subslide 1 is the chart alone; then one box per subslide
  #only(1)[#bugs-grid(hidden: (0, 1, 2))]
  #only(2)[#bugs-grid(hidden: (1, 2))]
  #only(3)[#bugs-grid(hidden: (2,))]
  #only("4-")[#bugs-grid()]

]

// Slide 2: Motivation -- Automating Security
#slide[
  #slide-title[Motivation -- Automating Security]
  #v(0.3em)
  #text(size: 18pt, fill: luma(35%))[
    Automating security tasks has been a research theme for years.
  ]
  #v(0.4em)
  // 1: intro line and empty timeline; 2-4: one milestone per click;
  // 5-6: one takeaway box per click; 7: the hand-off to Previous Work
  #only(1)[#automation-timeline(hidden: (0, 1, 2))]
  #only(2)[#automation-timeline(hidden: (1, 2))]
  #only(3)[#automation-timeline(hidden: (2,))]
  #only("4-")[#automation-timeline()]

  #v(0.6em)
  #let takeaway(body, fill, stroke-c) = block(
    width: 100%, height: 1.9cm, fill: fill, stroke: stroke-c, radius: 6pt, inset: 0.6em,
    align(center + horizon, text(size: 18pt, body)),
  )
  #grid(
    columns: (1fr, 1fr), column-gutter: 0.8em,
    uncover("5-", takeaway([More automation → *more secure systems*], rgb("#f8fafc"), rgb("#cbd5e1"))),
    uncover("6-", takeaway([Automated *offensive* work finds the worst bugs first, so they are fixed first], rgb("#fff7ed"), rgb("#fb923c"))),
  )

  #v(0.6em)
  #uncover("7-")[#align(center)[
    #text(size: 18pt)[
      Automating *code reuse* is one such effort, with a lot of prior work →
    ]
  ]]

  #todo[
    I would remove the animations here and show the whole slide at once: you
    don't want to spend too much time on it, and even if you miss something you
    can always come back to it.
  ]
]

// Slide 3: Motivation -- Previous Work
#slide[
  #slide-title[Motivation -- Previous Work]
  #v(0.3em)
  #text(size: 18pt, fill: luma(35%))[
    Exploit generation has been automated since 2008; Q (2011) took it towards code reuse.
  ]
  #v(0.4em)
  // 1: intro line and empty lanes; 2-4: APEG, AEG, Mayhem; 5: the fork and
  // Q; 6-8: MAJORCA, RiscyROP, ropbot; 9: the closing line
  #only(1)[#aeg-lane(n: 0, fork: false)]
  #only(2)[#aeg-lane(n: 1, fork: false)]
  #only(3)[#aeg-lane(n: 2, fork: false)]
  #only(4)[#aeg-lane(n: 3, fork: false)]
  #only("5-")[#aeg-lane()]
  #v(0.25em)
  #only("1-4")[#previous-work-timeline(hidden: (0, 1, 2, 3))]
  #only(5)[#previous-work-timeline(hidden: (1, 2, 3))]
  #only(6)[#previous-work-timeline(hidden: (2, 3))]
  #only(7)[#previous-work-timeline(hidden: (3,))]
  #only("8-")[#previous-work-timeline()]

  #uncover("9-")[#align(center)[
    #text(size: 18pt)[
      Each generation widened coverage; *ropbot* is today's state of the art.
    ]
  ]]

  #todo[
    same as the previous slide: I would remove the animations and show
    everything at once, so you can move through it quickly.
  ]

  #todo[
    you could also add Hovav Shacham's work, "The Geometry of Innocent Flesh on
    the Bone" (CCS 2007): some of the first work on ROP, and it predates
    everything on this slide. Add it to the references too.
  ]
]

// Slide 4: Motivation -- What These Tools Do
#slide[
  #slide-title[Motivation -- What These Tools Do]
  // Centred vertically; one box per click, then the closing line
  #v(1fr)
  #only(1)[#tools-pipeline(hidden: (1, 2, 3))]
  #only(2)[#tools-pipeline(hidden: (2, 3))]
  #only(3)[#tools-pipeline(hidden: (3,))]
  #only("4-")[#tools-pipeline()]
  #v(0.9em)
  #uncover("5-")[#align(center)[
    #text(size: 18pt)[
      These tools automate the last two steps: *find gadgets*, then *chain them*.
    ]
  ]]

  #todo[
    I would also remove the animation here and show the whole pipeline at once.
  ]
  #v(1fr)
]


// Review placeholder for an agenda slide before the background; hidden with the todos
#if show-todos {
  slide[
    #slide-title[New slide -- Agenda]
    #v(0.5em)
    #todo[
      perhaps add the agenda as a separate slide, as the transition to the
      background: "In the rest of the talk, I'll give a bit more on
      the fundamentals of ROP, then move on to the architecture and how
      Sunacchi works, experimental results, and end with future work."
    ]
  ]
}

// Slide 5: Motivation -- Limitations and Our Goal
#slide[
  #slide-title[Motivation -- Limitations and Our Goal]
  #v(0.2em)

  // The banner only (the dark background is clipped away), top right,
  // in the margin above the title bar
  #let banner-w = 6cm
  #place(top + right, dy: 3.0cm,
    box(width: banner-w, height: banner-w * 0.207, clip: true,
      move(dy: -banner-w * 0.0, image("how-did-we-get-here.png", width: banner-w))))

  #pause
  #pad(left: 0.5em)[
    However powerful these tools are, they have at least one of these issues:
  ]

  #v(0.3em)
  #let limit-card(title, detail) = block(
    width: 100%, height: 2.9cm,
    fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
    radius: 6pt, inset: 0.55em,
  )[
    #text(size: 18pt, weight: "bold")[#title]
    #v(0.1em)
    #text(size: 14pt)[#detail]
  ]
  #let limits = (
    ("Closed source", "cannot be inspected or extended"),
    ("UI / UX limits", "hard to fit into real workflows"),
    ("Gadgets left behind", "leaves available gadgets unchecked"),
    ("Missing features", "ignores flags and other assembly semantics"),
  )
  // Cards whose index is in `hidden` keep their place but are not shown
  #let limit-row(hidden: ()) = grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    column-gutter: 0.6em,
    ..limits.enumerate().map(((i, (t, d))) => {
      let c = limit-card(t, d)
      if i in hidden { hide(c) } else { c }
    }),
  )
  // Subslide 1 is the banner, 2 adds the intro line; then one card per
  // subslide, the orange box at 7 and the closing line at 8
  #only("1-2")[#limit-row(hidden: (0, 1, 2, 3))]
  #only(3)[#limit-row(hidden: (1, 2, 3))]
  #only(4)[#limit-row(hidden: (2, 3))]
  #only(5)[#limit-row(hidden: (3,))]
  #only("6-")[#limit-row()]

  #v(0.7em)
  #uncover("7-")[#block(
    width: 100%,
    fill: rgb("#fff7ed"),
    stroke: rgb("#fb923c"),
    radius: 6pt,
    inset: (x: 0.9em, y: 0.8em),
  )[
    #text(size: 18pt)[
      If a tool does not try to exploit *all the available gadgets and
      features*, an engineer cannot be sure whether their system is safe or not.
    ]
  ]]

  #v(0.6em)
  #uncover("8-")[#align(center)[
    // weight instead of *...*: the theme colours strong text, which is hard
    // to read on the dark box
    #box(fill: rgb("#0f172a"), inset: (x: 0.9em, y: 0.45em), radius: 4pt,
      text(size: 20pt, weight: "bold", fill: white)[Our goal: leave no gadget behind.])
  ]]

  #todo[
    I would keep this slide to the limitations and end on an open question:
    "can we do better?" (and then enters Sunacchi on the next slide).
  ]

  #todo[
    I would remove the "all the available gadgets" / "leave no gadget behind"
    sentences, since they imply completeness (the phrase is also on slides 6
    and 24). By the way, you will get the question "is Sunacchi sound or
    complete?", so be ready!
  ]

]

// Slide 6: Motivation -- Introducing Sunacchi
#slide[
  #slide-title[Motivation -- Introducing Sunacchi]
  #v(0.3em)
  #text(size: 18pt, fill: luma(35%))[
    An open-source, high-fidelity gadget detector you can query.
  ]
  #v(0.5em)
  // 1: tagline; 2-4: one answer per click (the last two limitations share
  // one answer); 5: the closing line
  #only(1)[#limits-to-answers(n: 0)]
  #only(2)[#limits-to-answers(n: 1)]
  #only(3)[#limits-to-answers(n: 2)]
  #only("4-")[#limits-to-answers()]

  #v(0.7em)
  #uncover("5-")[#align(center,
    box(fill: rgb("#0f172a"), inset: (x: 0.9em, y: 0.45em), radius: 4pt,
      text(size: 20pt, weight: "bold", fill: white)[Sunacchi: built to leave no gadget behind.]))]

  #todo[
    I would drop the animation here too and show everything at once.
  ]

  #todo[
    on the "Sunacchi: ..." punchline: why not use your thesis title? It may
    work well here.
  ]
]

// Slide 7: Background -- Gadgets and Code Reuse
#slide[
  #slide-title[Background -- Gadgets and Code Reuse]
  #v(0.3em)
  #gadget-chain-diagram()

  #pause
  #v(0.3em)
  // tighter paragraph spacing inside the boxes so the slide fits
  #set par(spacing: 0.85em)
  #box-row((
    ("ROP", [
      *Return*-oriented programming

      Gadgets end in `ret`; the stack supplies the next address.
    ]),
    ("JOP", [
      *Jump*-oriented programming

      Gadgets end in an indirect `jmp`; a dispatcher drives the chain.
    ]),
    ("COP", [
      *Call*-oriented programming

      Gadgets end in an indirect `call`, mimicking legitimate call sites.
    ]),
  ), gutter: 10pt)

  #pause
  #v(0.3em)
  #align(center)[
    #text(size: 18pt)[
      *Sunacchi* automates finding gadgets and searching them by meaning.
    ]
  ]
]


// Slide 8: Threat Model
#slide[
  #slide-title[Threat Model]
  #v(0.3em)
  #pad(left: 0.3em)[
    #text(size: 18pt, fill: luma(35%))[
      Sunacchi analyses a binary in isolation and reports what an attacker
      could build from its code.
    ]
  ]
  #v(0.3em)
  #threat-model-diagram()
]

// Slide 9: Architecture -- From Binary to Results
#slide[
  #slide-title[Architecture -- From Binary to Results]
  #v(0.8em)
  #align(center)[
    #scale(150%, reflow: true)[
    #canvas({
      import draw: *
      let arrow = (mark: (end: "stealth", fill: black), stroke: 1pt)
      // the database: what the lifter writes and the search engine reads
      let db-box = box(
        width: 4.7cm, height: 1.2cm, radius: 2pt, fill: rgb("#e0f2fe"),
        stroke: 0.8pt + rgb("#0284c7"),
        align(center + horizon, text(size: 10pt)[
          #text(weight: "bold")[database] \
          \[(address, assembly, SVEX)\]
        ]),
      )

      // shell background; draw it first so it sits behind the nodes
      rect((-1.4, -3.9), (14.2, -2.1), radius: 4pt, name: "shell",
      fill: luma(97%), stroke: (paint: luma(55%), dash: "dotted"))
      content((rel: (0.1, -0.1), to: "shell.north-west"), anchor: "north-west",
      text(size: 10pt, style: "italic", fill: luma(40%))[shell])

      // top row: binary -> finder -> lifter -> database
      content((0, 1.75), data-box[executable \ + config], name: "exin")
      content((0, 0), stage-box[Gadget Finder], name: "finder")
      content((6.6, 0), stage-box[Binary Lifter], name: "lifter")
      content((11.85, 0), db-box, name: "db")
      line("exin.south", "finder.north", ..arrow)
      line("finder.east", "lifter.west", ..arrow)
      content(("finder.east", 50%, "lifter.west"), io[list of gadgets \ \[(address, assembly)\]],
      anchor: "south", padding: 3pt)
      line("lifter.east", "db.west", ..arrow)
      content(("lifter.east", 50%, "db.west"), io[writes], anchor: "south", padding: 3pt)

      // bottom row (inside the shell)
      content((0, -3.2), data-box[include list \ exclude list], name: "lists")
      content((6.6, -3.2), stage-box[Search Engine], name: "engine")
      content((11.85, -3.2), data-box[results], name: "res")

      // lifter spawns the shell; the engine reads the database
      line("lifter.south", (6.6, -2.3), ..arrow)
      content((6.6, -1.43), io[spawns], anchor: "east", padding: 4pt)
      line("db.south", "engine.north-east", ..arrow)
      // right of the diagonal arrow, clear of the line
      content((10.6, -1.45), io[reads], anchor: "west", padding: 4pt)

      // user commands
      content((0, -1.45), io[user commands], name: "cmds")
      line("cmds.south", "lists.north", ..arrow)

      line("lists.east", "engine.west", ..arrow)
      content(("lists.east", 50%, "engine.west"), io[include \ + exclude],
      anchor: "south", padding: 3pt)
      line("engine.east", "res.west", ..arrow)
      // below the arrow, so the "reads" arrow from the database stays clear
      content(("engine.east", 50%, "res.west"), io[matching \ gadgets],
      anchor: "north", padding: 3pt)

      // feedback loop
      bezier("res.south", "lists.south", (11.85, -4.75), (0, -4.75), ..arrow)
      content((5.9, -4.55), io[further commands], anchor: "north", padding: 3pt)
    })
    ]
  ]
]

// Slide 10: Gadget Finder -- Ropper
#slide[
  #slide-title[Gadget Finder -- Ropper]
  #v(0.55em)
  // 1-3: input, Ropper, output; 4: the Ropper box; 5: the gadget-types card
  #only(1)[#gadget-finder-diagram(step: 1)]
  #only(2)[#gadget-finder-diagram(step: 2)]
  #only("3-")[#gadget-finder-diagram()]

  #v(0.55em)
  #uncover("4-")[#align(center)[
    #block(width: 86%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"), radius: 6pt, inset: 0.6em)[
      #text(size: 18pt)[
        Ropper #cite("ropper") already supports the relevant architectures and is not a
        bottleneck, so we leave it unchanged.
      ]
    ]
  ]]

  // How we configure Ropper
  #v(0.7em)
  #let config-card(big, caption) = block(
    width: 100%, fill: rgb("#fff7ed"), stroke: rgb("#fb923c"), radius: 6pt, inset: 0.6em,
    align(center)[
      #text(size: 24pt, weight: "bold", fill: rgb("#c2410c"), big) \
      #text(size: 16pt, fill: rgb("#7c2d12"), caption)
    ],
  )
  #uncover("5-")[#align(center, block(width: 43%,
    config-card[ROP · JOP · COP][all gadget types]))]
]

// Slide 11: Binary Lifter -- Interface
#slide[
  #slide-title[Binary Lifter -- Interface]
  // 1: the lifter; 2: its input; 3: its output; 4: what SVEX is
  #v(1fr)
  #only(1)[#lifter-interface(step: 1)]
  #only(2)[#lifter-interface(step: 2)]
  #only("3-")[#lifter-interface()]
  #v(1em)
  #uncover("4-")[
    #pad(x: 0.5em, text(size: 18pt)[
      *SVEX* (Simplified VEX): a short list of statements saying what a gadget
      does to registers, memory, flags and the instruction pointer.
    ])
  ]
  #v(1fr)
]

// Slide 12: Binary Lifter -- Inside
#slide[
  #slide-title[Binary Lifter -- Inside]
  #v(1fr)
  // what goes in and what comes out, as on the previous slide
  #grid(columns: (1fr, 1fr),
    text(size: 16pt, fill: luma(35%))[*in:* gadget (address + bytes) $arrow.b$],
    align(right, text(size: 16pt, fill: luma(35%))[$arrow.b$ *out:* SVEX]),
  )
  #v(0.3em)
  // the four stages inside the lifter, one per click
  #block(width: 100%, radius: 8pt, inset: (x: 0.3em, top: 1.6em, bottom: 0.6em),
    stroke: (paint: rgb("#0f172a"), thickness: 1.2pt, dash: "dashed"), {
    place(top + left, dy: -1.25em, text(size: 16pt, weight: "bold")[Binary Lifter])
    only(1, lifter-overview-diagram(hidden: (1, 2, 3)))
    only(2, lifter-overview-diagram(hidden: (2, 3)))
    only(3, lifter-overview-diagram(hidden: (3,)))
    only("4-", lifter-overview-diagram())
  })
  #v(0.8em)
  #uncover("5-")[#align(center, text(size: 18pt)[
    Next: each stage, on the same example.
  ])]
  #v(1fr)
]

// Slide 13: Binary Lifter -- A VEX IR Example
#slide[
  #slide-title[Binary Lifter -- A VEX IR Example]
  #v(0.2em)
  #pad(left: 0.5em)[
    #only("1-")[
      VEX is a powerful IR, already used by tools like ropbot #cite("ropbot") — but not
      suitable for gadget analysis.
    ]

    #only("2-")[
      Example: `push rax; pop rbx; ret`. Its VEX IR:
    ]
  ]

  #v(0.1em)
  #pad(left: 0.5em)[
    #only(3)[
      *push rax:* reads `rax`, decrements `rsp` by 8, stores `rax` at the new `rsp`.
      #v(0.2em)
      #ir-block((
        ("IRSB {", none),
        ("   t0:Ity_I64 t1:Ity_I64 t2:Ity_I64 t3:Ity_I64", none),
        ("   00 | ------ IMark(0x401000, 1, 0) ------", none),
        ("   01 | t0 = GET:I64(rax)", "reg"),
        ("   02 | t3 = GET:I64(rsp)", "sp"),
        ("   03 | t2 = Sub64(t3,0x0000000000000008)", "sp"),
        ("   04 | PUT(rsp) = t2", "sp"),
        ("   05 | STle(t2) = t0", "mem"),
        ("   NEXT: PUT(rip) = 0x0000000000401001; Ijk_Boring", "flow"),
        ("}", none),
      ))
    ]

    #only(4)[
      *pop rbx:* loads a value from `rsp`, increments `rsp` by 8, writes the value to `rbx`.
      #v(0.2em)
      #ir-block((
        ("IRSB {", none),
        ("   t0:Ity_I64 t1:Ity_I64 t2:Ity_I64", none),
        ("   00 | ------ IMark(0x401001, 1, 0) ------", none),
        ("   01 | t1 = GET:I64(rsp)", "sp"),
        ("   02 | t0 = LDle:I64(t1)", "mem"),
        ("   03 | t2 = Add64(t1,0x0000000000000008)", "sp"),
        ("   04 | PUT(rsp) = t2", "sp"),
        ("   05 | PUT(rbx) = t0", "reg"),
        ("   NEXT: PUT(rip) = 0x0000000000401002; Ijk_Boring", "flow"),
        ("}", none),
      ))
    ]

    #only(5)[
      *ret:* loads the return address from `rsp`, increments `rsp` by 8, jumps to the address.
      #v(0.2em)
      #ir-block((
        ("IRSB {", none),
        ("   t0:Ity_I64 t1:Ity_I64 t2:Ity_I64 t3:Ity_I64", none),
        ("   00 | ------ IMark(0x401002, 1, 0) ------", none),
        ("   01 | t0 = GET:I64(rsp)", "sp"),
        ("   02 | t1 = LDle:I64(t0)", "mem"),
        ("   03 | t2 = Add64(t0,0x0000000000000008)", "sp"),
        ("   04 | PUT(rsp) = t2", "sp"),
        ("   05 | t3 = Sub64(t2,0x0000000000000080)", "abi"),
        ("   06 | ====== AbiHint(0xt3, 128, t1) ======", "abi"),
        ("   NEXT: PUT(rip) = t1; Ijk_Ret", "flow"),
        ("}", none),
      ))
    ]

    #only("3-")[
      #v(0.3em)
      #ir-legend
    ]
  ]
]

// Slide 14: Binary Lifter -- From Assembly to Meaning
#slide[
  #slide-title[Binary Lifter -- From Assembly to Meaning]
  #v(0.2em)

  #pad(left: 0.5em)[
    The same gadget, `push rax; pop rbx; ret`, before and after the
    optimizations:
  ]

  #pause
  #v(0.4em)
  #pad(x: 0.5em)[
    #let arrow = text(size: 20pt)[$arrow.r.long$]
    #let items = (
      ("Unoptimized SVEX", text(size: 14pt, svex("tmp0 = rax
tmp1 = rsp
rsp = Sub64(tmp1,0x8)
[rsp] = tmp0
tmp0 = rsp
rbx = [tmp0]
rsp = Add64(tmp0,0x8)
tmp0 = rsp
rip = [tmp0]
rsp = Add64(tmp0,0x8)"))),
      ("Optimized SVEX", text(size: 14pt, svex("[Sub64(rsp,0x8)] = rax
rbx = rax
rip = [rsp]
rsp = Add64(rsp,0x8)"))),
    )
    // Subslide 1 is the intro (before `#pause`), so the boxes start at 2
    #only(2)[#box-row(items, arrow: arrow, hidden: (1,), gutter: 10pt)]
    #only("3-")[#box-row(items, arrow: arrow, gutter: 10pt)]
  ]

  #v(0.4em)
  #uncover("3-")[
    #pad(left: 0.5em)[
      Ten statements become four, and the meaning is visible: `rbx` gets `rax`,
      `rax` is left just below the stack pointer, and the gadget returns.
    ]
  ]
]

// Slide 15: Binary Lifter -- calc for Flags
#slide[
  #slide-title[Binary Lifter -- `calc` for Flags]
  #v(0.3em)
  #pad(left: 0.5em)[
    SVEX makes EFLAGS explicit: VEX only stores what is needed for the
    flags, and SVEX computes each flag from `calc`.
  ]

  #v(1fr)
  // Subslide 1: intro line only; 2: instruction; 3: calc; 4-7: one flag
  // per click; 8: the Add33 note
  #only(1)[#calc-flags-diagram(base: false, calc-on: false, n-flags: 0, callout: false)]
  #only(2)[#calc-flags-diagram(calc-on: false, n-flags: 0, callout: false)]
  #only(3)[#calc-flags-diagram(n-flags: 0, callout: false)]
  #only(4)[#calc-flags-diagram(n-flags: 1, callout: false)]
  #only(5)[#calc-flags-diagram(n-flags: 2, callout: false)]
  #only(6)[#calc-flags-diagram(n-flags: 3, callout: false)]
  #only(7)[#calc-flags-diagram(n-flags: 4, callout: false)]
  #only("8-")[#calc-flags-diagram()]
  #v(1fr)
]

// Helper: grey code box
#let code-box(code, size: 14pt, numbered: false) = block(
  width: 100%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
  radius: 6pt, inset: 0.5em,
  text(size: size, if numbered { svex(code) } else { raw(block: true, code) }),
)

// Slide 16: Search Engine -- Include and Exclude Lists
#slide[
  #slide-title[Search Engine -- Include and Exclude Lists]
  // Centred vertically; one box per subslide, then the formula
  #v(1fr)
  #only(1)[#search-filter-diagram(hidden: (1, 2, 3))]
  #only(2)[#search-filter-diagram(hidden: (2, 3))]
  #only(3)[#search-filter-diagram(hidden: (3,))]
  #only("4-")[#search-filter-diagram()]

  #v(1.0em)
  #uncover("5-")[#align(center)[
    #block(width: 100%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"), radius: 6pt, inset: 0.55em)[
      #text(size: 18pt)[
        $ D' = R(I, E) = { g in D | (forall i in I : "match"(g, i)) and (forall e in E : not "match"(g, e)) } $
      ]
    ]
  ]]

  // The shell commands that build the lists and run the search
  #v(0.7em)
  #uncover("6-")[#align(center)[
    #let cmd(c) = text(size: 15pt, fill: rgb("#1e3a8a"), raw(c))
    #block(width: 100%, inset: (x: 0.1em), grid(
      columns: (auto, 1fr, auto, 1fr),
      column-gutter: 1.1em, row-gutter: 6pt, align: (right, left, right, left),
      stroke: none, inset: 0pt,
      cmd("i q"), text(size: 15pt)[add $q$ to the include list],
      cmd("r"), text(size: 15pt)[run the search],
      cmd("e q"), text(size: 15pt)[add $q$ to the exclude list],
      cmd("ls"), text(size: 15pt)[show both lists],
      cmd("R"), text(size: 15pt)[reset both lists],
      cmd("show"), text(size: 15pt)[print the SVEX of each result],
    ))
  ]]
  #v(1fr)
]

// Slide 17: Search Engine -- From Queries to SVEX
#slide[
  #slide-title[Search Engine -- From Queries to SVEX]
  #v(0.45em)
  // 1: query; 2: SVEX; 3: zero-extension note; 4: truncation note;
  // 5: closing line
  #only(1)[#query-svex-diagram(step: 1)]
  #only(2)[#query-svex-diagram(step: 2)]
  #only(3)[#query-svex-diagram(step: 3)]
  #only("4-")[#query-svex-diagram()]

  #v(0.55em)
  #uncover("5-")[#align(center)[
    #text(size: 18pt)[
      Search is a linear scan over the database — the real edge case is
      *equivalent instructions*.
    ]
  ]]
]

// Slide 18: Search Engine -- Equivalent Instructions
#slide[
  #slide-title[Search Engine -- Equivalent Instructions]
  #v(0.15em)

  #pad(left: 0.3em)[
    #text(size: 18pt)[
      Goal: flip the `is_admin` byte. `rax` points `0x77` bytes after it, and `cl = 1`.
    ]
  ]

  #v(0.25em)
  #align(center)[
    #block(width: 78%, fill: rgb("#e8eef9"), stroke: rgb("#1e3a8a"), radius: 5pt, inset: 0.4em)[
      #text(size: 18pt)[
        #text(weight: "bold", fill: rgb("#1e3a8a"))[query typed:] #h(0.5em)
        #raw("i [rax - 0x77] = [rax - 0x77] + cl")
      ]
    ]
  ]

  // Order: query, then no result, then how the gadget is stored, then the fix
  #pause
  #align(center)[#text(size: 14pt, fill: rgb("#334155"))[$arrow.b$]]
  #v(0.15em)
  #align(center)[
    #block(width: 90%, fill: rgb("#fef2f2"), stroke: rgb("#dc2626"), radius: 5pt, inset: 0.4em)[
      #text(size: 18pt)[
        *No result* — yet Ropper finds `add byte ptr [rax - 0x77], cl; ret`.
      ]
    ]
  ]

  #pause
  #v(0.3em)
  #align(center)[
    #block(width: 97%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"), radius: 5pt, inset: 0.35em)[
      #text(size: 16pt)[
        #text(weight: "bold", fill: luma(40%))[stored in the db:] #h(0.4em)
        #raw("[Add64(rax,0xffffffffffffff89)] = Add8([Add64(rax,0xffffffffffffff89)],64to8(rcx))")
      ]
    ]
  ]

  #pause
  #v(0.3em)
  #align(center)[
    #block(width: 94%, fill: rgb("#fff7ed"), stroke: rgb("#fb923c"), radius: 5pt, inset: 0.45em)[
      #text(size: 18pt)[
        VEX wrote `rax - 0x77` as `rax + 0xffffffffffffff89` (mod $2^64$). \
        *Fix:* also try equivalent forms of every statement in the lists.
      ]
    ]
  ]
]

// Slide 19: Search Engine -- Equivalence Rules
#slide[
  #slide-title[Search Engine -- Equivalence Rules]
  #v(0.2em)

  #pad(left: 0.5em)[
    The Search Engine applies these rules before matching a statement:
  ]

  #v(0.2em)
  // 1: the rules; 2: the is_admin query from the previous slide again, now
  // with a result, and the two rules that made it match highlighted
  #let rules-table(hl: false) = pad(x: 0.5em)[
    #set text(size: 18pt)
    #table(
      columns: (0.30fr, 0.70fr),
      inset: (x: 0.45em, y: 7pt),
      stroke: 0.7pt + black,
      align: left + horizon,
      fill: (_, y) => if hl and y in (3, 5) { rgb("#ffedd5") },
      table.header([*Case*], [*Equivalent*]),
      [Commutativity of addition],
      [$mono("Add")_n (a, b) <=> mono("Add")_n (b, a)$],
      [Addition with a constant],
      [$mono("Add")_n (a, k) <=> mono("Sub")_n (a, 2^n - k)$],
      [Subtraction with a constant],
      [$mono("Sub")_n (a, k) <=> mono("Add")_n (a, 2^n - k)$],
      [Nested sub-expressions],
      [the same rewrites apply to each argument of any other operator
       (casts, bitwise operators, ...) independently],
      [Memory operands],
      [$mono("[") a mono("]") <=> mono("[") a' mono("]")$ for any equivalent address $a'$],
    )
  ]
  #only(1)[#rules-table()]
  #only("2-")[#rules-table(hl: true)]

  #v(0.3em)
  #uncover("2-")[#align(center)[
    #block(width: 94%, fill: rgb("#dcfce7"), stroke: rgb("#16a34a"), radius: 5pt, inset: 0.45em)[
      #set text(size: 18pt)
      #text(weight: "bold", fill: rgb("#166534"))[Same query, with the rules:] #h(0.4em)
      #raw("i [rax - 0x77] = [rax - 0x77] + cl") $arrow.r$ *1 result* \
      #raw("0x0136d8 add byte ptr [rax - 0x77], cl; ret")
    ]
  ]]
]

// Helper: simple bar chart drawn with CeTZ.
// `data` is an array of (label, value, value-text, colour); w and h are in cm.
#let bar-chart(data, ymax, w: 10, h: 5, label-size: 14pt) = canvas({
  import draw: *
  let n = data.len()
  let slot = w / n
  let bw = slot * 0.6
  line((0, 0), (w, 0), stroke: 0.8pt)
  line((0, 0), (0, h), stroke: 0.8pt)
  for (i, (name, v, txt, col)) in data.enumerate() {
    let x = i * slot + (slot - bw) / 2
    let y = v / ymax * h
    rect((x, 0), (x + bw, y), fill: col, stroke: none)
    content((x + bw / 2, y), text(size: label-size, weight: "bold", txt),
      anchor: "south", padding: 2pt)
    // labels wrap within their slot, so long names fit
    content((x + bw / 2, 0), box(width: slot * 0.95cm, align(center, text(size: label-size, name))),
      anchor: "north", padding: 3pt)
  }
})

// Slide 20: Evaluation -- Dataset and Research Questions
#slide[
  #slide-title[Evaluation -- Dataset and Research Questions]
  #v(0.2em)

  #pad(left: 0.5em)[
    We use the dataset published by the ropbot team #cite("ropbot"): *971* x86-64 executables,
    each no larger than 5 MB. Our evaluation is organized around three
    research questions:

    #v(0.4em)
    #pad(left: 0.5em)[
      #pause
      - *RQ1:* How many gadgets does Sunacchi find?
      #pause
      - *RQ2:* How does Sunacchi compare to ropbot?
      #pause
      - *RQ3:* How important are Sunacchi's optimizations?
    ]
  ]

  #todo[
    performance may be a good addition to the research questions: how quick is
    the indexing, and how quick are the queries?
  ]
]

// Slide 21: Evaluation -- RQ1: How Many Gadgets?
#slide[
  #slide-title[Evaluation -- RQ1: How Many Gadgets?]
  #v(0.2em)

  #pad(left: 0.5em)[
    We run Ropper #cite("ropper") with all gadget types (ROP, JOP and COP). It reports
    *1,960,511* gadgets across the 971 binaries:
  ]

  #v(0.4em)
  #pad(x: 0.5em)[
    #let stat-box(big, caption) = block(
      width: 100%, height: 100%,
      fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
      radius: 6pt, inset: 1em,
      align(center + horizon)[
        #text(size: 40pt, weight: "bold")[#big] \
        #caption
      ],
    )
    #grid(
      columns: (1fr, 1fr),
      rows: 4cm,
      column-gutter: 1em,
      stat-box[100%][of the gadgets are lifted; none are discarded],
      stat-box[7.50][SVEX statements per gadget on average],
    )
  ]

  #v(0.4em)
  Such a small number of statements means the Search Engine does not spend
  much time on gadgets that do not match.

  #todo[
    "does not spend much time": you never give any numbers on Sunacchi's
    performance. How quick is the indexing, and then how quick are the queries?
  ]
]

// Slide 22: Evaluation -- RQ2: Comparison to ropbot
#slide[
  #slide-title[Evaluation -- RQ2: Comparison to ropbot]
  #v(0.2em)

  #align(center)[
    #bar-chart((
      ("ropbot", 325706, "325,706", rgb("#1e3a8a")),
      ("Sunacchi", 1960511, "1,960,511", rgb("#f97316")),
    ), 2200000, w: 9, h: 4.5)
    #v(0.2em)
    #text(size: 14pt)[Gadgets lifted across 971 binaries]

    #v(0.6em)
    #set text(size: 18pt)
    Sunacchi lifts *502% more* gadgets than ropbot #cite("ropbot"), whose released
    implementation filters out some gadget forms by default, such as
    conditional branches.

    For example, in `pop rdi; test rax, rax; je 0x6; ret` the `je` jumps to the
    `ret` anyway, so SVEX sees `pop rdi; ret` and keeps it. Semantic analysis
    recovers gadgets that opcode-level filtering discards.
  ]
]

// Slide 23: Evaluation -- RQ3: Ablation Study
#slide[
  #slide-title[Evaluation -- RQ3: Ablation Study]
  #v(0.2em)

  #align(center)[
    #bar-chart((
      ("Unoptimized", 16.20, "16.20", luma(60%)),
      ("Algebraic Simplification", 16.20, "16.20", luma(60%)),
      ("Dead-Code Elimination", 11.60, "11.60", luma(60%)),
      ("Copy Propagation", 9.86, "9.86", luma(60%)),
      ("Full Pipeline", 7.50, "7.50", rgb("#f97316")),
    ), 18.5, w: 20, h: 3.9)
    #v(0.2em)
    #text(size: 14pt)[Mean SVEX statements per gadget]

    #v(0.6em)
    #set text(size: 18pt)
    The full pipeline reduces 16.20 to 7.50 statements (*−53.7%*). Alone,
    *copy propagation* removes 39% and *dead-code elimination* 28%; together
    they remove 53.6%. *Algebraic simplification* alone removes 0%: copy
    propagation and dead-code elimination together expose the patterns it
    simplifies, and it then removes the last few statements.
  ]

  #todo[
    algebraic simplifications probably shrink the expressions in your SVEX, but
    they get no credit for it here. This is probably an experiment we have to
    improve upon: perhaps report the "program size" of each SVEX program, since
    that includes both statements and expressions?
  ]
]

// Live demo (after slide 23, no page number)
#focus-slide(background: rgb("#0f172a"))[
  #set text(fill: white)
  #text(size: 42pt, weight: "bold")[
    LIVE DEMO!
  ]

  #todo[
    demo suggestion: give Sunacchi a skill, then ask an AI agent in plain
    English for "a gadget that sets rdi from the stack and nothing else", and
    let it write the Sunacchi query and find the gadget.
  ]
]

// Slide 24: Conclusion -- Contributions and Limitations
#slide[
  #slide-title[Conclusion -- Contributions and Limitations]
  #v(0.3em)

  #pad(left: 0.3em)[
    #text(size: 18pt, fill: luma(35%))[
      Sunacchi searches x86 instruction sequences by what they do, not by their syntax.
    ]
  ]

  #v(0.6em)
  // `goal`: the promise from "Introducing Sunacchi" this card delivers,
  // shown as a green tag next to the label
  #let goal-tag(g) = box(
    fill: rgb("#dcfce7"), stroke: 0.6pt + rgb("#16a34a"), radius: 3pt,
    inset: (x: 0.3em, y: 0.12em), baseline: 0.15em,
    text(size: 14pt, weight: "bold", fill: rgb("#166534"))[✓ #g],
  )
  #let point-card(label, detail, fill, stroke-c, goal: none) = block(
    width: 100%,
    fill: fill,
    stroke: 0.9pt + stroke-c,
    radius: 5pt,
    inset: (x: 0.6em, y: 0.3em),
  )[
    #text(size: 18pt, weight: "bold")[#label]#if goal != none [ #h(1fr) #goal-tag(goal)] \
    #text(size: 15pt, fill: rgb("#334155"))[#detail]
  ]
  // each contribution with the goal it proves (none: no tag)
  #let contrib = (
    ("SVEX", "gadget IR for registers, memory, flags and rip", "High fidelity"),
    ("Semantic search", "describe a gadget by meaning, match up to equivalence", "Queryable"),
    ("Coverage", "lifts 100% of Ropper's gadgets, 502% more than ropbot", "No gadget left behind"),
    ("Open source", "the whole pipeline can be inspected and extended", "Open source"),
  )
  #let limits = (
    ("No chains yet", "finds gadgets, but does not assemble them"),
    ("x86-64 only", "other architectures still to come"),
    ("No syscall model", "and no finished payload"),
    ("Deliberately minimal", "algebraic simplification, query language and database"),
  )
  // Only the first `nc` contributions and `nl` limitations are shown; a
  // column heading appears with its first card. Hidden parts keep their
  // place, so nothing moves.
  #let columns-view(nc, nl) = {
    let shown(on, x) = if on { x } else { hide(x) }
    grid(
      columns: (1fr, 1fr),
      column-gutter: 1em,
      align: top,
      [
        #stack(dir: ttb, spacing: 0.35em,
          pad(bottom: 0.3em, shown(nc > 0, text(size: 20pt, weight: "bold", fill: rgb("#1e40af"))[Contributions])), ..contrib.enumerate().map(((i, (t, d, g))) =>
          shown(i < nc, point-card(t, d, rgb("#f0f9ff"), rgb("#bae6fd"), goal: g))))
      ],
      [
        #stack(dir: ttb, spacing: 0.35em,
          pad(bottom: 0.3em, shown(nl > 0, text(size: 20pt, weight: "bold", fill: rgb("#9a3412"))[Limitations])), ..limits.enumerate().map(((i, (t, d))) =>
          shown(i < nl, point-card(t, d, rgb("#fff7ed"), rgb("#fed7aa")))))
      ],
    )
  }
  // 1: intro line; 2-5: one contribution per click; 6-9: one limitation
  // per click
  #only(1)[#columns-view(0, 0)]
  #only(2)[#columns-view(1, 0)]
  #only(3)[#columns-view(2, 0)]
  #only(4)[#columns-view(3, 0)]
  #only(5)[#columns-view(4, 0)]
  #only(6)[#columns-view(4, 1)]
  #only(7)[#columns-view(4, 2)]
  #only(8)[#columns-view(4, 3)]
  #only("9-")[#columns-view(4, 4)]

  #todo[
    I would repeat your thesis title at the top here, in place of the current
    line (I would avoid the "by what they do").
  ]
]

// Slide 25: Conclusion -- Future Work
#slide[
  #slide-title[Conclusion -- Future Work]
  // The row is centred vertically; one card appears per subslide
  #v(1fr)
  #only(1)[#future-work-diagram(hidden: (1, 2))]
  #only(2)[#future-work-diagram(hidden: (2,))]
  #only("3-")[#future-work-diagram()]
  #v(1fr)
]

// References (no number in the slide comments: it is a backup slide)
#slide[
  #slide-title[References]
  #v(0.3em)
  #set text(size: 14pt)
  #set par(spacing: 0.45em)
  #columns(2, gutter: 1em)[
    #for (i, (_, body)) in references.enumerate() {
      grid(columns: (2.3em, 1fr), [\[#(i + 1)\]], body)
    }
  ]
]

// Thank you slide
#focus-slide(background: white)[
  #set text(fill: black)
  #text(size: 42pt, weight: "bold")[
    Thank you! \
    Questions?
  ]

  // The banner only (the blurred background is clipped away), top right
  #let banner-w = 9cm
  #place(top + right, dx: -0.4cm, dy: 1.0cm,
    box(width: banner-w, height: banner-w * 0.2021, clip: true,
      move(dy: -banner-w * 0., image("the-end.jpg", width: banner-w))))
]
