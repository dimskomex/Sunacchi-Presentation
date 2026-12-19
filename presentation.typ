#import "@preview/touying:0.7.0": *
#import "@preview/cetz:0.4.2": canvas, draw
#import themes.simple: *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  header: none,
  footer-progress: false,
  footer-right: none,
  slide-counter: none,
  footer: (self) => {
    block(
      width: 100%,
      fill: rgb("#0f172a"),
      inset: (x: 1em, y: 0.5em),
    )[
      #set text(font: "Lato", size: 12pt, fill: white)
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

// Corrected slide-title function
#let slide-title(title) = block(
  width: 100%,
  fill: rgb("#0f172a"),
  inset: (x: 0.6em, y: 0.5em),
  radius: 2pt,
)[
  #set text(font: "Lato", size: 20pt, fill: white, weight: "bold")
  #title
]

#let info-box(body, width) = block(
  fill: rgb("#f8fafc"),
  stroke: rgb("#cbd5e1"),
  radius: 6pt,
  inset: 1em,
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
  align(center + horizon, text(size: 11pt, weight: "bold", body)),
)

#let data-box(body) = box(
  width: 2.1cm, height: 0.9cm, radius: 2pt,
  fill: luma(97%),
  stroke: (paint: luma(40%), thickness: 0.7pt, dash: "dashed"),
  align(center + horizon, text(size: 9pt, body)),
)

#let io(body) = text(size: 9pt, style: "italic", align(center, body))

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
  stack(
    spacing: 0pt,
    ..lines.map(((txt, kind)) => block(
      width: 100%,
      spacing: 0pt,
      fill: if kind == none { none } else { ir-colors.at(kind) },
      inset: (x: 0.3em, y: 0.15em),
      raw(if txt == "" { " " } else { txt }),
    )),
  ),
  100%,
)

#let ir-legend = {
  let item(kind, label) = box(
    fill: ir-colors.at(kind),
    inset: (x: 0.4em, y: 0.2em),
    radius: 3pt,
    label,
  )
  set text(size: 11pt)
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
      Sunacchi: A Semantic Representation and Search Engine for Code-Reuse Gadgets
    ]

    #text(size: 18pt, fill: gray)[National and Kapodistrian University of Athens]

    #line(length: 100%, stroke: 1pt + rgb("#cbd5e1"))

    #text(font: "Crimson Text", size: 27pt, weight: "medium")[Dimitris Skondras Mexis]
  ]
]

// Slide 1
#slide[
  #slide-title[Motivation -- Software Robustness]
  #v(0.2em)
  #pad(left: 0.5em)[
    Modern mitigations such as ASLR, DEP, PIE, and stack canaries,
    however effective they are, still cannot stop
    attackers from creating and running malicious code. In reality,
    an experienced attacker can bypass all these mitigations by combining
    information leaks with *code-reuse attacks*.
  ]

  #pause
  #v(0.2em)
  #pad(left: 0.5em)[
    Until recently, the difficult part was finding the bug,
    not writing the exploit.
  ]

  #pause
  #v(0.4em)
  #pad(left: 0.5em)[
    In the last *two years*, things have changed radically
    because of agentic tools. Now, a bug in code can
    be found in only a few minutes using a good prompt or a skill
    running on a sophisticated model.
  ]

  #pause
  #v(0.2em)
  #pad(left: 0.5em)[
    For these reasons, *automating exploits* is essential: it shows software
    engineers which bugs can really be exploited, so they can fix them and be
    more confident about the robustness of their system.
  ]
]

// Slide 2
#slide[
  #slide-title[Motivation -- Previous Work]
  #v(0.2em)
  #pad(left: 0.5em)[
    The automation of code-reuse attacks has been an open problem for 15 years.
    Some of the most important contributions are:
    #pad(left: 0.5em)[
      #pause
      - Q #emph[Edward J. Schwartz et al.] (2011):
        the first end-to-end system that generates ROP chains.
      #pause
      - MAJORCA #emph[Nurmukhametov et al.] (2021):
        architecture-agnostic ROP/JOP payloads; introduced *rop-benchmark*.
      #pause
      - RiscyROP #emph[Cloosters et al.] (2022):
        gadget finding on *RISC-V* and *ARM64*, where no return instruction exists.
    ]

    #pause
    
    #v(0.5em)
    #pad(left: 0.5em)[
      And the #emph[Oscar] goes to
      #pause
      *ropbot* #emph[Kyle Zeng et al.] (2026):
      built on top of angrop, it outperforms
      all open source alternatives. It introduced *ROPBlocks*, which reduce
      the graph-search complexity from $O(2^n)$ to $O(n)$.
    ]
  ]
]

