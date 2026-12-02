#' Plot a Ridgeline Chart following WJP style guidelines
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' `wjp_ridgeline()` shows the distribution of numeric scores for one to three
#' regions. Each region uses the same horizontal 0-100 scale and starts from a
#' shared baseline, making the distributions directly comparable.
#'
#' @param data Data frame containing one score per observation.
#' @param target String. Column name containing numeric scores from 0 to 100.
#' @param grouping String. Column name identifying each region. The input may
#'   contain at most three distinct regions.
#' @param cvec Optional named vector of fill colors, one per region. Defaults to
#'   the WJP palette.
#' @param bandwidth Optional positive number passed as the density bandwidth.
#'   When `NULL`, `stats::density()` selects the bandwidth for each region.
#' @param ptheme ggplot theme to apply. Default is [WJP_theme()].
#'
#' @section Example charts:
#' A single-region distribution with the shared 0-100 score axis.
#'
#' \figure{wjp_ridgeline_one_region.png}{options: style='width:100\%' alt='Single-region WJP ridgeline chart showing a fictional score distribution on a 0 to 100 axis.'}
#'
#' Three regions with overlapping filled ridges, a shared score axis, and no
#' vertical gridlines.
#'
#' \figure{wjp_ridgeline_three_regions.png}{options: style='width:100\%' alt='Three fictional regions shown as overlapping filled ridges on one shared 0 to 100 score axis.'}
#'
#' @return A ggplot object.
#' @export
#'
#' @examples
#' # Always load the WJP fonts
#' wjp_fonts()
#'
#' # Fictional scores in one region
#' ridgeline_data <- data.frame(
#'   region = "North",
#'   score = c(42, 47, 51, 55, 58, 59, 61, 63, 65, 67, 70, 74, 78, 82)
#' )
#' ridgeline_plot <- wjp_ridgeline(
#'   ridgeline_data, target = "score", grouping = "region"
#' )
#'
wjp_ridgeline <- function(data,
                          target,
                          grouping,
                          cvec = NULL,
                          bandwidth = NULL,
                          ptheme = WJP_theme()) {
  if (!is.data.frame(data) || nrow(data) == 0) {
    stop("`data` must be a non-empty data frame.", call. = FALSE)
  }
  if (!is.character(target) || length(target) != 1 ||
      !target %in% names(data)) {
    stop("`target` must name a column in `data`.", call. = FALSE)
  }
  if (!is.character(grouping) || length(grouping) != 1 ||
      !grouping %in% names(data)) {
    stop("`grouping` must name a column in `data`.", call. = FALSE)
  }
  if (!is.numeric(data[[target]])) {
    stop("`target` must contain numeric scores from 0 to 100.", call. = FALSE)
  }
  if (any(data[[target]] < 0 | data[[target]] > 100, na.rm = TRUE)) {
    stop("All non-missing `target` values must be between 0 and 100.",
         call. = FALSE)
  }
  if (!is.null(bandwidth) && (!is.numeric(bandwidth) || length(bandwidth) != 1 ||
                              !is.finite(bandwidth) || bandwidth <= 0)) {
    stop("`bandwidth` must be NULL or one positive finite number.",
         call. = FALSE)
  }

  region_values <- unique(as.character(data[[grouping]][!is.na(data[[grouping]])]))
  if (length(region_values) == 0) {
    stop("`grouping` must contain at least one non-missing region.",
         call. = FALSE)
  }
  if (length(region_values) > 3) {
    stop("`wjp_ridgeline()` supports at most three regions.", call. = FALSE)
  }

  data <- data.frame(
    score = data[[target]],
    region = factor(as.character(data[[grouping]]), levels = region_values)
  )
  data <- data[is.finite(data$score) & !is.na(data$region), , drop = FALSE]
  if (nrow(data) == 0) {
    stop("`data` must contain at least one non-missing score.", call. = FALSE)
  }

  density_data <- lapply(region_values, function(region_name) {
    scores <- data$score[data$region == region_name]
    scores <- scores[is.finite(scores)]
    if (length(scores) < 2 || length(unique(scores)) < 2) {
      stop("Each region needs at least two distinct, non-missing scores.",
           call. = FALSE)
    }
    estimate <- stats::density(
      scores,
      bw = if (is.null(bandwidth)) "nrd0" else bandwidth,
      from = 0,
      to = 100,
      n = 512,
      cut = 0
    )
    baseline <- length(region_values) - match(region_name, region_values) + 1
    data.frame(
      score = estimate$x,
      baseline = baseline,
      ridge = estimate$y / max(estimate$y) * 1.18,
      region = factor(region_name, levels = region_values)
    )
  })
  density_data <- do.call(rbind, density_data)
  # Draw lower ridges first so higher rows remain visible where they overlap.
  density_data <- density_data[order(density_data$baseline), , drop = FALSE]
  density_data$top <- density_data$baseline + density_data$ridge

  if (is.null(cvec)) {
    cvec <- stats::setNames(wjp_palette(length(region_values)), region_values)
  }
  if (is.null(names(cvec)) || any(!region_values %in% names(cvec))) {
    stop("`cvec` must be a named color vector with an entry for every region.",
         call. = FALSE)
  }

  outline_color <- if (length(region_values) > 1) {
    "white"
  } else {
    unname(cvec[region_values])
  }

  ggplot2::ggplot(density_data,
                  ggplot2::aes(x = .data$score, y = .data$top,
                               fill = .data$region,
                               group = .data$region)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$baseline,
                                     ymax = .data$top),
                         alpha = 0.92, color = NA) +
    ggplot2::geom_line(linewidth = 0.8, color = outline_color,
                       show.legend = FALSE) +
    ggplot2::scale_fill_manual(values = cvec[region_values], breaks = region_values,
                               name = NULL) +
    ggplot2::scale_x_continuous(
      limits = c(0, 100), breaks = seq(0, 100, 20),
      labels = paste0(seq(0, 100, 20), "%"), expand = c(0, 0)
    ) +
    ggplot2::scale_y_continuous(
      breaks = rev(seq_along(region_values)),
      labels = region_values,
      limits = c(0.5, length(region_values) + 1.3),
      expand = c(0, 0)
    ) +
    ggplot2::labs(x = "Score", y = NULL, fill = NULL) +
    ptheme +
    ggplot2::theme(
      legend.position = "none",
      plot.margin = ggplot2::margin(t = 12, r = 16, b = 10, l = 12),
      panel.grid.major.y = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      axis.ticks.y = ggplot2::element_blank(),
      axis.line.x = ggplot2::element_line(colour = "#524F4C", linewidth = 0.4),
      axis.line.y = ggplot2::element_blank()
    )
}
