#' Plot for Summary of BDLIM
#'
#' @param x An object of class summary.bdlim4.
#' @param ... Not used.
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_line facet_wrap theme_light xlab ylab
#' @importFrom rlang .data
#'
#' @return An ggplot2 figure.
#' @export
#'
#' @example inst/examples/plot_example.R

plot.summary.bdlim4 <- function(x, ...) {
  p <- ggplot(
    x$dlfun,
    aes(
      x = .data$time,
      y = .data$mean,
      ymin = .data$q2.5,
      ymax = .data$q97.5
    )
  ) +
    geom_ribbon(color = "grey70", fill = "grey70") +
    geom_line() +
    facet_wrap(~group) +
    theme_light() +
    ylab("Estimated distributed lag function") +
    xlab("Exposure time")

  return(p)
}


#' Plot for Summary of BDLIM (summary.bdlim1 version)
#'
#' @param x An object of class summary.bdlim1.
#' @param ... Not used.
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_line facet_wrap theme_light xlab ylab
#' @importFrom rlang .data
#'
#' @return An ggplot2 figure.
#' @export
#'
#' @example inst/examples/plot_example.R

plot.summary.bdlim1 <- function(x, ...) {
  p <- plot.summary.bdlim4(x, ...)

  return(p)
}
