#' Fit the BDLIM model with all 4 patterns of modification
#'
#' @param y A vector of outcomes
#' @param exposure A matrix of exposures with one row for each individual
#' @param covars A matrix or data.frame of covariates, or NULL (the default) for no covariates. This should not include the grouping factor (see group below). This may include factor variables.
#' @param group A vector of group memberships. This should be a factor variable.
#' @param id An optional vector of individual IDs if there are repeated measures or other groupings that a random intercept should be included for. This must be a factor variable.
#' @param df Degrees of freedom for the weight functions
#' @param nits Number of MCMC iterations.
#' @param nburn Number of MCMC iterations to be discarded as burn in. The default is half if the MCMC iterations. This is only used for WAIC in this function but is passed to summary and plot functions and used there.
#' @param nthin Thinning factors for the MCMC. This is only used for WAIC in this function but is passed to summary and plot functions and used there.
#' @param parallel Logical to use parallel computing for 4 models. If TRUE then the min of 4 and number of cores available will be used.
#' @param family Family of model to be used. Supported options are "gaussian" for a normal/Gaussian linear model and "binomial" for a logistic model.
#' @param progress Logical indicating if a progress bar should be shown during MCMC iterations for each model. Default is TRUE. Ignored when parallel = TRUE.
#'
#' @importFrom parallel makeCluster stopCluster clusterExport parLapply detectCores clusterSetRNGStream
#' @importFrom stats complete.cases
#'
#' @return A list of results from each different pattern of modification and model comparison metrics
#' @export
#'
#' @example inst/examples/bdlim_example.R

