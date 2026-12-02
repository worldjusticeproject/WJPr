#' Plot a Bump Chart following WJP style guidelines
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' `wjp_bump()` shows rank changes across time. Each line represents a country
#' or other entity; rank 1 is placed at the top. Optional highlighting can
#' emphasize one or more entities while the others remain muted.
#'
#' @param data Data frame containing one row per entity and time point.
#' @param target String. Column name containing positive integer ranks, where 1
#'   is the highest rank.
#' @param grouping String. Column name containing numeric time values such as
#'   years. Numeric text values are accepted.
#' @param colors String. Column name identifying each country or entity.
#' @param cvec Optional named vector of line colors. When `highlight` is used,
#'   the vector may include only highlighted entities. Defaults to WJP colors.
#' @param highlight Optional character vector of entity names to emphasize.
#'   Other entities are shown in gray.
#' @param labels Optional column name containing endpoint labels. If `NULL`,
#'   the entity names from `colors` are used.
#' @param ptheme ggplot theme to apply. Default is [WJP_theme()].
#'
#' @section Example charts:
#' A multi-country ranking with every line colored by the WJP palette.
#'
#' \figure{wjp_bump_rankings.png}{options: style='width:100\%' alt='WJP bump chart showing rank changes among fictional countries across four index years.'}
#'
#' The same type of ranking with selected countries highlighted.
#'
#' \figure{wjp_bump_highlighted.png}{options: style='width:100\%' alt='WJP bump chart highlighting two fictional countries while other rankings are muted.'}
#'
#' @return A ggplot object.
#' @export
#'
#' @examples
#' # Always load the WJP fonts
#' wjp_fonts()
#'
#' bump_data <- data.frame(
#'   year = rep(c(2012, 2016, 2020, 2024), each = 5),
#'   country = rep(c("Atlantis", "Narnia", "Neverland", "El Dorado", "Oz"), 4),
#'   rank = c(
#'     1, 2, 3, 4, 5, 2, 1, 4, 3, 5,
#'     3, 2, 1, 4, 5, 2, 3, 1, 5, 4
#'   )
#' )
#' bump_plot <- wjp_bump(
#'   bump_data, target = "rank", grouping = "year", colors = "country"
#' )
#'
wjp_bump <- function(data,
                     target,
                     grouping,
                     colors,
                     cvec = NULL,
                     highlight = NULL,
                     labels = NULL,
                     ptheme = WJP_theme()) {
  if (!is.data.frame(data) || nrow(data) == 0) {
    stop("`data` must be a non-empty data frame.", call. = FALSE)
  }
  column_names <- c(target, grouping, colors, labels)
  column_names <- column_names[!vapply(column_names, is.null, logical(1))]
  if (any(!vapply(column_names, function(x) {
    is.character(x) && length(x) == 1 && x %in% names(data)
  }, logical(1)))) {
    stop("`target`, `grouping`, `colors`, and `labels` must name columns in `data`.",
         call. = FALSE)
  }
  rank_values <- data[[target]]
  if (!is.numeric(rank_values) || any(!is.finite(rank_values)) ||
      any(rank_values < 1) || any(rank_values != floor(rank_values))) {
    stop("`target` must contain positive integer ranks.", call. = FALSE)
  }

  time_values <- data[[grouping]]
  if (!is.numeric(time_values)) {
    time_values <- suppressWarnings(as.numeric(as.character(time_values)))
    if (anyNA(time_values)) {
      stop("`grouping` must contain numeric time values (e.g., years).",
           call. = FALSE)
    }
  }
  entity_values <- as.character(data[[colors]])
  if (anyNA(entity_values) || any(!nzchar(entity_values))) {
    stop("`colors` must contain non-empty entity names.", call. = FALSE)
  }
  if (anyDuplicated(data.frame(entity = entity_values, time = time_values))) {
    stop("Each entity can have only one rank per time point.", call. = FALSE)
  }
  if (length(unique(time_values)) < 2) {
    stop("`grouping` must contain at least two time points.", call. = FALSE)
  }

  plot_data <- data.frame(
    year = time_values,
    rank = rank_values,
    entity = entity_values,
    label = if (is.null(labels)) entity_values else as.character(data[[labels]])
  )
  plot_data <- plot_data[order(plot_data$entity, plot_data$year), , drop = FALSE]
  if (anyNA(plot_data$label)) {
    stop("`labels` cannot contain missing endpoint labels.", call. = FALSE)
  }
  end_data <- plot_data[!duplicated(plot_data$entity, fromLast = TRUE), , drop = FALSE]
  if (is.null(highlight)) {
    highlighted <- unique(plot_data$entity)
    other_color <- NULL
  } else {
    highlighted <- unique(as.character(highlight))
    unknown <- setdiff(highlighted, unique(plot_data$entity))
    if (length(unknown)) {
      stop("Every value in `highlight` must appear in the `colors` column.",
           call. = FALSE)
    }
    other_color <- "#B8B8B8"
  }
  if (is.null(cvec)) {
    cvec <- stats::setNames(wjp_palette(length(highlighted)), highlighted)
  }
  if (is.null(names(cvec)) || any(!highlighted %in% names(cvec))) {
    stop("`cvec` must be a named color vector with an entry for each highlighted entity.",
         call. = FALSE)
  }
  entities <- unique(plot_data$entity)
  if (is.null(other_color)) {
    color_values <- stats::setNames(cvec[entities], entities)
  } else {
    color_values <- stats::setNames(rep(other_color, length(entities)), entities)
    color_values[highlighted] <- cvec[highlighted]
  }

  time_breaks <- sort(unique(plot_data$year))
  year_spacing <- if (length(time_breaks) > 1) min(diff(time_breaks)) else 1
  max_rank <- max(plot_data$rank)

  ggplot2::ggplot(plot_data,
                  ggplot2::aes(x = .data$year, y = .data$rank,
                               color = .data$entity, group = .data$entity)) +
    ggplot2::geom_line(linewidth = 1.1, lineend = "round") +
    ggplot2::geom_point(size = 2.4) +
    ggplot2::geom_text(
      data = end_data,
      ggplot2::aes(x = .data$year + year_spacing * 0.06,
                   label = .data$label),
      hjust = 0, family = wjp_font_family(), fontface = "bold",
      size = 3.2, show.legend = FALSE
    ) +
    ggplot2::scale_color_manual(values = color_values, guide = "none") +
    ggplot2::scale_x_continuous(
      breaks = time_breaks,
      limits = c(min(time_breaks), max(time_breaks) + year_spacing * 0.8),
      expand = c(0, 0)
    ) +
    ggplot2::scale_y_reverse(
      breaks = unique(c(seq.int(1, max_rank, by = max(1, ceiling(max_rank / 10))),
                        max_rank)),
      limits = c(max_rank + 0.55, 0.45),
      expand = c(0, 0)
    ) +
    ggplot2::labs(x = NULL, y = "Rank") +
    ptheme +
    ggplot2::theme(
      legend.position = "none",
      plot.margin = ggplot2::margin(t = 12, r = 18, b = 10, l = 12),
      panel.grid.major.y = ggplot2::element_line(
        colour = "#E5E5E5", linewidth = 0.3, linetype = "solid"
      ),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank()
    )
}