// Slide 3
#slide[
  #slide-title[Motivation -- Limitations and Our Work]
  #v(0.2em)

  // The banner only (the dark background is clipped away), top right,
  // in the margin above the title bar
  #let banner-w = 6cm
  #place(top + right, dy: 2.5cm,
    box(width: banner-w, height: banner-w * 0.207, clip: true,
      move(dy: -banner-w * 0.0, image("how-did-we-get-here.png", width: banner-w))))

  #pause

  However powerful these tools are, they have at least one of these issues:
  #pad(left: 0.5em)[
    #pause
    - closed source
    #pause
    - limitations on UI/UX
    #pause
    - do not use all the available gadgets
    #pause
    - ignore some Assembly features, such as flags
  ]
  #pause
  In this thesis, we present *Sunacchi*:
  #pad(left: 0.5em)[
    #pause
    - *SVEX*: an IR that describes semantically what a gadget does
    #pause
    - a *search engine* that finds gadgets by translating the queries to SVEX instructions
      and matches them
    #pause
    - evaluated on 971 executables, showing that it exploits all the available
      gadgets and *outperforms the state-of-the-art tool*, ropbot
  ]
]

// Slide 4
#slide[
  #slide-title[Background -- Gadgets and Code Reuse]
  #v(0.2em)

  #pause

  #pad(left: 0.5em)[
    A *gadget* is a short sequence of instructions already present in the
    binary, ending in an instruction that hands control elsewhere (such as
    `ret`, `jmp` or `call`). Chaining gadgets together lets an attacker build
    arbitrary logic without injecting a single byte of code: this is
    *code-reuse*.
  ]

  #pause

  #v(0.3em)
  #box-row((
    ("ROP", [
      *Return*-Oriented Programming

      Gadgets end in `ret`; the stack
      supplies the next address.
    ]),
    ("JOP", [
      *Jump*-Oriented Programming

      Gadgets end in an indirect `jmp`;
      a dispatcher drives the chain.
    ]),
    ("COP", [
      *Call*-Oriented Programming

      Gadgets end in an indirect `call`,
      mimicking legitimate call sites.
    ]),
  ), gutter: 10pt)

  #pause

  #v(0.3em)
  #pad(left: 0.5em)[
    The more gadgets an attacker can find and combine, the easier it is to
    build such a chain -- and that is exactly what *Sunacchi* automates.
  ]
]


// Slide 5
#slide[
  #slide-title[Threat Model]
  #v(0.2em)

  #pad(left: 0.5em)[
    Sunacchi analyses a binary in isolation and reports what an attacker
    could build from the code it contains. We assume:
  ]

  #pause
  #v(0.1em)
  #box-row((
    ("Target", [
      - *DEP* enabled: the attacker must reuse existing code
      - *PIE* disabled: fixed, predictable addresses
      - No stack canaries, CFI, CET or PAC
      - Executable is readable by the attacker
    ]),
    ("Attacker", [
      - A memory-corruption bug that controls the stack pointer
        (e.g. a stack buffer overflow)
      - Other randomised regions (stack, heap, libraries) are
        derandomised through a separate information leak
    ]),
  ), gutter: 12pt)

  #pause
  #pad(left: 0.5em)[
    *Out of scope:* finding the bug, leaking addresses, and building the chain.
    Sunacchi's output (gadgets and their addresses) is the same for local
    and remote attackers.
  ]
]

// Slide 6
#slide[
  #slide-title[Architecture -- Three Stages]
  #v(0.2em)

  #pad(left: 0.5em)[
    Sunacchi is a three-stage pipeline that begins with a config containing
    the target binary and some parameters, and ends with the creation
    of a shell where the user writes commands and finds gadgets.

    #v(0.2em)
    // One box appears per page, after the intro
    #let stages = (
      ("1. Gadget Finder", [
        Takes #emph[executable + config] and produces a list containing:
        - the starting address of the gadget
        - the sequence of instructions at this address
      ]),
      ("2. Binary Lifter", [
        Lifts the found gadgets into a database with, per gadget:
        - the address
        - the instructions
        - the SVEX IR
      ]),
      ("3. Search Engine", [
        Takes the database and the include/exclude lists, and returns the
        gadgets that match all included statements and none of the excluded ones.
      ]),
    )
    #only(1)[#box-row(stages, hidden: (0, 1, 2), gutter: 10pt)]
    #only(2)[#box-row(stages, hidden: (1, 2), gutter: 10pt)]
    #only(3)[#box-row(stages, hidden: (2,), gutter: 10pt)]
    #only("4-")[#box-row(stages, gutter: 10pt)]
  ]
]

