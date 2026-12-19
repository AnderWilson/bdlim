# Summary for bdlim1

Summary for bdlim1

## Usage

``` r
# S3 method for class 'bdlim1'
summary(object, ...)
```

## Arguments

- object:

  An object of class bdlim1.

- ...:

  Not used.

## Value

An object of class summary.bdlim1. Column pr_gr0 is the posterior
probability that the parameter is greater than 0. For binomial models,
estimates are on the log odds scale (log odds ratios for the exposure
effects), so pr_gr0 is the posterior probability that the odds ratio is
greater than 1. Use plot() to view the distributed lag function on the
odds ratio scale.
