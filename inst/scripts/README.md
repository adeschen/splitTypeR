# Description of the files in inst/extdata

This document describes how the files present in the `inst/extdata`
directory of the **splitTypeR** package were generated. Both files are used
in the package vignette.


## Tiriac_NormExpCounts.RDS

A `RangedSummarizedExperiment` object containing the normalized expression
of 35,818 genes (rows) for 39 pancreatic ductal adenocarcinoma (PDAC)
patient-derived organoids (PDOs) (columns).

### Source

The RNA-seq data of the PDAC PDOs published in:

> Tiriac H, Belleau P, Engle DD, et al. Organoid Profiling Identifies Common
> Responders to Chemotherapy in Pancreatic Cancer. Cancer Discov.
> 2018;8(9):1112-1129. doi:10.1158/2159-8290.CD-18-0349

All raw sequencing data are available from the NCBI dbGaP archive under
accession number phs001611.v1.p1. The data is also available through the 
Genomic Data Commons (GDC) under the project identifier ORGANOID-PANCREATIC. 
In the GDC portal, most of the data is under controlled access except for the 
transcriptome profiling (gene expression quantification) which is openly 
available.

All the information associated to each PDO (sex, tissue, etc..) comes 
from the publicly available supplementary table S1 associated to 
Tiriac et al. (2018). 

### Processing

1. The RNA-seq reads were aligned on the GRCh38.p14 human genome with the
   GENCODE v48 annotation using STAR v2.7.9a.
2. The expected counts were obtained with RSEM v1.3.3.
3. Only one PDO per patient was retained.
4. The expected counts were processed with DESeq2 v1.50.2 on the genes
   expressed in at least 20% of the PDOs. Only genes expressed in at least
   two samples were retained before processing.

The dataset resulting from this specific processing has been created 
for this package.

### Content

* `assays(se)[["normalizedCounts"]]`: the normalized expected counts.
* `rowRanges(se)`: the genomic location of each gene, with the `gene_id`
  (Ensembl identifier), `gene_type` and `gene_name` columns.
* `colData(se)`: the `Organoid_Line`, `Birth.Sex`, `Tissue.Source` and
  `Tissue.Type` of each PDO. The `Organoid_Line`, `Birth.Sex`, and 
  `Tissue.Source` respectively correspond to the `Organoid`, `Sex`, and `Site` 
  columns in Table S1A from Tiriac et al. (2018). The `Tissue.Type` is 
  derived from the `Tissue.Source` column.


## Moffitt_Tiriac_2018_Assignation.txt

A tab-delimited text file with two columns:

* `Line`: the name of the PDO (matching the column names of
  `Tiriac_NormExpCounts.RDS`).
* `Moffitt`: the subtype (`Basal-like` or `Classical`) assigned to the PDO.

The file contains the subtype of 44 PDOs. Among them, 37 PDOs are present
in `Tiriac_NormExpCounts.RDS` and are used for the comparison in the
vignette.

### Source

The subtypes, as defined by Moffitt et al. (2015), that were assigned to the
PDOs in Tiriac et al. (2018).