// Slide 7
#slide[
  #slide-title[Architecture -- From Binary to Results]
  #v(1.0em)
  #align(center)[
    #scale(150%, reflow: true)[
    #canvas({
      import draw: *
      let arrow = (mark: (end: "stealth", fill: black), stroke: 1pt)

      // shell background; draw it first so it sits behind the nodes
      rect((-1.4, -3.9), (9.8, -2.1), radius: 4pt, name: "shell",
      fill: luma(97%), stroke: (paint: luma(55%), dash: "dotted"))
      content((rel: (0.1, -0.1), to: "shell.north-west"), anchor: "north-west",
      text(size: 9pt, style: "italic", fill: luma(40%))[shell])

      // top row
      content((0, 0), stage-box[Gadget Finder], name: "finder")
      content((4.4, 0), stage-box[Binary Lifter], name: "lifter")
      content((0, 1.5), io[executable + configuration], name: "exin")
      line("exin.south", "finder.north", ..arrow)
      line("finder.east", "lifter.west", ..arrow)
      content(("finder.east", 50%, "lifter.west"), io[list of \ gadgets],
      anchor: "south", padding: 3pt)

      // bottom row (inside the shell)
      content((0, -3.2), data-box[include list \ exclude list], name: "lists")
      content((4.4, -3.2), stage-box[Search Engine], name: "engine")
      content((8.4, -3.2), data-box[results], name: "res")

      // lifter spawns the shell
      line("lifter.south", (4.4, -2.3), ..arrow)
      content((4.4, -1.43), io[spawns], anchor: "west", padding: 4pt)

      // user commands
      content((0, -1.45), io[user commands], name: "cmds")
      line("cmds.south", "lists.north", ..arrow)

      line("lists.east", "engine.west", ..arrow)
      content(("lists.east", 50%, "engine.west"), io[include \ + exclude],
      anchor: "south", padding: 3pt)
      line("engine.east", "res.west", ..arrow)
      content(("engine.east", 50%, "res.west"), io[matching \ gadgets],
      anchor: "south", padding: 3pt)

      // feedback loop
      bezier("res.south", "lists.south", (8.4, -4.75), (0, -4.75), ..arrow)
      content((4.2, -4.55), io[further commands], anchor: "north", padding: 3pt)
    })
    ]
  ]
]

// Slide 8
#slide[
  #slide-title[Gadget Finder -- Ropper]
  #v(0.2em)
  #pad(left: 0.5em)[
    The Gadget Finder is the smallest part of the pipeline, since there are already great
    and optimized ones, like Ropper and ROPGadget.

    #pause
    We use Ropper, but this is not mandatory. However, this is
    a part where there is no interest in making changes. Ropper is already well
    documented and supports all the relevant architectures
    without being a performance bottleneck.

    In mathematical terms:
    #pause
    $ italic("Executable") times italic("Config") -> mono("[(Address, Assembly)]") $

    #pause
    We configure Ropper to return gadgets of at most 5 instructions, which
    is the best trade-off between the number of useful gadgets and performance.
  ]
]

// Slide 9
#slide[
  #slide-title[Binary Lifter -- Overview]
  #v(0.2em)
  #pad(left: 0.5em)[
    The concept is simple:

    #pause
    #pad(left: 0.5em)[
      1. We use an already well-documented and trusted IR (VEX, Valgrind's IR, as used by angr).
      #pause
      2. We simplify it into an IR with fewer instructions but the same information (*SVEX* IR).
      #pause
      3. We extend it to support extra features for better understanding (for example, *flags*).
      #pause
      4. We apply *compiler optimizations* (copy propagation, temporary elimination,
        dead-code elimination, algebraic simplification) that make the IR show the
        real semantics of gadgets.
    ]

    #pause

    In mathematical terms:
    #pause
    $ mono("[(Address, Assembly)]") -> mono("[(Address, Assembly, SVEX)]") $
  ]
]

