#' Plot for Summary of BDLIM
#'
#' @param x An object of class summary.bdlim4.
#' @param ... Not used.
#' @importFrom ggplot2 ggplot aes geom_ribbon geom_line facet_wrap theme_light xlab ylab
#' @importFrom rlang .data
#'
#' @details For binomial models the summary is on the log odds scale. The plot
#'   exponentiates the posterior mean and 95% interval of the distributed lag
#'   function so it is shown on the odds ratio scale.
#'
#' @return An ggplot2 figure.
#' @export
#'
#' @example inst/examples/plot_example.R

plot.summary.bdlim4 <- function(x, ...) {
  dlfun <- x$dlfun
  y_label <- "Estimated distributed lag function"

  # odds ratio scale for binomial models
  if (isTRUE(x$family == "binomial")) {
    dlfun[, c("mean", "q2.5", "q97.5")] <- exp(dlfun[, c("mean", "q2.5", "q97.5")])
    y_label <- "Estimated odds ratio"
  }

  p <- ggplot(
    dlfun,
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
    ylab(y_label) +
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
