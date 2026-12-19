# Getting started with bdlim

This article walks through an example analysis with **bdlim** using the
simulated birth data `sbd_bdlim` included in the package. The outcome
and covariates are simulated, but the weekly PM2.5 exposures are real,
so the exposure data have a realistic correlation structure. The outcome
is a birth weight for gestational age z-score, and the analysis asks
whether the effect of PM2.5 exposure during pregnancy differs by child
sex.

## Install and load package

The package can be installed from CRAN with the command:

``` r

install.packages("bdlim")
```

Alternatively, the development version can be installed from GitHub with
the command:

``` r

remotes::install_github("anderwilson/bdlim")
```

``` r

# load package
library(bdlim)
#> This is bdlim 0.6.0.
#>  - For details see help(`bdlim-package`) or https://anderwilson.github.io/bdlim/.
#>  - A vignette is available at https://anderwilson.github.io/bdlim/articles/.
```

## Patterns of modification

BDLIM writes the distributed lag function for each group as an effect
size (`b`) times a weight function (`w`) that describes when exposure
matters.
[`bdlim4()`](https://anderwilson.github.io/bdlim/reference/bdlim4.md)
fits four patterns of modification and compares them:

| Pattern | Effect size (`b`) | Weight function (`w`) | Meaning |
|----|----|----|----|
| `bw` | group-specific | group-specific | Groups differ in both how big the effect is and when it happens |
| `b` | group-specific | shared | Same window of vulnerability, different effect size |
| `w` | shared | group-specific | Same total effect, different timing |
| `n` | shared | shared | No modification |

Throughout this article, BDLIM-bw refers to the model with the `bw`
pattern, and so on.

## Fit model

The code chunk below fits the model. This uses 5000 iterations and keeps
every iteration after burn in, for a posterior sample of 2500. In
practice, use more iterations. See comments below on convergence and
choosing the number of iterations. More iterations takes longer. This
can be partially offset by using parallel computing. The BDLIM fits and
compares 4 models. Setting `parallel=TRUE` will run those four models in
parallel. This reduces the computation time by 2-4 fold. If you have at
least 4 cores on your computer (and you almost certainly do) it is
advised to use parallel computing.

``` r

# set seed so we get same results when rerunning
set.seed(1234)

# fit model
fit_sex <- bdlim4(
  y = sbd_bdlim$bwgaz,
  exposure = sbd_bdlim[,paste0("pm25_",1:37)],
  covars = sbd_bdlim[,c("MomPriorBMI","MomAge","race","Hispanic",
                                   "EstMonthConcept","EstYearConcept")],
  group = as.factor(sbd_bdlim$ChildSex),
  df = 5,
  nits = 5000,
  nthin = 1,
  parallel = FALSE,
  progress = FALSE
)
#> fitting bw
#> fitting b
#> fitting w
#> fitting n
```

This will return an object of class `bdlim4` that contains the posterior
sample from all four models.

## View results

Next step is to view the results. First, we can compare model fits for
the four patterns of modification. In this case the BDLIM-bw model had
the highest posterior model probability. We will use that model as our
primary model.

``` r

fit_sex
#> 
#> Call:
#> bdlim4(y = sbd_bdlim$bwgaz, exposure = sbd_bdlim[, paste0("pm25_", 
#>     1:37)], covars = sbd_bdlim[, c("MomPriorBMI", "MomAge", "race", 
#>     "Hispanic", "EstMonthConcept", "EstYearConcept")], group = as.factor(sbd_bdlim$ChildSex), 
#>     df = 5, nits = 5000, nthin = 1, parallel = FALSE, progress = FALSE)
#> 
#> Modification pattern probabilities (higher is better fit):
#>   *bw*      b      w      n 
#> 0.5652 0.3180 0.1168 0.0000 
#> 
#> Modification pattern WAIC (lower is better fit):
#>       *bw*        b        w        n
#> 1 1634.265 1637.613 1644.935 1656.069
#> 
#> Note: Model probabilities tend to favor more complex models compared to WAIC. It is recommended to use model probabilities for selecting the modification pattern and WAIC to compare degrees of freedom for the weight function.
```

Next, the summary allows us to view some model output and make the
calculations needed to view plots. The summary function automatically
reports results for the best fitting model (BDLIM-bw in this case). The
key elements of the summary function are:

- model fit statistics: posterior model probabilities and WAIC.
  Posterior model probabilities are used to determine which pattern of
  modification is best supported by the data. WAIC is used to compare
  other hyperparameters, mainly df used for the spline basis.
- posterior summary of the cumulative effect: The posterior mean,
  standard deviation, and credible intervals are provided for each
  group. These are provided even when there are no between-group
  differences. The column `pr_gr0` is the posterior probability that the
  effect is greater than 0. For binomial models, it is the posterior
  probability that the odds ratio is greater than 1.
- posterior summary of covariate regression coefficients: The posterior
  mean, standard deviation, and credible intervals are provided for the
  regression coefficients for all covariates and the group-specific
  intercepts.

``` r

sfit_sex <- summary(fit_sex)
sfit_sex
#> 
#> Call:
#> bdlim4(y = sbd_bdlim$bwgaz, exposure = sbd_bdlim[, paste0("pm25_", 
#>     1:37)], covars = sbd_bdlim[, c("MomPriorBMI", "MomAge", "race", 
#>     "Hispanic", "EstMonthConcept", "EstYearConcept")], group = as.factor(sbd_bdlim$ChildSex), 
#>     df = 5, nits = 5000, nthin = 1, parallel = FALSE, progress = FALSE)
#> 
#> 
#> Model fit statistics:
#>   *bw*      b      w      n 
#> 0.5652 0.3180 0.1168 0.0000 
#> 
#> 
#> Estimated cumulative effects:
#>  group        mean      median         sd       q2.5      q97.5 pr_gr0
#>      F -0.02378022 -0.01808382 0.06632630 -0.1571705  0.1134119 0.3432
#>      M -0.43156134 -0.43107701 0.08525104 -0.5976960 -0.2725934 0.0000
#> 
#> 
#> Estimated covariate regression coefficients:
#>                 name         mean       median          sd         q2.5
#>           interceptF  5.528182540  5.516583952 6.320614892 -6.862402396
#>           interceptM  5.858474737  5.938824077 6.331855231 -6.560963499
#>          MomPriorBMI -0.015869717 -0.015813401 0.003190285 -0.022140299
#>               MomAge  0.001100842  0.001069355 0.003114573 -0.004877867
#>          raceAsianPI -0.017636781 -0.013315092 0.173683318 -0.351915779
#>            raceBlack -0.100775164 -0.102596791 0.177544861 -0.451211220
#>            racewhite -0.047212062 -0.043634013 0.166021566 -0.382409168
#>  HispanicNonHispanic  0.255528582  0.254331668 0.038896825  0.179206224
#>     EstMonthConcept2 -0.154111890 -0.154193337 0.095794753 -0.345225501
#>     EstMonthConcept3 -0.100965120 -0.099169987 0.095176625 -0.287668900
#>     EstMonthConcept4 -0.168093373 -0.168998551 0.095628069 -0.360628304
#>     EstMonthConcept5 -0.098538932 -0.100169180 0.088444759 -0.268863366
#>     EstMonthConcept6 -0.189201816 -0.187563058 0.085148227 -0.354591665
#>     EstMonthConcept7 -0.046082566 -0.045116486 0.090103748 -0.229533306
#>     EstMonthConcept8  0.153345946  0.153481326 0.094789203 -0.033252960
#>     EstMonthConcept9  0.325770318  0.324339497 0.092253416  0.146501624
#>    EstMonthConcept10  0.429339541  0.430610308 0.100509836  0.232647343
#>    EstMonthConcept11  0.233324592  0.233878207 0.090283870  0.060937037
#>    EstMonthConcept12  0.079691519  0.080615666 0.082801759 -0.084049965
#>       EstYearConcept -0.002036042 -0.002031209 0.003135884 -0.008048900
#>         q97.5 pr_gr0
#>  17.834755634 0.8096
#>  18.189872208 0.8232
#>  -0.009432067 0.0000
#>   0.007103867 0.6376
#>   0.314291437 0.4708
#>   0.251129543 0.2888
#>   0.269056088 0.3916
#>   0.331984390 1.0000
#>   0.035224435 0.0508
#>   0.083098768 0.1504
#>   0.018231629 0.0392
#>   0.071349006 0.1376
#>  -0.021396059 0.0124
#>   0.124872306 0.3064
#>   0.336316594 0.9488
#>   0.505483675 1.0000
#>   0.620897398 1.0000
#>   0.411234269 0.9944
#>   0.240095285 0.8316
#>   0.004176736 0.2596
#> 
#> 
#> BDLIM fit on 1000 observations. Estimated residual standard deviation is 0.541 (0.517,0.565). WAIC is 1634.265.
#> 
#> Use `plot()` on the summary.bdlim4 object to view estimated distributed lag functions. The `dlfun` object in the summary object contains estimates of the lag functions.
```

Finally, we can plot the results. The plots show the estimated
distributed lag function for each group. This is interpreted as the
effect of a one unit change in exposure at a single time point while
holding everything else constant.

``` r

plot(sfit_sex)
```

![](bdlim_files/figure-html/plot-1.png)

By default, [`summary()`](https://rdrr.io/r/base/summary.html) reports
the best fitting pattern. Use the `model` argument to view results for a
different pattern. The options are `"bw"`, `"b"`, `"w"` and `"n"`. This
is useful when two patterns have similar posterior model probabilities.
The code below finds the pattern with the second highest posterior model
probability (BDLIM-b in this case) and shows its cumulative effects and
distributed lag functions.

``` r

# pattern with the second highest posterior model probability
second <- names(sort(modelcompare(fit_sex), decreasing = TRUE))[2]

sfit_sex_2 <- summary(fit_sex, model = second)
sfit_sex_2$cumulative
#>   group        mean      median         sd       q2.5      q97.5 pr_gr0
#> 1     F -0.03416753 -0.03344895 0.07545864 -0.1834170  0.1146266 0.3204
#> 2     M -0.47095502 -0.47370173 0.08803117 -0.6372308 -0.2952917 0.0000
plot(sfit_sex_2)
```

![](bdlim_files/figure-html/summary%20other%20model-1.png)

## Check for convergence

Valid inference requires a sufficient posterior sample. There are three
parameters that control the MCMC:

- `nits` is the number of iterations and should be large (20000 -
  100000).
- `nburn` is the number of iterations that should be discarded as burn
  in. This is set to half of the total number of iterations. This can
  generally be left unspecified.
- `nthin` is the thinning factor. The sampler keeps every `nthin`-th
  iteration after the first `nburn` iterations. Ideally, we would like
  to have a decently large posterior sample (e.g. 2000-10000).
  Therefore, we want `(nits-nburn)/nthin` to be equal to something in
  that range.

### Comparing multiple chains

To check for convergence, it is advised that you run the model a few
times with different seeds. Then, compare the results between the runs.
If the results are very similar then it is likely that the model has
converged. If they are different, increase the number of iterations.

### Trace plots

Trace plots can be made from the posterior. For example, a trace plot
from the BDLIM-bw model for 2 times in the distributed lag function for
the first group can be made as shown below.

``` r

# note: the trace plots include all iterations, including the burn in
# (the first half of the iterations by default)
group1 <- fit_sex$fit_bw$names_groups[1]
plot(fit_sex$fit_bw$dlfun[[1]][,10], type="l", las=1,
     main = paste0("BDLIM-bw: distributed lag function at time 10, group ", group1),
     xlab = "Iteration", ylab = "Distributed lag function")
```

![](bdlim_files/figure-html/trace%20plot-1.png)

``` r

plot(fit_sex$fit_bw$dlfun[[1]][,25], type="l", las=1,
     main = paste0("BDLIM-bw: distributed lag function at time 25, group ", group1),
     xlab = "Iteration", ylab = "Distributed lag function")
```

![](bdlim_files/figure-html/trace%20plot-2.png)

Other MCMC diagnostics can be performed by directly using the posterior
sample as illustrated with the trace plot.

## Selecting degrees of freedom

The weight function uses an orthonormal version of a natural spline. The
number of degrees of freedom must be selected with `df`. Generally, the
degrees of freedom are 3, 4, 5, or 6. To select degrees of freedom,
consider fitting models with a few choices. Then compare the WAIC
between models (provided in the summary). A lower WAIC indicates better
model fit. Also visually compare the distributed lag function estimates.

## Improve plots

The graphs provided by the `plot` function are unlikely to be sufficient
for publications or presentations. At a minimum, the axis labels are not
specific enough. There are two ways to improve the graphs.

The first way is to make minor edits to the graph with `ggplot2`. In the
example below, the plot is saved as the object `plt`. Then, a title and
better y-axis label is added.

``` r

library(ggplot2)

# save plot
plt <- plot(sfit_sex)

# edit plot
plt <- plt + ggtitle("My plot with BDLIM") +
  ylab("Estimated expected difference in\nBWGAZ per 1 ug/m3 increase in exposure")

# display new plot
plt
```

![](bdlim_files/figure-html/edit%20plot-1.png)

The second option is to make an entirely new plot from the posterior
estimate obtained from the `summary` function.

``` r

ggplot(sfit_sex$dlfun, aes(x=time, y=mean, ymin=q2.5, ymax=q97.5, color=group, fill=group)) +
  geom_ribbon(color=NA, alpha=.6) + geom_line() +
  theme_light() +
  ggtitle("My plot with BDLIM") +
  ylab("Estimated expected difference in\nBWGAZ per 1 ug/m3 increase in exposure") + 
  xlab("Gestational age (exposure time)")
```

![](bdlim_files/figure-html/new%20plot-1.png)

## Other options

- **Random effects:** A random intercept can be included in the model
  for longitudinal studies or those with other groupings. The `id`
  option should be a factor variable,
  e.g. `bdlim4(..., id = as.factor(subject_id))`. The results will be
  returned in the object and summarized by the summary function.
- **Logistic regression:** For a binary outcome, a logistic regression
  version of the model can be used. This is specified with the option
  `family="binomial"` in the `bdlim4` function. The
  [`summary()`](https://rdrr.io/r/base/summary.html) function reports
  estimates on the log odds scale and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) shows the
  distributed lag function on the odds ratio scale. WAIC for binomial
  models was corrected in version 0.6.0, so binomial WAIC comparisons
  from earlier versions should be rerun.
- **A single pattern of modification:**
  [`bdlim1()`](https://anderwilson.github.io/bdlim/reference/bdlim1.md)
  fits one pattern, chosen with the `b_free` and `w_free` arguments
  ([`bdlim1_logistic()`](https://anderwilson.github.io/bdlim/reference/bdlim1_logistic.md)
  for binary outcomes). With a single group, it fits a Bayesian
  distributed lag model without modification. The same
  [`summary()`](https://rdrr.io/r/base/summary.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) functions
  apply.
- **Weight functions:**
  [`getw()`](https://anderwilson.github.io/bdlim/reference/getw.md)
  extracts the posterior of the weight function from a `bdlim1` object,
  including the component fits of a `bdlim4` object such as
  `fit_sex$fit_bw`.
- **Missing data:** Observations with missing values in the outcome,
  exposures, covariates or `id` are removed automatically.

## Citation

If you use **bdlim**, please cite:

Wilson A, Chiu YM, Hsu HL, Wright RO, Wright RJ, Coull BA (2017).
“Bayesian distributed lag interaction models to identify perinatal
windows of vulnerability in children’s health.” *Biostatistics*, 18(3),
537–552.
[doi:10.1093/biostatistics/kxx002](https://doi.org/10.1093/biostatistics/kxx002)

Run `citation("bdlim")` in R for the full citation of the paper and the
package.