// Slide 10
#slide[
  #slide-title[Lifter -- A VEX IR Example]
  #v(0.2em)
  #pad(left: 0.5em)[
    #only("1-")[
      VEX is a powerful IR, and it is already used by projects that automate
      code-reuse attacks, like ropbot. However, it is not suitable for gadget analysis.
    ]

    #only("2-")[
      Let's consider a simple example: `push rax; pop rbx; ret`. Here is the VEX IR for this gadget:
    ]
  ]

  #v(0.2em)
  #pad(left: 0.5em)[
    #set text(size: 12pt)
    #only(3)[
      *push rax:* reads `rax`, decrements `rsp` by 8, stores `rax` at the new `rsp`.
      #v(0.2em)
      #ir-block((
        ("IRSB {", none),
        ("   t0:Ity_I64 t1:Ity_I64 t2:Ity_I64 t3:Ity_I64", none),
        ("", none),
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
        ("", none),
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
        ("", none),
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

// Slide 11
#slide[
  #slide-title[Lifter -- From Assembly to Meaning]
  #v(0.2em)

  #pad(left: 0.5em)[
    The same gadget, `push rax; pop rbx; ret`, before and after the
    optimizations:
  ]

  #pause
  #v(0.4em)
  #pad(x: 0.5em)[
    #set text(size: 12pt)
    #let arrow = text(size: 16pt)[$arrow.r.long$]
    #let items = (
      ("Unoptimized SVEX", svex("tmp0 = rax
tmp1 = rsp
rsp = Sub64(tmp1,0x8)
[rsp] = tmp0
tmp0 = rsp
rbx = [tmp0]
rsp = Add64(tmp0,0x8)
tmp0 = rsp
rip = [tmp0]
rsp = Add64(tmp0,0x8)")),
      ("Optimized SVEX", svex("[Sub64(rsp,0x8)] = rax
rbx = rax
rip = [rsp]
rsp = Add64(rsp,0x8)")),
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

// Slide 12
#slide[
  #slide-title[Lifter -- `calc` for Flags]
  #v(0.2em)

  #pad(left: 0.5em)[
    VEX does not compute flags, it only stores what is needed to calculate them.
    SVEX computes them itself: the instruction's output goes to a special
    variable, `calc`, and each flag (`ZF`, `SF`, `OF`, `CFout`) is derived
    from it. For example, for `add dword ptr [rbp+0xf], esi; call 0x96d73`:

    #pause

    #block(
      width: 100%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
      radius: 6pt, inset: 0.5em,
      text(size: 14pt, svex("calc = Add33(32Uto64([Add64(rbp,0xf)]),32Uto64(64to32(rsi)))
ZF = EQ(And32(calc,0xffffffff),0x0)
SF = And32(calc,0x80000000)
OF = And32(EQ(sign32(32Uto64([Add64(rbp,0xf)])),sign32(Xor(32Uto64(64to32(rsi)),0x0))),
           NEq(sign32(calc),sign32(32Uto64([Add64(rbp,0xf)]))))
CFout = Srl32(calc,0x20)
[Add64(rbp,0xf)] = Add32([Add64(rbp,0xf)],64to32(rsi))
[Sub64(rsp,0x8)] = 0x401008
rsp = Sub64(rsp,0x8)
rip = 0x96d73")),
    )
    #pause
    `calc` is wider than the destination (`Add33`), so `CFout` is bit 32
      of `calc`. The flags are computed and ready for later gadgets to use,
      even though this `call` itself does not read them.
  ]
]

// Helper: grey code box
#let code-box(code, size: 14pt, numbered: false) = block(
  width: 100%, fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
  radius: 6pt, inset: 0.5em,
  text(size: size, if numbered { svex(code) } else { raw(block: true, code) }),
)

// Slide 13
#slide[
  #slide-title[Search Engine -- Include and Exclude Lists]
  #v(0.2em)

  #pad(left: 0.5em)[
    The input of the search engine is a database and two lists:
    #pause
    #pad(left: 0.5em)[
      - *Include list* $I$: all of these statements must match
      #pause
      - *Exclude list* $E$: none of these statements may match
    ]

    #pause
    The database is $D = mono("[(Address, Assembly, SVEX)]")$. The search engine
    returns the subset of $D$ ($D'$) with the properties of the two lists:
    $ D' = R(I, E) = { g in D | (forall i in I : "match"(g, i)) and (forall e in E : not "match"(g, e)) } $
  ]
]

