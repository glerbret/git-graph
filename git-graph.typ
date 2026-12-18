#import "@preview/cetz:0.5.3"
#import "@preview/digestify:0.2.0": *

#import "theme.typ": *

#let _layers = (
  LANES: -20,
  BRANCH: -3,
  GRAPH: -2,
  COMMIT: 1,
  TAG: 1,
)

#let _git-graph-defaults = (
  branches: (:),
  ref-branch-map: (:),
  commits: (:),

  graph: (
    style: (
      stroke: (thickness: 0.25em),
      radius: 0.2,
    ),
  ),

  branch: (
    label: (
      display: true,
    ),
  ),

  commit: (
    id: 0,
    label: (
      display: true,
    ),
    style: (
      padding: 0,
      spacing: 0.8,
      radius: 0.6em,
      angle: 45deg,
    ),
  ),

  merge: (
    style: (
      radius-delta: 0.15em,
    ),
  ),

  tag: (
    display: true,
    style: (
      angle: -45deg,
    ),
  ),

  lane: (
    style: (
      spacing: 2,
      stroke: (
        paint: gray,
        dash: "dashed",
      ),
    ),
  ),
)

#let offset(anchor, x: 0, y: 0) = {
  (v => cetz.vector.add(v, (x, y)), anchor)
}

#let commit-boxed(..args) = {
  set text(0.8em)

  box(
    inset: (y: 0.25em, x: 0.1em),
    fill: none,
    stroke: none,
    radius: 0.2em,
    ..args,
  )
}

#let tag-boxed(fill: none, stroke: none, body, ..args) = {
  set text(0.8em)

  layout(size => {
    let padded = block(width: auto, inset: (y: 0.25em, x: 0.1em, left: 0.5em), text(0.8em)[#body])
    let dim = measure(padded, width: size.width)
    let (w, h) = (dim.width, dim.height)
    let c = calc.min(w / 2, h / 2)

    box(width: w, height: h)[
      #place(top + left, polygon(
        fill: fill,
        stroke: stroke,
        (c, 0pt),
        (w, 0pt),
        (w, h),
        (c, h),
        (0pt, h - c),
      ))

      #padded
    ]
  })
}

#let styled(font-color, ..args) = {
  set text(weight: "bold", fill: font-color)
  rect(radius: 0.25em, ..args)
}

#let _is-empty(content) = {
  content == "" or content == [] or content.has("text") and content.text == ""
}

#let graph-props(func) = {
  cetz.draw.get-ctx(ctx => {
    let props = ctx.git-graph
    props.ctx = ctx
    func(props)
  })
}

#let set-graph-props(func) = {
  cetz.draw.set-ctx(ctx => {
    ctx.git-graph = func(ctx.git-graph)
    ctx
  })
}

#let branch-props(func, branch: auto) = {
  graph-props(props => {
    let branch = branch
    if branch == auto {
      branch = props.active-branch
    }
    if branch not in props.branches {
      panic("Branch `" + branch + "` does not exist")
    }
    let sub-props = props.branches.at(branch)
    props.name = branch
    func(props + sub-props)
  })
}

#let _branch-line(src, dst, color) = {
  graph-props(props => {
    let ctx = props.ctx
    let (ctx, a, b) = cetz.coordinate.resolve(ctx, src, dst)

    assert(
      (props.direction == ltr and a.at(1) > b.at(1) and a.at(0) >= b.at(0))
        or (props.direction != ltr and a.at(0) < b.at(0) and a.at(1) >= b.at(1)),
      message: "source branch must start before destination branch",
    )

    let radius = props.graph.style.radius
    let stroke = (stroke: (paint: color, ..props.graph.style.stroke))

    cetz.draw.merge-path(..stroke, {
      if props.direction == ltr {
        cetz.draw.line(
          (a.at(0), a.at(1) + radius),
          (a.at(0), b.at(1) + radius),
        )
      } else if props.direction == btt or props.direction == ttb {
        cetz.draw.line(
          (a.at(0) - radius, a.at(1)),
          (b.at(0) - radius, a.at(1)),
        )
      }

      cetz.draw.arc(
        (),
        start: props.branch.arc-start,
        delta: props.branch.arc-delta,
        radius: radius,
      )
    })
  })
}

