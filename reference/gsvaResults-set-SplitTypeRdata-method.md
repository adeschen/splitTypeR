# Replacement of gsvaResults slot in a `SplitTypeRdata` object

A function for replacement of the gsvaResults slot in a `SplitTypeRdata`
class.

## Usage

``` r
# S4 method for class 'SplitTypeRdata'
gsvaResults(x) <- value
```

## Arguments

- x:

  a `SplitTypeRdata` object.

- value:

  `NULL` or a `matrix` of the GSVA results for each signature. The
  `matrix` should have one row per signature. Default: `NULL`.

## Value

the modified `SplitTypeRdata` object when the new value is valid.

## Author

Astrid Deschênes
