# GIT graph

Draw GIT graphs with:

- Basic GIT commands: `branch`, `checkout`, `commit`, `merge`, and `tag`.
- Three differents directions (`left-to-right`, `bottom-to-top`, and `top-to-bottom`).
- Color themes, with few predefined ones (`default`, `dark`, `forest`, and `neutral`).
- Several options to customize output:
  - Position of commit labels and tags.
  - Hiding commit labels, tags and branch names.
  - Dedicated colors for a specific branch, commit, or tag.
  - Type of commit (`delete` and `highlight`).

## Getting started

First, import the `git-graph` package and create a graph:

```typ
#import "@preview/git-graph:0.1.0": *

#git-graph(
  {
  }
)
```

![Getting started - 1](getting_started_1.png)

Then enter the description of your GIT graph:

```typ
#import "@preview/git-graph:0.1.0": *

#git-graph(
  {
    commit[initial commit]
    branch("sprint")
    commit[change 1]
    commit(type: "delete")[revert]
    commit[change 2]
    checkout("main")
    merge("sprint")
    tag[v1.0.0]
  }
)
```

![Getting started - 2](getting_started_2.png)

And then, configure the display:

```typ
#import "@preview/git-graph:0.1.0": *

#git-graph(
  direction: btt,
  tag-display: "rotated",
  commit-label-display: "side",
  theme: forest-theme,
  {
    commit[initial commit]
    branch("sprint")
    commit[change 1]
    commit(type: "delete", symbol-color: red)[revert]
    commit[change 2]
    checkout("main")
    merge("sprint")
    tag[v1.0.0]
  },
)
```

![Getting started - 3](getting_started_3.png)

## Example

```typ
#import "@preview/git-graph:0.1.0": *

#set page(paper: "a3", margin: (inside: 1cm, outside: 1cm, y: 1cm))

#let graph = {
  commit[initial commit]
  branch[feature]
  branch[feature2]
  commit(branch: "feature")[commit 1]
  tag[v0.0.1]

  commit(branch: "feature2")[commit 2]
  commit(type: "delete")[]

  checkout("main")
  branch[hotfix]
  commit[bugfix]

  checkout("feature")
  merge("hotfix", message: [apply hotfix])

  checkout("main")
  merge("feature", message: [merge feature])
  tag[v1.0.0]

  checkout("feature2")
  merge("main")
  commit(type: "highlight", symbol-color: red)[commit 4]

  checkout("main")
  merge("feature2")
  tag[v2.0.0rc1]
}

#figure(
  git-graph(
    direction: ltr,
    commit-label-display: "horizontal",
    tag-display: "horizontal",
    graph,
  ),
  caption: [Left-to-right, base theme],
)

#v(50pt)

#columns(2, gutter: 8pt)[
  #figure(
    git-graph(
      direction: btt,
      commit-label-display: "none",
      tag-display: "rotated",
      theme: forest-theme,
      graph,
    ),
    caption: [Bottom-to-top, forest theme],
  )

  #colbreak()

  #figure(
    git-graph(
      direction: ttb,
      commit-label-display: "rotated",
      tag-display: "rotated",
      theme: neutral-theme,
      commit-label-default: true,
      graph,
    ),
    caption: [Top-to-bottom, neutral theme],
  )
]

#columns(2, gutter: 8pt)[
  #figure(
    git-graph(
      direction: btt,
      commit-label-display: "side",
      graph,
    ),
    caption: [Commit label on right side],
  )

  #colbreak()

  #figure(
    git-graph(
      direction: btt,
      commit-label-display: "none",
      tag-display: "none",
      branch-label-display: false,
      graph,
    ),
    caption: [No text],
  )
]
```

![GIT graph](example.svg)
