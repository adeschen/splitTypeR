# Getter for the signatures slot in a SplitTypeRdata class

A function for getting the signatures slot in a `SplitTypeRdata` class.

## Usage

``` r
signatures(x)

# S4 method for class 'SplitTypeRdata'
signatures(x)
```

## Arguments

- x:

  a `SplitTypeRdata` object.

## Value

`NULL` or a `list` of the genes for each signature. The `list` should
have one entry per signature.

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

## Genes of each signature
signatures(results)
#> $Classical
#>  [1] "MUC13"      "GPR35"      "USH1C"      "BAIAP2L2"   "GAL3ST1"   
#>  [6] "VIL1"       "DDC"        "LGALS4"     "TSPAN8"     "SLC5A1"    
#> [11] "SEMA4G"     "TNFRSF11A"  "HSD17B2"    "CKMT1A"     "DPCR1"     
#> [16] "GCNT3"      "SLC6A20"    "POF1B"      "NR1I2"      "MUC17"     
#> [21] "HHLA2"      "BTNL8"      "HEPH"       "PDZD3"      "MYO1A"     
#> [26] "CDH17"      "MYO7B"      "GPA33"      "CALML4"     "ANXA13"    
#> [31] "TM4SF20"    "SI"         "SLC44A4"    "FAM83E"     "SLC40A1"   
#> [36] "CTSE"       "BACE2"      "SULT1C2"    "AGR3"       "ATP7B"     
#> [41] "LYZ"        "TESC"       "TOX3"       "SH3BGRL2"   "GMDS"      
#> [46] "GATA6"      "GPX2"       "CA2"        "ST6GALNAC1" "FOXA3"     
#> [51] "AKR1C3"     "TMC5"       "CYP2S1"     "PAQR8"      "HKDC1"     
#> [56] "IYD"        "DOK4"       "CYP2C18"    "KCNE3"      "FZD5"      
#> [61] "RASEF"      "GKN1"      
#> 
#> $`Basal-like`
#>  [1] "ANO1"     "ADORA2B"  "S100A2"   "CSF2"     "ANXA1"    "EREG"    
#>  [7] "RGS20"    "CELSR1"   "WNT7B"    "AMIGO2"   "PTHLH"    "C12orf54"
#> [13] "TGM2"     "REEP3"    "DCBLD2"   "NMB"      "IKZF2"    "GPR87"   
#> [19] "MUC16"    "IVL"      "SPRR1B"   "BCAR3"    "TTC9"     "PTGES"   
#> [25] "CST6"     "CATSPER1"
#> 
```
