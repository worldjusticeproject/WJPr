# Plot a Radar Chart following WJP style guidelines

**\[experimental\]**

`wjp_radar()` takes a data frame with a specific data structure (usually
long shaped) and returns a ggplot object with a radar chart following
WJP style guidelines.

## Usage

``` r
wjp_radar(
  data,
  axis_var,
  target,
  labels,
  colors,
  maincat = NULL,
  cvec = NULL,
  order = NULL,
  source = "GPP",
  order_var = deprecated(),
  show_legend = FALSE
)
```

## Arguments

- data:

  Data frame containing the data to plot.

- axis_var:

  String. Column name of the variable that supplies the axes
  (dimensions) of the radar.

- target:

  String. Column name of the variable that supplies the values to plot.

- labels:

  String. Column name of the variable containing the axis labels to
  display around the radar.

- colors:

  String. Column name of the variable that supplies the color grouping.
  The plot shows one polygon per group.

- maincat:

  String. Column used to choose the axis labels. If `NULL`, labels are
  taken from the first color group.

- cvec:

  Named vector of colors, one per group. Default is `NULL` (the WJP
  contrast pair `#482d8b` / `#f26b21` is applied).

- order:

  String. Column name of the variable that contains the display order of
  the axes. Default is `NULL` (data order).

- source:

  String. Either `"GPP"` (values on a 0-100 percentage scale) or `"QRQ"`
  (values on a 0-1 score scale). Default is `"GPP"`.

- order_var:

  **\[deprecated\]** Use `order` instead.

- show_legend:

  Logical. If `TRUE`, displays a horizontal legend above the chart using
  the color groups. Default is `FALSE`.

## Value

A ggplot object representing the radar plot.

## Details

The function expects long-format data with one row per `axis_var`
(dimension) and `colors` (group) combination; one polygon is drawn per
group. With `source = "GPP"` (default) values are read as percentages
(0-100) and the rings are labeled 0%-100%; with `source = "QRQ"` values
are read as scores (0-1). Axis labels are taken from the `labels` column
of the group given by `maincat` (or the first group when `maincat` is
`NULL`) and support HTML/markdown formatting when the ggtext package is
installed.

## Example charts

Single-series radar chart for Country A, using WJP purple and
typography.

![Upright WJP-style radar chart showing one series labeled Country A
across five justice system statements.](figures/wjp_radar_country_a.png)

Two-series radar chart comparing Country A and Country B.

![Upright WJP-style radar chart comparing two series labeled Country A
and Country B across five justice system
statements.](figures/wjp_radar_confidence.png)

## Examples

``` r
# Load WJP fonts before creating a chart
wjp_fonts()

# One fictional country across five justice-system dimensions
data_country_a <- data.frame(
  dimension = c("justice", "innocence", "support", "trials", "access"),
  score = c(72, 78, 69, 75, 66),
  label = c(
    "Effective justice", "Presumption of innocence", "Victim support",
    "Fair trials", "Victim access"
  ),
  country = "Country A"
)

invisible(wjp_radar(
  data_country_a,
  axis_var = "dimension",
  target   = "score",
  labels   = "label",
  colors   = "country",
  cvec     = c("Country A" = "#482d8b"),
  show_legend = TRUE
))
```
