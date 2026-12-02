# Example PNGs for wjp_bump(). All ranking values are fictional.
wjp_fonts()

bump_data <- data.frame(
  year = rep(c(2012, 2016, 2020, 2024), each = 5),
  country = rep(c("Atlantis", "Narnia", "Neverland", "El Dorado", "Oz"), 4),
  rank = c(
    1, 2, 3, 4, 5,
    2, 1, 4, 3, 5,
    3, 2, 1, 4, 5,
    2, 3, 1, 5, 4
  )
)

bump_all_plot <- wjp_bump(
  bump_data,
  target = "rank",
  grouping = "year",
  colors = "country"
) +
  ggplot2::labs(
    title = "Country rankings over time",
    subtitle = "Rank 1 is highest. Fictional data"
  ) +
  ggplot2::theme(
    plot.margin = ggplot2::margin(t = 18, r = 40, b = 16, l = 18),
    plot.title = ggplot2::element_text(size = 17, face = "bold",
                                       margin = ggplot2::margin(b = 6)),
    plot.subtitle = ggplot2::element_text(size = 10,
                                          margin = ggplot2::margin(b = 10))
  )

ggplot2::ggsave(
  "exampleCharts/wjp_bump_rankings.png",
  bump_all_plot,
  width = 10,
  height = 6.2,
  dpi = 160,
  bg = "white"
)

bump_highlight_plot <- wjp_bump(
  bump_data,
  target = "rank",
  grouping = "year",
  colors = "country",
  highlight = c("Atlantis", "Narnia"),
  cvec = c("Atlantis" = "#482d8b", "Narnia" = "#2894aa")
) +
  ggplot2::labs(
    title = "Selected country rankings over time",
    subtitle = "Atlantis and Narnia highlighted. Rank 1 is highest. Fictional data"
  ) +
  ggplot2::theme(
    plot.margin = ggplot2::margin(t = 18, r = 40, b = 16, l = 18),
    plot.title = ggplot2::element_text(size = 17, face = "bold",
                                       margin = ggplot2::margin(b = 6)),
    plot.subtitle = ggplot2::element_text(size = 10,
                                          margin = ggplot2::margin(b = 10))
  )

ggplot2::ggsave(
  "exampleCharts/wjp_bump_highlighted.png",
  bump_highlight_plot,
  width = 10,
  height = 6.2,
  dpi = 160,
  bg = "white"
)
