# bdlim 0.5.1

Bug fixes:

1) `bdlim1()`, `bdlim1_logistic()` and `bdlim4()` have bug fixes to handle missing data in the outcome, exposures, covariates or `id`. This avoids situations where the model previously failed. It accounts for unused levels in `group` and includes more checks of inputs.

2) Fix bug in progress bar display.

3) `summary()` now works on `bdlim1_logistic()` fits.

4) Fix bug in sd calculation in `summary()`.

5) For binomial models, `pr_gr0` in summaries is now the posterior probability that the odds ratio is greater than 1. 

6) Fix WAIC for `bdlim1_logistic()` and `bdlim4(family = "binomial")`. Binomial WAIC comparisons from earlier versions should be rerun.

7) Fix models with a random intercept (`id`) and group-specific effects or weight functions (patterns bw, b and w). Previous versions confused group membership and random effect indicator variables in the design matrix.

Changes:

For binomial models, `summary()` now reports estimates on the log odds scale. `plot()` shows the distributed lag function on the odds ratio scale.



# bdlim 0.5.0

Minor updates to allow for summary and plot.summary functions to work with bdlim1 objects. Now the bdlim1 model can be run to fit a single modification pattern and the same summary and plot functions apply.

The function bdlim1 now works with a only one group. This fits a Bayesian distributed lag model without modification.

Add new function getw to extract the posterior sample of the weight function from a bdlim1 object.

# bdlim 0.4.3

Patch to remove dependencies on dplyr and tidyr.

# bdlim 0.4.2

Bug fixes: 1) fix handling of missing data to avoid failing. 2) allow for different numbers of repeated measures of exposure by removing on instance of a hard coded number. 

Minor updates to documentation.

# bdlim 0.4.1

First CRAN release.

# bdlim 0.3.1

Update documentation.

# bdlim 0.3.0

Add logistic regression. The family parameter controls this (choices "gaussian" or "binomial"). Some minor bug fixes related to naming of group variable.

# bdlim 0.2.1

Swap order of exposures in design matrix.

# bdlim 0.2.0

Initial release on GitHub.