#let branch(name, color: auto, font-color: auto) = {
  if type(name) != str {
    name = name.text
  }

  set-graph-props(props => {
    let branches = props.branches
    if name in branches {
      panic("Branch `" + name + "` already exists")
    }

    let n-cur = branches.len()
    let color = if color == auto {
      props.theme.branches.colors.at(calc.rem(n-cur, props.theme.branches.colors.len()))
    } else { color }
    let font-color = if font-color == auto {
      props.theme.branches.font-colors.at(calc.rem(n-cur, props.theme.branches.font-colors.len()))
    } else { font-colors }

    branches.insert(name, (fill: color, lane-id: n-cur, font-color: font-color))
    props.branches = branches
    props.head = name
    props.active-branch = name

    props
  })

  branch-props(props => {
    let content = if props.branch.label.display {
      styled(props.branches.at(name).font-color, name, fill: props.branches.at(name).fill)
    } else []

    if props.direction == ltr {
      cetz.draw.content(
        (0, -props.lane-id * props.lane.style.spacing),
        content,
        name: name,
        anchor: "mid-east",
      )
    } else {
      cetz.draw.content(
        (props.lane-id * props.lane.style.spacing, 0),
        content,
        name: name,
        anchor: "west",
      )
    }
  })

  branch-props(props => {
    let new-head = name

    if props.commit.id > 0 {
      let (_, head-pos, lane-pos) = cetz.coordinate.resolve(props.ctx, "head", name)
      let join-loc = if props.direction == ltr {
        (lane-pos.at(0), lane-pos.at(1))
      } else {
        (lane-pos.at(0), head-pos.at(1) - props.commit.style.spacing)
      }

      if props.direction == ltr {
        new-head = (head-pos.at(0), lane-pos.at(1))
      } else if props.direction == ttb or props.direction == btt {
        new-head = (lane-pos.at(0), head-pos.at(1))
      }

      cetz.draw.on-layer(-props.lane-id + _layers.BRANCH, _branch-line("head", join-loc, props.fill))
    }
    cetz.draw.anchor("head", new-head)
    cetz.draw.anchor(name + "/head", new-head)
  })
}

#let checkout(branch) = {
  set-graph-props(props => {
    if branch not in props.branches {
      panic("Branch `" + branch + "` does not exist")
    }

    props.active-branch = branch
    props
  })

  cetz.draw.get-ctx(ctx => {
    cetz.draw.anchor("head", branch + "/head")
  })
}

