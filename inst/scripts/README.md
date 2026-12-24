# Description of the files in inst/extdata

This document describes how the files present in the `inst/extdata`
directory of the **splitTypeR** package were generated. Both files are used
in the package vignette.


## GDC_PDO_NormCounts.RDS

A `SummarizedExperiment` object containing the normalized expression
of 37,448 genes (rows) for 38 pancreatic ductal adenocarcinoma (PDAC)
patient-derived organoids (PDOs) (columns).

### Source

The gene expression quantification files (STAR counts) were downloaded from
the NCI Genomic Data Commons (GDC, https://portal.gdc.cancer.gov), project
ORGANOID-PANCREATIC, in December 2026. Those files are open access: no dbGaP
authorization is needed to download them. No controlled-access data was used.

The PDOs were published in:

> Tiriac H, Belleau P, Engle DD, et al. Organoid Profiling Identifies Common
> Responders to Chemotherapy in Pancreatic Cancer. Cancer Discov.
> 2018;8(9):1112-1129. doi:10.1158/2159-8290.CD-18-0349

The samples and the patients are only identified by the GDC identifiers. All
the information present in this file comes from the open-access fields of
the GDC.

### Processing

The file is created by the `create_GDC_NormCounts.R` script, which downloads
the files from the GDC and does the following steps:

1. The open-access files of the tumor PDOs were selected (44 PDOs from 38
   patients).
2. Only one PDO per patient was retained: the one with the lowest sample
   identifier.
3. The unstranded STAR counts (GENCODE v36 annotation) were extracted.
4. The genes expressed in at least 20% of the PDOs were retained.
5. The counts were normalized with the DESeq2 v1.50.2 size factors.

### Content

* `assays(se)[["normalizedCounts"]]`: the normalized counts.
* `rowData(se)`: the `gene_id` (Ensembl identifier), `gene_type` and
  `gene_name` of each gene.
* `colData(se)`: the `Sample_ID`, `Case_ID` (patient), `Sex_At_Birth`,
  `Tissue_Type` and `GDC_File_ID` (identifier of the downloaded file) of
  each PDO.


## Moffitt_Tiriac_2018_Assignation.txt

A tab-delimited text file with two columns:

* `Line`: the GDC sample identifier of the PDO (matching the column names of
  `GDC_PDO_NormCounts.RDS`).
* `Moffitt`: the subtype (`Basal-like` or `Classical`) assigned to the PDO.

The file contains the 38 PDOs present in `GDC_PDO_NormCounts.RDS`.

### Source

The subtypes, as defined by Moffitt et al. (2015), that were assigned to the
PDOs in Tiriac et al. (2018). The names of the PDOs used in the publication
were replaced by the corresponding GDC sample identifiers.


# Other file in inst/scripts

* `step5Schematic_300dpi_v01.R`: creates the schematic figure used in the
  Step 5 section of the vignette.
