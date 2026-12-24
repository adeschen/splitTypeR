# Classification of heterogeneous biological samples based on gene signature lists using a mixture of two normal distributions

This function classifies heterogeneous biological samples based on gene
signature lists, effectively isolating signature-positive samples
through an automated statistical framework.

The workflow begins by calculating a Gene Set Variation Analysis (GSVA)
score for each sample to quantify the relative pathway activity. A
subsequent permutation step extracts sample-specific standard deviations
to capture the variance. By combining these metrics, a unique normal
distribution is established for each sample. Through an up-scaling step,
values are randomly drawn from these individual distributions and pooled
to construct a comprehensive mixture of normal distributions that
represent the entire sample population. A hypothesis-testing approach in
which the null hypothesis posits that a sample belongs to this
alternative distribution with the lower mean is applied. Samples that
successfully reject the null hypothesis are assigned to the signature
classification.

## Usage

``` r
runSubtypingBimodal(
  geneLists,
  expectedCountsMatrixLog,
  permRatio = 0.75,
  permNbr = 20,
  upscaleNbr = 10,
  alpha = 0.05
)
```

## Arguments

- geneLists:

  a `list` containing signature gene lists. At least two signature gene
  lists must be present.

- expectedCountsMatrixLog:

  a log2-normalized gene expression data `matrix` with rows
  corresponding to genes and columns to samples. Other data can also be
  used as long as it conforms with the Gaussian behavior. As examples,
  log2(TPM + 1), log2(CPM + 1), or vst(counts) would be acceptable.

- permRatio:

  a `numeric` between 0 and 1 representing the number of samples that
  are retained for the permutation step. The rounded value of the number
  of samples multiplied by this `numeric` should be lower than the total
  number of samples so that the permutation step is not done on the
  entire cohort. Default: `0.75`.

- permNbr:

  an `integer`, 5 or higher, representing the number of permutation
  sampling done. In addition, the number of permutations must be lower
  than or equal to the total number of unique permutations possible with
  the dataset considering the parameters selected by the user. Default:
  `20`.

- upscaleNbr:

  an `integer`, 2 or higher, representing the number of values taken for
  the normal distribution for each sample to run the up-scaling step.
  Default: `10`.

- alpha:

  a `numeric` between 0 and 1 (exclusive) representing the significance
  level of the one-sided test done for each sample. A sample is assigned
  to a signature when its unadjusted p-value is lower than `alpha`. The
  classification threshold is the (1 - `alpha`) quantile of the
  "low-mean" distribution. Default: `0.05`.

## Value

a `SplitTypeRdata` object containing the signature-specific
classification for each sample as well as all the results generated at
each step of the statistical workflow. The results can be accessed with
the getters
([`signatures()`](https://adeschen.github.io/splitTypeR/reference/signatures.md),
[`gsvaResults()`](https://adeschen.github.io/splitTypeR/reference/gsvaResults.md),
[`permutations()`](https://adeschen.github.io/splitTypeR/reference/permutations.md),
[`standardDeviation()`](https://adeschen.github.io/splitTypeR/reference/standardDeviation.md),
[`upscaling()`](https://adeschen.github.io/splitTypeR/reference/upscaling.md),
[`model()`](https://adeschen.github.io/splitTypeR/reference/model.md),
[`threshold()`](https://adeschen.github.io/splitTypeR/reference/threshold.md)
and
[`classification()`](https://adeschen.github.io/splitTypeR/reference/classification.md)).
The classification includes, for each sample, the one-sided p-value and
the p-value adjusted across samples with the Benjamini-Hochberg method.

## Author

Astrid Deschênes

## Examples

``` r

## Loading signatures
data("signaturesDemo")

## Load demo normalized expected counts for 30 patients
data("expNormalCountsDemo")

## Fix seed for reproducibility
set.seed(121)

## Run classification on the 30 patients using 20 permutations on 75% of 
## the dataset, and 10 points per patient for the up-scaling step
results <- runSubtypingBimodal(geneLists=signaturesDemo, 
    expectedCountsMatrixLog=expNormalCountsDemo, 
    permRatio=0.75, permNbr=20, upscaleNbr=10)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
#> ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
```