#let _commit-msg(message, commit-label-default, commit-id) = {
  if not _is-empty(message) {
    [#message]
  } else if commit-label-default {
    [#(str(commit-id) + "-" + bytes-to-hex(md5(bytes(str(commit-id)))).slice(0, 7))]
  } else []
}

#let commit(message, branch: auto, bg-color: auto, font-color: auto, type: none, symbol-color: auto) = {
  assert(
    type == none or type == "delete" or type == "highlight",
    message: "If set, commit type must be 'delete' or 'highlight'",
  )

  if branch != auto {
    checkout(branch)
  }

  set-graph-props(props => {
    props.commit.id = props.commit.id + 1
    props.ref-branch-map.insert(str(props.commit.id), props.active-branch)

    props.commits.insert(str(props.commit.id), (
      message: _commit-msg(message, props.commit.label.default, props.commit.id),
      bg-color: bg-color,
      font-color: font-color,
    ))

    props
  })

  let on-graph = cetz.draw.on-layer.with(_layers.GRAPH)
  let on-branch = cetz.draw.on-layer.with(_layers.BRANCH)

  branch-props(props => {
    let (_, lane-pos) = cetz.coordinate.resolve(props.ctx, "head")
    let (_, branch-pos) = cetz.coordinate.resolve(props.ctx, props.active-branch + "/head")

    if props.direction == ltr {
      cetz.draw.anchor("head", (props.commit.id * props.commit.style.spacing, lane-pos.at(1)))
    } else if props.direction == btt {
      cetz.draw.anchor("head", (lane-pos.at(0), props.commit.id * props.commit.style.spacing))
    } else {
      cetz.draw.anchor("head", (lane-pos.at(0), -props.commit.id * props.commit.style.spacing))
    }

    let fill = if symbol-color == auto {
      props.fill
    } else {
      symbol-color
    }

    on-graph(cetz.draw.content("head", circle(fill: fill, radius: props.commit.style.radius), name: "circ"))
    if type == "delete" {
      on-graph(cetz.draw.content("head", line(
        stroke: 2pt + white,
        length: 1.5 * props.commit.style.radius,
        angle: 45deg,
      )))
      on-graph(cetz.draw.content("head", line(
        stroke: 2pt + white,
        length: 1.5 * props.commit.style.radius,
        angle: -45deg,
        start: (
          0%,
          0% + props.commit.style.radius,
        ),
      )))
    } else if type == "highlight" {
      on-graph(cetz.draw.content("head", square(fill: fill, size: 2.4 * props.commit.style.radius)))
      on-graph(cetz.draw.content("head", square(fill: white, size: 1.5 * props.commit.style.radius)))
    }

    on-branch(
      if props.direction == ltr {
        cetz.draw.line(
          (rel: (props.graph.style.radius, 0), to: branch-pos),
          "head",
          stroke: (paint: props.fill, ..props.graph.style.stroke),
        )
      } else if props.direction == ttb {
        cetz.draw.line(
          (rel: (0, -props.graph.style.radius), to: branch-pos),
          "head",
          stroke: (paint: props.fill, ..props.graph.style.stroke),
        )
      } else if props.direction == btt {
        cetz.draw.line(
          (rel: (0, props.graph.style.radius), to: branch-pos),
          "head",
          stroke: (paint: props.fill, ..props.graph.style.stroke),
        )
      },
    )

    if props.commit.label.display {
      let bg-color = if bg-color == auto {
        props.theme.commit.bg-color
      } else {
        bg-color
      }
      let font-color = if font-color == auto {
        props.theme.commit.font-color
      } else { font-color }

      let msg = _commit-msg(message, props.commit.label.default, props.commit.id)
      let txt = if not _is-empty(message) {
        commit-boxed.with(fill: bg-color, stroke: none)(text(font-color)[#message])
      }

      if not _is-empty(msg) {
        cetz.draw.on-layer(_layers.COMMIT, cetz.draw.content(
          "circ." + props.commit.circ-anchor,
          commit-boxed.with(fill: bg-color, stroke: none)(text(font-color)[#msg]),
          anchor: props.commit.anchor,
          angle: props.commit.style.at("angle"),
          padding: props.commit.style.padding,
        ))
      }
    }
  })

  graph-props(props => {
    cetz.draw.anchor(props.active-branch + "/head", "head")
    cetz.draw.anchor("commit-id-" + str(props.commit.id), "head")
  })
}

#let _merge-line(src, dest, color) = {
  graph-props(props => {
    let ctx = props.ctx
    let (ctx, a, b) = cetz.coordinate.resolve(ctx, src, dest)

    assert(
      props.direction == ltr and calc.abs(a.at(0)) < calc.abs(b.at(0))
        or props.direction != ltr and calc.abs(a.at(1)) < calc.abs(b.at(1)),
      message: "Destination branch must be below source branch",
    )

    let radius = props.graph.style.radius
    let p = cetz.draw.merge-path(stroke: (paint: color, ..props.graph.style.stroke), {
      if props.direction == ltr {
        cetz.draw.line(src, (b.at(0) - radius, a.at(1)))
      } else if props.direction == btt {
        cetz.draw.line(src, (a.at(0), b.at(1) - radius))
      } else {
        cetz.draw.line(src, (a.at(0), b.at(1) + radius))
      }

      if props.direction == ltr and a.at(1) < b.at(1) or props.direction != ltr and a.at(0) < b.at(0) {
        cetz.draw.arc(
          (),
          start: props.merge.arc1-start,
          delta: props.merge.arc1-delta,
          radius: radius,
        )
      } else {
        cetz.draw.arc(
          (),
          start: props.merge.arc2-start,
          delta: props.merge.arc2-delta,
          radius: radius,
        )
      }
      cetz.draw.line((), b)
    })
    cetz.draw.on-layer(_layers.BRANCH, p)
  })
}

#let merge(commit-id, message: []) = {
  graph-props(props => {
    commit(message)
    cetz.draw.on-layer(_layers.GRAPH, cetz.draw.circle(
      (),
      radius: props.commit.style.radius - props.merge.style.radius-delta,
      fill: white,
      stroke: none,
    ))

    let commit-id = commit-id
    let refs = props.ref-branch-map
    if commit-id.replace("/head", "") in props.branches {
      commit-id = commit-id + "/head"
      refs.insert(commit-id, commit-id.split("/").at(0))
    } else if commit-id not in refs {
      panic("Commit ref `" + commit-id + "` does not exist")
    }
    let src-branch = refs.at(commit-id)
    if src-branch == props.active-branch {
      panic(
        "Cannot merge branch into itself. head is already at `"
          + src-branch
          + "`, and commit `"
          + commit-id
          + "` belongs to the same branch.
        Perhaps you forgot to checkout a different branch before merging?",
      )
    }
    let branch-props = props.branches.at(src-branch)
    _merge-line(commit-id, "head", branch-props.fill)
  })
}

#let tag(message, bg-color: auto, font-color: auto, border-color: auto) = {
  graph-props(props => {
    let bg-color = if bg-color == auto {
      props.theme.tag.bg-color
    } else {
      bg-color
    }
    let font-color = if font-color == auto {
      props.theme.tag.font-color
    } else { font-color }
    let border-color = if border-color == auto {
      props.theme.tag.border-color
    } else { border-color }

    if props.tag.display {
      cetz.draw.on-layer(_layers.TAG, cetz.draw.content(
        "head",
        tag-boxed(fill: bg-color, stroke: border-color)[#text(font-color)[#message]],
        anchor: props.tag.anchor,
        angle: props.tag.style.angle,
        padding: 0.75em,
      ))
    }
  })
}

#let background-lanes() = {
  graph-props(props => {
    for (name, branch-props) in props.branches.pairs() {
      let (ctx, latest-commit) = cetz.coordinate.resolve(props.ctx, "head")
      let end = if props.direction == ltr {
        offset(name + ".east", x: latest-commit.at(0) + props.commit.style.spacing)
      } else if props.direction == ttb {
        offset(name, y: latest-commit.at(1) - props.commit.style.spacing)
      } else if props.direction == btt {
        offset(name, y: latest-commit.at(1) + props.commit.style.spacing)
      }
      cetz.draw.on-layer(_layers.LANES, cetz.draw.line(name, end, ..props.lane.style, anchor: "west"))
    }
  })
}

#let display-side-commit() = {
  graph-props(props => {
    for (n, (name, msg)) in props.commits.pairs().enumerate() {
      let bg-color = if msg.bg-color == auto {
        props.theme.commit.bg-color
      } else { msg.bg-color }
      let font-color = if msg.font-color == auto {
        props.theme.commit.font-color
      } else { msg.font-color }

      cetz.draw.content(
        if props.direction == ltr {
          ((n + 1) * props.commit.style.spacing, props.commit.style.spacing)
        } else if props.direction == ttb {
          (
            (props.branches.len()) * props.lane.style.spacing,
            -(n + 1) * props.commit.style.spacing,
          )
        } else if props.direction == btt {
          (
            (props.branches.len()) * props.lane.style.spacing,
            (n + 1) * props.commit.style.spacing,
          )
        },
        commit-boxed.with(fill: bg-color, stroke: none)(text(font-color)[#msg.message]),
        name: name,
        anchor: props.commit.anchor,
        angle: props.commit.style.angle,
      )
    }
  })
}

#let git-graph(
  graph,
  name: none,
  direction: ltr,
  theme: default-theme,
  main-branch-name: "main",
  main-branch-color: auto,
  main-branch-font-color: auto,
  branch-label-display: true,
  commit-style-spacing: none,
  commit-label-display: "horizontal",
  commit-label-default: false,
  tag-display: "horizontal",
  lane-spacing: none,
  lane-display: true,
) = {
  assert(
    direction == ltr or direction == ttb or direction == btt,
    message: "'direction' must be 'ltr' (Left to right), 'ttb' (Top to bottom) or 'btt' (Bottom to top)",
  )
  assert(
    commit-label-display == "none"
      or commit-label-display == "rotated"
      or commit-label-display == "horizontal"
      or commit-label-display == "side",
    message: "'commit-label-display' must be 'none', 'rotated', 'horizontal' or 'side'",
  )
  assert(
    tag-display == "none" or tag-display == "rotated" or tag-display == "horizontal",
    message: "'tag-display' must be 'none', 'rotated' or 'horizontal'",
  )

  cetz.canvas({
    cetz.draw.set-ctx(ctx => {
      ctx.git-graph = _git-graph-defaults
      ctx.git-graph.direction = direction
      ctx.git-graph.theme = theme
      ctx.git-graph.active-branch = main-branch-name
      ctx.git-graph.branch.label.display = branch-label-display
      if commit-style-spacing != none {
        ctx.git-graph.commit.style.spacing = commit-spacing
      }
      ctx.git-graph.commit.label.default = commit-label-default
      if lane-spacing != none {
        ctx.git-graph.lane.style.spacing = lane-spacing
      }

      if direction == ltr {
        ctx.git-graph.branch.arc-start = 180deg
        ctx.git-graph.branch.arc-delta = 90deg
        ctx.git-graph.merge.arc1-start = -90deg
        ctx.git-graph.merge.arc1-delta = 90deg
        ctx.git-graph.merge.arc2-start = 90deg
        ctx.git-graph.merge.arc2-delta = -90deg
      } else if direction == btt {
        ctx.git-graph.branch.arc-start = -90deg
        ctx.git-graph.branch.arc-delta = 90deg
        ctx.git-graph.merge.arc1-start = 180deg
        ctx.git-graph.merge.arc1-delta = -90deg
        ctx.git-graph.merge.arc2-start = 0deg
        ctx.git-graph.merge.arc2-delta = 90deg
      } else if direction == ttb {
        ctx.git-graph.branch.arc-start = 90deg
        ctx.git-graph.branch.arc-delta = -90deg
        ctx.git-graph.merge.arc1-start = 180deg
        ctx.git-graph.merge.arc1-delta = 90deg
        ctx.git-graph.merge.arc2-start = 0deg
        ctx.git-graph.merge.arc2-delta = -90deg
      }

      if commit-label-display == "none" {
        ctx.git-graph.commit.label.display = false
      } else if commit-label-display == "rotated" {
        ctx.git-graph.commit.style.angle = 45deg
        if direction == ltr {
          ctx.git-graph.commit.anchor = "north-east"
        } else {
          ctx.git-graph.commit.anchor = "south-east"
        }
        ctx.git-graph.commit.circ-anchor = "south-west"
      } else if commit-label-display == "horizontal" {
        ctx.git-graph.commit.style.angle = 0deg
        if direction == ltr {
          ctx.git-graph.commit.anchor = "north"
          ctx.git-graph.commit.circ-anchor = "south"
          if commit-style-spacing == none {
            ctx.git-graph.commit.style.spacing = 1.6
          }
        } else {
          ctx.git-graph.commit.anchor = "east"
          ctx.git-graph.commit.circ-anchor = "west"
        }
        ctx.git-graph.commit.style.padding = 0.1
      } else if commit-label-display == "side" {
        ctx.git-graph.commit.label.display = false
        if direction == ltr {
          ctx.git-graph.commit.style.angle = 90deg
          ctx.git-graph.commit.anchor = "west"
        } else {
          ctx.git-graph.commit.style.angle = 0deg
          ctx.git-graph.commit.anchor = "west"
        }
      }

      if tag-display == "none" {
        ctx.git-graph.tag.display = false
      } else if tag-display == "rotated" {
        ctx.git-graph.tag.style.angle = 45deg
        ctx.git-graph.tag.anchor = "west"
      } else if tag-display == "horizontal" {
        ctx.git-graph.tag.style.angle = 0deg
        if direction == ltr {
          ctx.git-graph.tag.anchor = "south"
        } else {
          ctx.git-graph.tag.anchor = "west"
        }
      }

      ctx
    })

    // Create main branch (named "main" by default)
    branch(color: main-branch-color, font-color: main-branch-font-color)[#main-branch-name]

    graph

    if commit-label-display == "side" {
      display-side-commit()
    }

    if lane-display and branch-label-display {
      background-lanes()
    }
  })
}