// Slide 14
#slide[
  #slide-title[Search Engine -- From Queries to SVEX]
  #v(0.2em)

  #pad(left: 0.5em)[
    For example, `eax = eax + ebx` is translated to SVEX:
  ]

  #pause
  #v(0.4em)
  #pad(x: 0.5em)[
    #set text(size: 14pt)
    #let arrow = text(size: 16pt)[$arrow.r.long$]
    #box-row((
      ("Include list", raw(block: true, "eax = eax + ebx")),
      ("SVEX statement to find", raw(block: true, "rax = 32Uto64(Add32(64to32(rax),64to32(rbx)))")),
    ), arrow: arrow, gutter: 10pt)
  ]

  #v(0.4em)
  #pad(left: 0.5em)[
    #pause
    - on a 64-bit architecture, the 32-bit result is stored in the lower
      32 bits of `rax` and the upper 32 bits are set to zero:
      `rax = 32Uto64(...)`
    #pause
    - the addition uses only the lower 32 bits of `rax` and `rbx`:
      `Add32(64to32(rax),64to32(rbx))`
  ]

  #pause
  #v(0.3em)
  #pad(left: 0.5em)[
    Based on how the database looks, the search itself is a simple linear
    search. However, there are several edge cases, with the most important one to be: 
    *equivalent instructions*
  ]
]

// Slide 15
#slide[
  #slide-title[Search Engine -- Equivalent Instructions]
  #v(0.2em)

  #pad(left: 0.5em)[
    In our senarion, the adversary wants to flip the
    `is_admin` byte in memory: `rax` points `0x77` bytes after it, and `cl` is 1.
    They type:
  ]

  #pause
  #v(0.1em)
  #pad(x: 0.5em)[
    #code-box("i [rax - 0x77] = [rax - 0x77] + cl", size: 12pt)
  ]

  #pause
  #v(0.1em)
  #pad(left: 0.5em)[
    Sunacchi returns *no result*, although Ropper finds
    `add byte ptr [rax - 0x77], cl; ret`. The database stores the statement as:
  ]
  
  #pause
  #v(0.1em)
  #pad(x: 0.5em)[
    #code-box("[Add64(rax,0xffffffffffffff89)] = Add8([Add64(rax,0xffffffffffffff89)],64to8(rcx))", size: 12pt)
  ]

  #pause
  #v(0.1em)
  #pad(left: 0.5em)[
    VEX wrote `rax - 0x77` as `rax + 0xffffffffffffff89`.

    #pause
    *Fix:* we also try the equivalent forms of every statement in the lists.
  ]
]

// Slide 16
#slide[
  #slide-title[Search Engine -- Equivalence Rules]
  #v(0.2em)

  #pad(left: 0.5em)[
    The Search Engine applies these rules before matching a statement:
  ]

  #v(0.2em)
  #pad(x: 0.5em)[
    #set text(size: 14pt)
    #table(
      columns: (0.30fr, 0.70fr),
      inset: 0.5em,
      stroke: 0.7pt + black,
      align: left + horizon,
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

  #v(0.3em)
  #pad(left: 0.5em)[
    All rewrites are modulo $2^n$ for an $n$-bit operand. The Search Engine
    matches up to *semantic equivalence*.
  ]
]

// Helper: simple bar chart drawn with CeTZ.
// `data` is an array of (label, value, value-text, colour); w and h are in cm.
#let bar-chart(data, ymax, w: 10, h: 5, label-size: 11pt) = canvas({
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
    content((x + bw / 2, 0), text(size: label-size, name),
      anchor: "north", padding: 3pt)
  }
})

// Slide 17
#slide[
  #slide-title[Evaluation -- Dataset and Research Questions]
  #v(0.2em)

  #pad(left: 0.5em)[
    We use the dataset published by the ropbot team: *971* x86-64 executables,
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
]

// Slide 18
#slide[
  #slide-title[Evaluation -- RQ1: How Many Gadgets Does Sunacchi Find?]
  #v(0.2em)

  #pad(left: 0.5em)[
    We run Ropper with at most 5 instructions per gadget and all gadget types
    (ROP, JOP and COP). It reports *1,960,511* gadgets across the 971 binaries:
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
]

