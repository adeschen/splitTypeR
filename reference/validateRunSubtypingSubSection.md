# Permutation parameters validation for the runSubtyping function

This function validates the permutation parameters for the runSubtyping
function. When a parameter is incorrect, a message is sent to the user
before quitting the program.

## Usage

``` r
validateRunSubtypingSubSection(nbAll, permRatio, permNbr, upscaleNbr, alpha)
```

## Arguments

- nbAll:

  an `integer` representing the total number of samples present in the
  expression matrix.

- permRatio:

  a `numeric` between 0 and 1 representing the number of samples that
  are retained for the permutation step. The rounded value of the number
  of samples multiplied by this `numeric` should be lower than the total
  number of samples so that the permutation step is not done on the
  entire cohort.

- permNbr:

  an `integer` bigger than or equal to 5 representing the number of
  permutation samplings done.

- upscaleNbr:

  an `integer`, 2 or higher, representing the number of values taken
  from the normal distribution for each sample to run the upscaling
  step.

- alpha:

  a `numeric` between 0 and 1 (exclusive) representing the significance
  level of the one-sided test done for each sample.

## Value

`TRUE` when all parameters are valid

## Author

Astrid Deschênes

## Examples

``` r

## The function returns TRUE when all parameters are valid
splitTypeR:::validateRunSubtypingSubSection(nbAll=15, permRatio=0.8, 
    permNbr=10, upscaleNbr=10, alpha=0.05)
#> [1] TRUE
```
