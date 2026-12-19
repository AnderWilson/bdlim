# Changelog

## bdlim 0.6.0

CRAN release: 2026-12-18

Bug fixes:

1.  [`bdlim1()`](https://anderwilson.github.io/bdlim/reference/bdlim1.md),
    [`bdlim1_logistic()`](https://anderwilson.github.io/bdlim/reference/bdlim1_logistic.md)
    and
    [`bdlim4()`](https://anderwilson.github.io/bdlim/reference/bdlim4.md)
    have bug fixes to handle missing data in the outcome, exposures,
    covariates or `id`. This avoids situations where the model
    previously failed. It accounts for unused levels in `group` and
    includes more checks of inputs.

2.  Fix bug in progress bar display.

3.  [`summary()`](https://rdrr.io/r/base/summary.html) now works on
    [`bdlim1_logistic()`](https://anderwilson.github.io/bdlim/reference/bdlim1_logistic.md)
    fits.

4.  Fix bug in sd calculation in
    [`summary()`](https://rdrr.io/r/base/summary.html).

5.  Fix WAIC for
    [`bdlim1_logistic()`](https://anderwilson.github.io/bdlim/reference/bdlim1_logistic.md)
    and `bdlim4(family = "binomial")`. Binomial WAIC comparisons from
    earlier versions should be rerun.

6.  Fix models with a random intercept (`id`) and group-specific effects
    or weight functions (patterns bw, b and w). Previous versions
    confused group membership and random effect indicator variables in
    the design matrix.

Changes:

For binomial models, [`summary()`](https://rdrr.io/r/base/summary.html)
now reports estimates on the log odds scale.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) shows the
distributed lag function on the odds ratio scale.

Improve checking of inputs and messages throughout the package.

## bdlim 0.5.0

CRAN release: 2025-06-11

Minor updates to allow for summary and plot.summary functions to work
with bdlim1 objects. Now the bdlim1 model can be run to fit a single
modification pattern and the same summary and plot functions apply.

The function bdlim1 now works with a only one group. This fits a
Bayesian distributed lag model without modification.

Add new function getw to extract the posterior sample of the weight
function from a bdlim1 object.

## bdlim 0.4.3

Patch to remove dependencies on dplyr and tidyr.

## bdlim 0.4.2

CRAN release: 2024-06-12

Bug fixes: 1) fix handling of missing data to avoid failing. 2) allow
for different numbers of repeated measures of exposure by removing on
instance of a hard coded number.

Minor updates to documentation.

## bdlim 0.4.1

CRAN release: 2024-05-22

First CRAN release.

## bdlim 0.3.1

Update documentation.

## bdlim 0.3.0

Add logistic regression. The family parameter controls this (choices
“gaussian” or “binomial”). Some minor bug fixes related to naming of
group variable.

## bdlim 0.2.1

Swap order of exposures in design matrix.

## bdlim 0.2.0

Initial release on GitHub.
