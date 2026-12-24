# Getter for the permutations slot in a SplitTypeRdata class

A function for getting the permutations slot in a `SplitTypeRdata`
class.

## Usage

``` r
permutations(x)

# S4 method for class 'SplitTypeRdata'
permutations(x)
```

## Arguments

- x:

  a `SplitTypeRdata` object.

## Value

`NULL` or a `list` of the permutation results for each signature. The
`list` should have one entry per signature.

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

## First 5 permutations (columns) for the first 5 samples (rows)
## of the Classical signature
permutations(results)$Classical[seq_len(5), seq_len(5)]
#>                  [,1]       [,2]       [,3]       [,4]       [,5]
#> Patient_1  0.04016948  0.1069835 0.04014221  0.2398811         NA
#> Patient_2  0.20779442  0.4602471 0.27882536  0.5280880  0.4815089
#> Patient_3          NA         NA         NA -0.7123746 -0.7279597
#> Patient_4  0.18289852  0.3288011 0.29886309         NA  0.4366607
#> Patient_5 -0.73547268 -0.6898892         NA -0.6508978 -0.6664699
```
