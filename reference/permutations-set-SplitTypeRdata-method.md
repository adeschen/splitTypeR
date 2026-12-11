# Replacement of permutations slot in a `SplitTypeRdata` object

A function for replacement of the permutations slot in a
`SplitTypeRdata` class.

## Usage

``` r
# S4 method for class 'SplitTypeRdata'
permutations(x) <- value
```

## Arguments

- x:

  a `SplitTypeRdata` object.

- value:

  `NULL` or a `list` of the permutations results for each signature. The
  `list` should have one entry per signature.

## Value

the modified `SplitTypeRdata` object when the new value is valid.

## Author

Astrid Deschênes
