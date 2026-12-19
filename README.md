
<!-- README.md is generated from README.Rmd. Please edit that file. -->

# bdlim <a href="https://anderwilson.github.io/bdlim/"><img src="man/figures/logo.png" align="right" height="138" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/AnderWilson/bdlim/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/AnderWilson/bdlim/actions/workflows/R-CMD-check.yaml)
[![CRAN
status](https://www.r-pkg.org/badges/version/bdlim)](https://CRAN.R-project.org/package=bdlim)
[![Downloads](https://cranlogs.r-pkg.org/badges/bdlim)](https://CRAN.R-project.org/package=bdlim)
<!-- badges: end -->

## Overview

**bdlim** is an R package that implements Bayesian distributed lag
interaction models (BDLIMs). It replaces the BDLIM code in the earlier
**regimes** package. Background on the model can be found in:

- Wilson A, Chiu YM, Hsu HL, Wright RO, Wright RJ, Coull BA (2017).
  “Bayesian distributed lag interaction models to identify perinatal
  windows of vulnerability in children’s health.” *Biostatistics*,
  *18*(3), 537–552. ([DOI:
  10.1093/biostatistics/kxx002](https://doi.org/10.1093/biostatistics/kxx002),
  [arXiv preprint](https://arxiv.org/abs/1612.05800))

In short, BDLIM estimates a distributed lag model (DLM) with
modification by a single categorical variable. The categorical variable
can be binary or have more than two levels, but BDLIM is not advised
when there are a large number of categories.

This package includes several improvements over the previous software.
Many of these improvements come from user feedback and more experience
applying BDLIM to multiple datasets. These include:

- Simpler syntax
- Removed hyperparameter settings that are no longer recommended
- Faster with options for parallel implementation
- Summary and plot functions that provide more intuitive results

## Installation

The package can be installed from
[CRAN](https://CRAN.R-project.org/package=bdlim) with the following
code.

``` r
install.packages("bdlim")
```

Alternatively, it can be installed from GitHub using the code below.

``` r
remotes::install_github("anderwilson/bdlim")
```

## Quick start

The example below uses the simulated birth data `sbd_bdlim` included in
the package. The outcome is a birth weight for gestational age z-score,
the exposure is weekly PM2.5 over 37 weeks of gestation, and the effect
of exposure is allowed to vary by child sex.

``` r
library(bdlim)

set.seed(1234)
fit <- bdlim4(
  y        = sbd_bdlim$bwgaz,
  exposure = sbd_bdlim[, paste0("pm25_", 1:37)],
  covars   = sbd_bdlim[, c("MomPriorBMI", "MomAge", "race", "Hispanic",
                           "EstMonthConcept", "EstYearConcept")],
  group    = as.factor(sbd_bdlim$ChildSex),
  df       = 5,
  nits     = 5000,
  parallel = TRUE
)
```

Printing the fit shows the posterior probability and WAIC for each
pattern of modification (described below).

``` r
fit
```

The `summary()` function gives cumulative effect estimates for each
group.

``` r
sfit <- summary(fit)
sfit
```

The `plot()` function shows the estimated distributed lag function for
each group. It returns a ggplot object that can be modified.

``` r
plot(sfit)
```

<img src="man/figures/README-plot-1.png" alt="" width="100%" />

More detail on using the package:

- The model probabilities from `print` or `summary` indicate which
  pattern of heterogeneity is best supported by the data.
- Cumulative effect estimates are provided in the `summary` function
  output.
- The `plot` function shows estimated distributed lag functions for each
  group. See the help file example for `plot.summary.bdlim4` for an
  example that modifies the plot.
- Estimates of the distributed lag functions are available in the
  summary object but are not printed in the console. See the help file
  for `summary.bdlim4` for an example.
- `parallel = TRUE` fits the four patterns at the same time on up to 4
  cores (fewer if fewer are available). The progress bar is turned off
  in this mode. The examples in the help files do not use parallel
  implementation.

A vignette can be accessed at
[anderwilson.github.io/bdlim/articles/bdlim.html](https://anderwilson.github.io/bdlim/articles/bdlim.html).

## Patterns of modification

BDLIM writes the distributed lag function for each group as an effect
size (`b`) times a weight function (`w`) that describes when exposure
matters. `bdlim4()` fits four patterns of modification and compares
them:

| Pattern | Effect size (`b`) | Weight function (`w`) | Meaning |
|----|----|----|----|
| `bw` | group-specific | group-specific | Groups differ in both how big the effect is and when it happens |
| `b` | group-specific | shared | Same window of vulnerability, different effect size |
| `w` | shared | group-specific | Same total effect, different timing |
| `n` | shared | shared | No modification |

`bdlim1()` fits a single pattern, chosen with the `b_free` and `w_free`
arguments.

## Related packages

If you are instead interested in a DLM with modification by a single
continuous variable, see the
[`dlim`](https://CRAN.R-project.org/package=dlim) package (website
[here](https://ddemateis.github.io/dlim/)). If you are interested in
distributed lag models with heterogeneity by multiple modifiers, see the
heterogeneous distributed lag model in the
[`dlmtree`](https://danielmork.github.io/dlmtree/) package.

## Citation

If you use bdlim, please cite Wilson et al. (2017), listed above. Run
`citation("bdlim")` in R for the full citation of the paper and the
package.

## Getting help

Please report bugs or request features at
[github.com/AnderWilson/bdlim/issues](https://github.com/AnderWilson/bdlim/issues).
