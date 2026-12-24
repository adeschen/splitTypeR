# Getter for the classification slot in a SplitTypeRdata class

A function for getting the classification slot in a `SplitTypeRdata`
class.

## Usage

``` r
classification(x)

# S4 method for class 'SplitTypeRdata'
classification(x)
```

## Arguments

- x:

  a `SplitTypeRdata` object.

## Value

`NULL` or a `list` of the classification for each signature. The `list`
should have one entry per signature. Each entry is a `data.frame` with
one row per sample, or `NA` when the mixture model could not be
calculated. The columns are:

- `GSVA_score` the GSVA score of the sample

- `p_value` the one-sided p-value of the sample, based on the "low-mean"
  distribution of the mixture model

- `adjusted_p_value` the p-value adjusted across the samples, separately
  for each signature, with the Benjamini-Hochberg method

- `classification` the name of the signature when the unadjusted p-value
  is lower than the `alpha` value passed to
  [runSubtypingBimodal](https://adeschen.github.io/splitTypeR/reference/runSubtypingBimodal.md);
  `unclassified` otherwise

## Author

Astrid Deschênes

## Examples

``` r

## Load the demo signatures and expression data
data("signaturesDemo")
data("expNormalCountsDemo")

## Run the classification on the demo data
set.seed(121)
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

## Classification of the first samples for the Classical signature
head(classification(results)$Classical)
#>           GSVA_score     p_value adjusted_p_value classification
#> Patient_1  0.1422663 0.078810845       0.15762169   unclassified
#> Patient_2  0.4274225 0.011028918       0.03308675      Classical
#> Patient_3 -0.7532768 0.909681017       0.94104933   unclassified
#> Patient_4  0.3479971 0.020412429       0.05103107      Classical
#> Patient_5 -0.6732937 0.862806122       0.94104933   unclassified
#> Patient_6  0.5735090 0.003088087       0.01852852      Classical
```