// Slide 19
#slide[
  #slide-title[Evaluation -- RQ2: Comparison to ropbot]
  #v(0.2em)

  #align(center)[
    #bar-chart((
      ("ropbot", 325706, "325,706", rgb("#1e3a8a")),
      ("Sunacchi", 1960511, "1,960,511", rgb("#f97316")),
    ), 2200000, w: 9, h: 4.5)
    #v(0.2em)
    #text(size: 12pt)[Gadgets lifted across 971 binaries]

    #v(0.6em)
    #set text(size: 16pt)
    Sunacchi lifts *502% more* gadgets than ropbot, whose released
    implementation filters out some gadget forms by default, such as
    conditional branches.

    For example, in `pop rdi; test rax, rax; je 0x6; ret` the `je` jumps to the
    `ret` anyway, so SVEX sees `pop rdi; ret` and keeps it. Semantic analysis
    recovers gadgets that opcode-level filtering discards.
  ]
]

// Slide 20
#slide[
  #slide-title[Evaluation -- RQ3: Importance of the Optimizations]
  #v(0.2em)

  #align(center)[
    #bar-chart((
      ("Unoptimized", 16.20, "16.20", luma(60%)),
      ("Algebraic", 16.20, "16.20", luma(60%)),
      ("DCE", 11.60, "11.60", luma(60%)),
      ("Copy prop.", 9.86, "9.86", luma(60%)),
      ("Full pipeline", 7.50, "7.50", rgb("#f97316")),
    ), 18.5, w: 13, h: 4.5)
    #v(0.2em)
    #text(size: 12pt)[Mean SVEX statements per gadget]

    #v(0.6em)
    #set text(size: 16pt)
    The full pipeline reduces 16.20 to 7.50 statements (*−53.7%*). Alone,
    *copy propagation* removes 39% and *dead-code elimination* 28%; together
    they remove 53.6%. *Algebraic simplification* alone removes 0%: there is
    nothing to match until copy propagation folds the temporaries in.
  ]
]

// DEMO
#focus-slide(background: rgb("#0f172a"))[
  #set text(fill: white)
  #text(size: 42pt, weight: "bold")[
    LIVE DEMO!
  ]
]

// Slide 21
#slide[
  #slide-title[Conclusion -- Contributions and Limitations]
  #v(0.2em)

  #pad(left: 0.5em)[
    Sunacchi is a three-stage pipeline that searches for x86 instruction
    sequences by what they do semantically, not by their syntax.
  ]

  #pad(x: 0.5em)[
    #set text(size: 15pt)
    #let col-box(title, body) = block(
      width: 100%, height: 100%,
      fill: rgb("#f8fafc"), stroke: rgb("#cbd5e1"),
      radius: 6pt, inset: 0.7em,
    )[
      #text(weight: "bold", size: 1.1em)[#title]
      #v(0.2em)
      #body
    ]
    #grid(
      columns: (0.8fr, 0.8fr),
      rows: 9cm,
      column-gutter: 1em,
      col-box("Contributions", [
        - *SVEX*: an IR that describes a gadget's effect on registers, memory,
          flags and the instruction pointer in a few statements, independent
          of any tool
        - a *semantic search engine*: describe the gadget you need without
          knowing x86, and match it up to semantic equivalence
        - lifts 100% of Ropper's gadgets and finds 502% more than ropbot,
          with 7.50 statements per gadget
      ]),
      col-box("Limitations", [
        - it finds gadgets, but does not assemble *chains* yet
        - *x86-64 only*
        - no model of `syscall`, and no finished payload
        - the algebraic simplification, the query language and the database
          are deliberately minimal
      ]),
    )
  ]
]

// Slide 22
#slide[
  #slide-title[Conclusion -- Future Work]
  #v(0.2em)

  #pad(left: 1.0em)[
    #pause
    1. *Chain generation* (under way): give SVEX a model of `syscall`, so a
       gadget can be requested by what it accomplishes (such as `execve`),
       and search across gadgets instead of one at a time.
    #pause
    2. *More architectures:* Ropper and VEX are already
       architecture-agnostic, and SVEX describes machine state rather than
       x86-64, so supporting RISC needs no redesign.
    #pause
    3. *From bug to exploit:* an API so that bug finders such as AFL++ can
       call Sunacchi directly, so that a hijack a fuzzer finds becomes a 
       working exploit without a human in the loop.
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
  #place(top + right, dx: -0.4cm, dy: 0.5cm,
    box(width: banner-w, height: banner-w * 0.2021, clip: true,
      move(dy: -banner-w * 0., image("the-end.jpg", width: banner-w))))
]
