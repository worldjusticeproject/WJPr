# Plot a Bump Chart following WJP style guidelines

**\[experimental\]**

`wjp_bump()` shows rank changes across time. Each line represents a
country or other entity; rank 1 is placed at the top. Optional
highlighting can emphasize one or more entities while the others remain
muted.

## Usage

``` r
wjp_bump(
  data,
  target,
  grouping,
  colors,
  cvec = NULL,
  highlight = NULL,
  labels = NULL,
  ptheme = WJP_theme()
)
```

## Arguments

- data:

  Data frame containing one row per entity and time point.

- target:

  String. Column name containing positive integer ranks, where 1 is the
  highest rank.

- grouping:

  String. Column name containing numeric time values such as years.
  Numeric text values are accepted.

- colors:

  String. Column name identifying each country or entity.

- cvec:

  Optional named vector of line colors. When `highlight` is used, the
  vector may include only highlighted entities. Defaults to WJP colors.

- highlight:

  Optional character vector of entity names to emphasize. Other entities
  are shown in gray.

- labels:

  Optional column name containing endpoint labels. If `NULL`, the entity
  names from `colors` are used.

- ptheme:

  ggplot theme to apply. Default is
  [`WJP_theme()`](https://worldjusticeproject.github.io/WJPr/reference/WJP_theme.md).

## Value

A ggplot object.

## Example charts

A multi-country ranking with every line colored by the WJP palette.

![WJP bump chart showing rank changes among fictional countries across
four index years.](figures/wjp_bump_rankings.png)

The same type of ranking with selected countries highlighted.

![WJP bump chart highlighting two fictional countries while other
rankings are muted.](figures/wjp_bump_highlighted.png)

## Examples

``` r
# Always load the WJP fonts
wjp_fonts()

bump_data <- data.frame(
  year = rep(c(2012, 2016, 2020, 2024), each = 5),
  country = rep(c("Atlantis", "Narnia", "Neverland", "El Dorado", "Oz"), 4),
  rank = c(
    1, 2, 3, 4, 5, 2, 1, 4, 3, 5,
    3, 2, 1, 4, 5, 2, 3, 1, 5, 4
  )
)
bump_plot <- wjp_bump(bump_data, target = "rank", grouping = "year", colors = "country")
```