bdlim4 <- function(
  y,
  exposure,
  covars = NULL,
  group,
  id = NULL,
  df,
  nits,
  nburn = round(nits / 2),
  nthin = 1,
  parallel = FALSE,
  family = "gaussian",
  progress = TRUE
) {
  # make sure MCMC settings and df are valid
  check_mcmc_args(nits, nburn, nthin)
  check_df(df, ncol(exposure))

  # make sure all inputs have one entry per observation
  check_lengths(y, exposure, covars, group, id)

  # make sure group is a factor variable
  # this is redundant with bdlim1 but makes the error message clearer to place here also
  if (!is.factor(group)) {
    stop("group must be a factor variable.")
  }

  # bdlim4 includes patterns with group-specific effects, so needs 2+ groups
  if (length(unique(group[!is.na(group)])) < 2) {
    stop(
      "bdlim4 requires at least 2 groups. For a single group, use bdlim1() ",
      "(or bdlim1_logistic() for binomial outcomes) with w_free = FALSE and ",
      "b_free = FALSE."
    )
  }

  # bdlim4 also needs 2+ groups among observations without missing values
  complete <- complete.cases(y, exposure, group)
  if (!is.null(covars)) {
    complete <- complete & complete.cases(covars)
  }
  if (!is.null(id)) {
    complete <- complete & complete.cases(id)
  }
  if (length(unique(group[complete])) < 2) {
    stop(
      "Only one group remains after removing observations with missing ",
      "values. bdlim4 requires at least 2 groups. Check for missing values, ",
      "or use bdlim1() (or bdlim1_logistic()) with w_free = FALSE and ",
      "b_free = FALSE."
    )
  }

  # make sure id is factor
  if (!is.null(id)) {
    if (!is.factor(id)) {
      stop("id must be a factor variable.")
    }
  }

  # make sure family is supported (case insensitive)
  if (
    !is.character(family) ||
      length(family) != 1 ||
      !(tolower(family) %in% c("gaussian", "binomial"))
  ) {
    stop('family must be "gaussian" or "binomial".')
  }

  # make sure outcome is binary for logistic models
  if (tolower(family) == "binomial") {
    check_binary_outcome(y)
  }

  # fit each model

  # sequential  - Gaussian
  if (!parallel & toupper(family) == "GAUSSIAN") {
    out <- list()
    message("fitting bw\n")
    out$fit_bw <- bdlim1(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = TRUE,
      b_free = TRUE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting b\n")
    out$fit_b <- bdlim1(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = FALSE,
      b_free = TRUE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting w\n")
    out$fit_w <- bdlim1(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = TRUE,
      b_free = FALSE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting n\n")
    out$fit_n <- bdlim1(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = FALSE,
      b_free = FALSE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
  }

  # parallel - Gaussian
  if (parallel & toupper(family) == "GAUSSIAN") {
    message(
      "Fitting models in parallel with ",
      min(detectCores(), 4),
      " cores.\n"
    )
    cl <- makeCluster(min(detectCores(), 4))
    # stop the cluster when bdlim4 exits, including on error
    on.exit(stopCluster(cl), add = TRUE)
    # seed worker RNG streams from the session RNG so set.seed() makes
    # parallel fits reproducible. The seed is drawn before the call because
    # clusterSetRNGStream() restores the session RNG state on exit.
    worker_seed <- sample.int(.Machine$integer.max, 1)
    clusterSetRNGStream(cl, worker_seed)
    clusterExport(
      cl,
      varlist = c(
        "bdlim1",
        "y",
        "exposure",
        "covars",
        "group",
        "id",
        "df",
        "nits",
        "nburn",
        "nthin"
      ),
      envir = environment()
    )
    out <- parLapply(cl, 1:4, function(mod) {
      bdlim1(
        y = y,
        exposure = exposure,
        covars = covars,
        group = group,
        id = id,
        w_free = c(TRUE, FALSE, TRUE, FALSE)[mod],
        b_free = c(TRUE, TRUE, FALSE, FALSE)[mod],
        df = df,
        nits = nits,
        nburn = nburn,
        nthin = nthin,
        progress = FALSE
      )
    })
    names(out) <- c("fit_bw", "fit_b", "fit_w", "fit_n")
  }

  # sequential  - logistic
  if (!parallel & toupper(family) == "BINOMIAL") {
    out <- list()
    message("fitting bw\n")
    out$fit_bw <- bdlim1_logistic(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = TRUE,
      b_free = TRUE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting b\n")
    out$fit_b <- bdlim1_logistic(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = FALSE,
      b_free = TRUE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting w\n")
    out$fit_w <- bdlim1_logistic(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = TRUE,
      b_free = FALSE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
    message("fitting n\n")
    out$fit_n <- bdlim1_logistic(
      y = y,
      exposure = exposure,
      covars = covars,
      group = group,
      id = id,
      w_free = FALSE,
      b_free = FALSE,
      df = df,
      nits = nits,
      nburn = nburn,
      nthin = nthin,
      progress = progress
    )
  }

  # parallel - logistic
  if (parallel & toupper(family) == "BINOMIAL") {
    message("fitting models in parallel with", min(detectCores(), 4), "cores\n")
    cl <- makeCluster(min(detectCores(), 4))
    # stop the cluster when bdlim4 exits, including on error
    on.exit(stopCluster(cl), add = TRUE)
    # seed worker RNG streams from the session RNG so set.seed() makes
    # parallel fits reproducible. The seed is drawn before the call because
    # clusterSetRNGStream() restores the session RNG state on exit.
    worker_seed <- sample.int(.Machine$integer.max, 1)
    clusterSetRNGStream(cl, worker_seed)
    clusterExport(
      cl,
      varlist = c(
        "bdlim1_logistic",
        "y",
        "exposure",
        "covars",
        "group",
        "id",
        "df",
        "nits",
        "nburn",
        "nthin"
      ),
      envir = environment()
    )
    out <- parLapply(cl, 1:4, function(mod) {
      bdlim1_logistic(
        y = y,
        exposure = exposure,
        covars = covars,
        group = group,
        id = id,
        w_free = c(TRUE, FALSE, TRUE, FALSE)[mod],
        b_free = c(TRUE, TRUE, FALSE, FALSE)[mod],
        df = df,
        nits = nits,
        nburn = nburn,
        nthin = nthin,
        progress = FALSE
      )
    })
    names(out) <- c("fit_bw", "fit_b", "fit_w", "fit_n")
  }


  # likelihood comparison
  out$loglik <- data.frame(
    bw = out$fit_bw$loglik,
    b = out$fit_b$loglik,
    w = out$fit_w$loglik,
    n = out$fit_n$loglik
  )

  out$WAIC <- data.frame(
    bw = out$fit_bw$WAIC$WAIC,
    b = out$fit_b$WAIC$WAIC,
    w = out$fit_w$WAIC$WAIC,
    n = out$fit_n$WAIC$WAIC
  )

  # compile results
  out$nits <- nits
  out$nburn <- nburn
  out$nthin <- nthin
  out$call <- match.call()

  class(out) <- "bdlim4"

  return(out)
}
