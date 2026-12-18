# TRUE if x is a single, non-missing whole number.
#' @noRd
is_whole <- function(x) {
  is.numeric(x) && length(x) == 1 && !is.na(x) && x == round(x)
}


# Check MCMC iteration settings shared by bdlim1, bdlim1_logistic and bdlim4.
# Stops with a clear message before any MCMC is run.
#' @noRd
check_mcmc_args <- function(nits, nburn, nthin) {
  if (!is_whole(nits) || nits < 1) {
    stop("nits must be a positive whole number.", call. = FALSE)
  }
  if (!is_whole(nburn) || nburn < 0 || nburn >= nits) {
    stop("nburn must be a whole number from 0 to nits - 1.", call. = FALSE)
  }
  if (!is_whole(nthin) || nthin < 1) {
    stop("nthin must be a positive whole number.", call. = FALSE)
  }

  # number of iterations kept after burn-in and thinning
  n_keep <- length(seq(nburn + 1, nits, by = nthin))
  if (n_keep < 2) {
    stop(
      "Only ",
      n_keep,
      " MCMC iteration would be kept after burn-in and thinning. ",
      "Increase nits or decrease nburn or nthin.",
      call. = FALSE
    )
  }
}


# Check that the outcome for a binomial model is coded 0/1 (or TRUE/FALSE)
# and contains both values. Missing values are allowed and removed later.
#' @noRd
check_binary_outcome <- function(y) {
  y_obs <- y[!is.na(y)]
  if (!(is.numeric(y) || is.logical(y)) || !all(y_obs %in% c(0, 1))) {
    stop(
      "For binomial models, y must be coded 0/1 (or TRUE/FALSE).",
      call. = FALSE
    )
  }
  if (length(unique(y_obs)) < 2) {
    stop("For binomial models, y must contain both 0 and 1.", call. = FALSE)
  }
}


# Check covariate names. The outcome, group, exposures and id use internal
# names starting with ".bdlim_", so covariates cannot use that prefix.
#' @noRd
check_covar_names <- function(covars) {
  if (is.null(covars)) {
    return(invisible(NULL))
  }
  nm <- colnames(covars)
  if (any(startsWith(nm, ".bdlim_"))) {
    stop(
      "covars cannot have column names starting with '.bdlim_'. ",
      "Please rename them.",
      call. = FALSE
    )
  }
  if (anyDuplicated(nm)) {
    stop(
      "covars has duplicated column names: ",
      paste(unique(nm[duplicated(nm)]), collapse = ", "),
      ". Please rename them.",
      call. = FALSE
    )
  }
}


# Check degrees of freedom for the weight function basis. The natural spline
# basis with an intercept needs at least 2 df and at most one per exposure time.
#' @noRd
check_df <- function(df, n_times) {
  if (!is_whole(df) || df < 2 || df > n_times) {
    stop(
      "df must be a whole number from 2 to the number of exposure times (",
      n_times,
      ").",
      call. = FALSE
    )
  }
}


# Check that y, exposure, covars, group and id all have one entry per
# observation. Without this, R silently recycles shorter inputs.
#' @noRd
check_lengths <- function(y, exposure, covars, group, id) {
  n <- NROW(y)
  sizes <- c(
    exposure = NROW(exposure),
    group = NROW(group),
    covars = if (is.null(covars)) n else NROW(covars),
    id = if (is.null(id)) n else NROW(id)
  )
  bad <- sizes != n
  if (any(bad)) {
    stop(
      "y has length ",
      n,
      " but ",
      paste0(names(sizes)[bad], " has ", sizes[bad], collapse = " and "),
      ". y, exposure, group, covars and id must have one entry (row) per ",
      "observation.",
      call. = FALSE
    )
  }
}
