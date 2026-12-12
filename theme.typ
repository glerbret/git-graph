
#let default-theme = (
  branches: (
    colors: (
      color.hsl(40.5882352941deg, 100%, 68.3333333333%),
      color.hsl(-79.4117647059deg, 100%, 68.3333333333%),
      color.hsl(220.5882352941deg, 100%, 73.3333333333%),
      color.hsl(10.5882352941deg, 100%, 68.3333333333%),
      color.hsl(-19.4117647059deg, 100%, 68.3333333333%),
      color.hsl(-49.4117647059deg, 100%, 68.3333333333%),
      color.hsl(100.5882352941deg, 100%, 68.3333333333%),
      color.hsl(160.5882352941deg, 100%, 68.3333333333%),
    ),
    font-colors: (black, black, black, black, black, black, black, black),
  ),

  commit: (
    bg-color: color.hsl(-79.4117647059deg, 100%, 93.3333333333%).transparentize(40%),
    font-color: black,
  ),

  tag: (
    bg-color: rgb("#ECECFF"),
    font-color: rgb("#131300"),
    border-color: color.hsl(240deg, 60%, 86.2745098039%),
  ),
)

#let dark-theme = (
  branches: (
    colors: (
      color.hsl(180deg, 1.5873015873%, 48.3529411765%),
      color.hsl(321.6393442623deg, 65.5913978495%, 38.2352941176%),
      color.hsl(194.4deg, 16.5562913907%, 49.6078431373%),
      color.hsl(23.0769230769deg, 49.0566037736%, 40.7843137255%),
      color.hsl(0deg, 83.3333333333%, 43.5294117647%),
      color.hsl(289.1666666667deg, 100%, 24.1176470588%),
      color.hsl(35.1315789474deg, 98.7012987013%, 40.1960784314%),
      color.hsl(106.1538461538deg, 84.4155844156%, 35.0980392157%),
    ),
    font-colors: (
      rgb("#2c2c2c"),
      gray.lighten(75%),
      gray.lighten(75%),
      rgb("#2c2c2c"),
      gray.lighten(75%),
      gray.lighten(75%),
      gray.lighten(75%),
      gray.lighten(75%),
    ),
  ),

  commit: (
    bg-color: color.hsl(180deg, 1.5873015873%, 28.3529411765%).transparentize(40%),
    font-color: rgb("#e0dfdf"),
  ),

  tag: (
    bg-color: rgb("#1f2020"),
    font-color: rgb("#e0dfdf"),
    border-color: rgb("#cccccc"),
  ),
)

#let forest-theme = (
  branches: (
    colors: (
      color.hsl(78.1578947368deg, 58.4615384615%, 49.5098039216%),
      color.hsl(98.961038961deg, 100%, 59.9019607843%),
      color.hsl(78.1578947368deg, 58.4615384615%, 59.5098039216%),
      color.hsl(48.1578947368deg, 58.4615384615%, 49.5098039216%),
      color.hsl(18.1578947368deg, 58.4615384615%, 49.5098039216%),
      color.hsl(-11.8421052632deg, 58.4615384615%, 49.5098039216%),
      color.hsl(138.1578947368deg, 58.4615384615%, 49.5098039216%),
      color.hsl(198.1578947368deg, 58.4615384615%, 49.5098039216%),
    ),
    font-colors: (white, black, black, white, black, black, black, black),
  ),

  commit: (
    bg-color: rgb("#cdffb2").transparentize(25%),
    font-color: rgb("#32004d"),
  ),

  tag: (
    bg-color: rgb("#cde498"),
    font-color: rgb("#321b67"),
    border-color: color.hsl(78.1578947368deg, 18.4615384615%, 64.5098039216%),
  ),
)

#let neutral-theme = (
  branches: (
    colors: (
      color.hsl(0deg, 0%, 70.6862745098%),
      rgb("#555"),
      rgb("#BBB"),
      rgb("#777"),
      rgb("#999"),
      rgb("#DDD"),
    ),
    font-colors: (rgb("#333"), white, rgb("#333"), white, rgb("#333"), rgb("#333")),
  ),

  commit: (
    bg-color: color.hsl(0deg, 0%, 98.9215686275%).transparentize(25%),
    font-color: rgb("#333"),
  ),

  tag: (
    bg-color: rgb("#eee"),
    font-color: rgb("#111111"),
    border-color: color.hsl(0deg, 0%, 83.3333333333%),
  ),
)
