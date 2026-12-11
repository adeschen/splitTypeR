# Getter for the upscaling slot in a SplitTypeRdata class

A function for getting the upscaling slot in a `SplitTypeRdata` class.

## Usage

``` r
upscaling(x)

# S4 method for class 'SplitTypeRdata'
upscaling(x)
```

## Arguments

- x:

  a `SplitTypeRdata` object.

## Value

`NULL` or a `list` of the upscaling data for each signature. The `list`
should have one entry per signature.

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

## First 5 up-scaled values (columns) for the first 5 samples (rows)
## of the Classical signature
upscaling(results)$Classical[seq_len(5), seq_len(5)]
#>                  [,1]       [,2]       [,3]        [,4]       [,5]
#> Patient_1  0.09066106  0.1284204  0.2112943  0.03883023  0.1768244
#> Patient_2  0.40377422  0.5184520  0.4548383  0.30848730  0.3741832
#> Patient_3 -0.71901496 -0.7556414 -0.7747739 -0.73202163 -0.7853890
#> Patient_4  0.35857762  0.2700300  0.2740563  0.33675079  0.4296327
#> Patient_5 -0.62696279 -0.6239675 -0.7163978 -0.64256052 -0.6222189
```
