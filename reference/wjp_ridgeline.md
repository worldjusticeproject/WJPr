# Plot a Ridgeline Chart following WJP style guidelines

**\[experimental\]**

`wjp_ridgeline()` shows the distribution of numeric scores for one to
three regions. Each region uses the same horizontal 0-100 scale and
starts from a shared baseline, making the distributions directly
comparable.

## Usage

``` r
wjp_ridgeline(
  data,
  target,
  grouping,
  cvec = NULL,
  bandwidth = NULL,
  ptheme = WJP_theme()
)
```

## Arguments

- data:

  Data frame containing one score per observation.

- target:

  String. Column name containing numeric scores from 0 to 100.

- grouping:

  String. Column name identifying each region. The input may contain at
  most three distinct regions.

- cvec:

  Optional named vector of fill colors, one per region. Defaults to the
  WJP palette.

- bandwidth:

  Optional positive number passed as the density bandwidth. When `NULL`,
  [`stats::density()`](https://rdrr.io/r/stats/density.html) selects the
  bandwidth for each region.

- ptheme:

  ggplot theme to apply. Default is
  [`WJP_theme()`](https://worldjusticeproject.github.io/WJPr/reference/WJP_theme.md).

## Value

A ggplot object.

## Example charts

A single-region distribution with the shared 0-100 score axis.

![Single-region WJP ridgeline chart showing a fictional score
distribution on a 0 to 100 axis.](figures/wjp_ridgeline_one_region.png)

Three regions with overlapping filled ridges, a shared score axis, and
no vertical gridlines.

![Three fictional regions shown as overlapping filled ridges on one
shared 0 to 100 score axis.](figures/wjp_ridgeline_three_regions.png)

## Examples

``` r
# Always load the WJP fonts
wjp_fonts()

# Fictional scores in one region
ridgeline_data <- data.frame(
  region = "North",
  score = c(42, 47, 51, 55, 58, 59, 61, 63, 65, 67, 70, 74, 78, 82)
)
ridgeline_plot <- wjp_ridgeline(ridgeline_data, target = "score", grouping = "region")
```
