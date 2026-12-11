# Getter for the threshold slot in a SplitTypeRdata class

A function for getting the threshold slot in a `SplitTypeRdata` class.

## Usage

``` r
threshold(x)

# S4 method for class 'SplitTypeRdata'
threshold(x)
```

## Arguments

- x:

  a `SplitTypeRdata` object.

## Value

`NULL` or a `list` of the classification thresholds for each signature.
The threshold corresponds to the 95th percentile of the "low-mean"
distribution of the mixture model. The `list` should be have one entry
per signature.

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

## Classification threshold of each signature
threshold(results)
#> $Classical
#> [1] 0.2176799
#> 
#> $`Basal-like`
#> [1] -0.2177592
#> 
```
