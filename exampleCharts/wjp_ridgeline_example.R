# Example PNG for wjp_ridgeline(). Scores are fictional.
wjp_fonts()

ridgeline_data <- data.frame(
  region = "North",
  score = c(42, 47, 51, 55, 58, 59, 61, 63, 65, 67, 70, 74, 78, 82)
)

ridgeline_plot <- wjp_ridgeline(
  ridgeline_data,
  target = "score",
  grouping = "region"
) +
  ggplot2::labs(
    title = "Score distribution in the North region",
    subtitle = "Fictional respondent scores - shared 0-100 scale",
    caption = "Illustrative data"
  ) +
  ggplot2::theme(
    plot.margin = ggplot2::margin(t = 18, r = 24, b = 16, l = 18),
    plot.title = ggplot2::element_text(size = 17, face = "bold",
                                       margin = ggplot2::margin(b = 6)),
    plot.subtitle = ggplot2::element_text(size = 10,
                                          margin = ggplot2::margin(b = 10)),
    plot.caption = ggplot2::element_text(size = 8,
                                         margin = ggplot2::margin(t = 8))
  )

ggplot2::ggsave(
  "exampleCharts/wjp_ridgeline_one_region.png",
  ridgeline_plot,
  width = 10,
  height = 5.8,
  dpi = 160,
  bg = "white"
)
