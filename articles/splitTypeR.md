# Transcriptomic Classification using Mixture of Normal Distributions

    ## Warning: replacing previous import 'S4Arrays::makeNindexFromArrayViewport' by
    ## 'DelayedArray::makeNindexFromArrayViewport' when loading 'HDF5Array'

\

**Package**: *splitTypeR*\
**Authors**: Astrid Deschênes \[aut, cre\] (ORCID:
<https://orcid.org/0000-0001-7846-6749>), Pascal Belleau \[aut\] (ORCID:
<https://orcid.org/0000-0002-0802-1071>), David A. Tuveson \[aut\]
(ORCID: <https://orcid.org/0000-0002-8017-2712>), Lustgarten Foundation
\[fnd\]\
**Version**: 0.99.11\
**Compiled date**: 2026-12-24\
**License**: Artistic-2.0\

## Licensing and citing

This package and the underlying ***splitTypeR*** code are distributed
under the Artistic license 2.0. You are free to use and redistribute
this software.

If you use this package for a publication, we would ask you to cite the
following:

\
`## Citation information for the splitTypeR package`\
[`citation`](https://rdrr.io/r/utils/citation.html)`(``"splitTypeR"``)`

    ## To cite package 'splitTypeR' in publications use:
    ## 
    ##   Deschênes A, Belleau P, Tuveson DA (2026). _splitTypeR:
    ##   Transcriptomic Classification using Mixture of Normal Distributions_.
    ##   R package version 0.99.11, <https://github.com/adeschen/splitTypeR>.
    ## 
    ## A BibTeX entry for LaTeX users is
    ## 
    ##   @Manual{,
    ##     title = {splitTypeR: Transcriptomic Classification using Mixture of Normal Distributions},
    ##     author = {Astrid Deschênes and Pascal Belleau and David A. Tuveson},
    ##     year = {2026},
    ##     note = {R package version 0.99.11},
    ##     url = {https://github.com/adeschen/splitTypeR},
    ##   }

\

## Introduction

Cancer classification, using RNA sequencing, is now part of modern
precision oncology. For some cancers, RNA classification provides deep
insights into tumor aggressiveness and growth rates. For example, breast
cancer subtypes (like Luminal-A, Luminal-B, HER2-enriched, or
Basal-like) help forecast patient outcomes (Cascianelli et al. 2020).
The Luminal-A is the most common molecular subtype of breast cancer,
making up to 60% of all breast cancer cases. It is also associated with
good prognosis, while Luminal-B tumors have a more aggressive phenotype
and a worse prognosis (Yersal 2014). Once widely accepted by major
oncology organizations, gene signatures for RNA subtyping are used to
classify cancer subtypes, predict patient survival, and guide treatment.

From a research perspective, the classification of new samples using
their transcriptional profiles can be done using different tools. For
some cancers, machine learning models and dedicated software are
available such as the Bioconductor Genefu package for breast cancer
molecular subtyping (Gendoo et al. 2016), and the CMScaller package for
subtyping of colorectal cancer (Eide et al. 2017).

In the absence of dedicated software, unsupervised clustering with a
heatmap visualization to classify transcriptomic samples with a gene
signature is often employed. This method is relatively simple and offers
instant visual support. However, this method has a few drawbacks:

- *Lack of statistical metrics*: It doesn’t provide a statistical
  probability score for a sample’s class assignment; it mainly acts as a
  visual summary.
- *Metric sensitivity*: Changing the clustering metric (e.g., from
  “Euclidean” to “Pearson” distance) can alter the resulting clusters.
- *Outlier distortion*: Extreme outliers can squash the color scale, and
  artificially create skewed subsets.

The ***splitTypeR*** package resolves these issues by providing an
automated statistical framework to classify heterogeneous biological
samples based on gene signature lists, effectively isolating the
signature-positive samples.

Several tools also score gene signatures in each sample, such as
*[GSVA](https://bioconductor.org/packages/3.25/GSVA)* (Hänzelmann et al.
2013), *[singscore](https://bioconductor.org/packages/3.25/singscore)*
(Foroutan et al. 2018) and
*[AUCell](https://bioconductor.org/packages/3.25/AUCell)* (Aibar et al.
2017). *[GSVA](https://bioconductor.org/packages/3.25/GSVA)* and
*[singscore](https://bioconductor.org/packages/3.25/singscore)* return
continuous scores;
*[singscore](https://bioconductor.org/packages/3.25/singscore)* can also
test, by permutation, whether a sample’s score exceeds those of random
gene sets of the same size, but neither package assigns samples to
classes within a cohort.
*[AUCell](https://bioconductor.org/packages/3.25/AUCell)*, designed for
single-cell data, proposes activity thresholds, among them one derived
from a mixture of two normal distributions fitted to the scores. In
practice, bulk samples are commonly assigned to classes by splitting
them at the median of the scores or with k-means (e.g. Wang et al. 2023;
Zhang et al. 2022), which uses only the point estimate of each score and
ignores its uncertainty.

The ***splitTypeR*** package builds on these approaches by estimating,
through permutations, the uncertainty of each sample’s GSVA score and by
including this uncertainty in the mixture model. Each sample is then
tested against the low-mean distribution: samples are assigned to the
signature only when the test is significant and are otherwise left
unclassified. Each signature is evaluated independently, without
training data or clinical outcome.

This classification method is designed for bulk transcriptomic datasets.

\

## Installation

The ***splitTypeR*** package can be installed from Bioconductor with the
following commands:

\
`if`` ``(``!`[`require`](https://rdrr.io/r/base/library.html)`(`[`"BiocManager"`](https://bioconductor.github.io/BiocManager/)`, quietly ``=`` ``TRUE``)``)`` ``{`\
`    `[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"BiocManager"``)`\
`}`\
\
`BiocManager``::`[`install`](https://bioconductor.github.io/BiocManager/reference/install.html)`(``"splitTypeR"``)`

As with any R package, the ***splitTypeR*** package should then be
loaded with the following command:

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`splitTypeR`](https://github.com/adeschen/splitTypeR)`)`

\

## Quick start

The ***splitTypeR*** package includes a small demonstration dataset: two
gene signatures (`signaturesDemo`) and a matrix of normalized expected
counts for 30 patients (`expNormalCountsDemo`). The whole subtyping
method can be run on it in a few lines:

\
`## Load the demo signatures and the demo normalized expected counts`\
[`data`](https://rdrr.io/r/utils/data.html)`(``signaturesDemo``)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``expNormalCountsDemo``)`\
\
`## Fix seed for reproducible results`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``121``)`\
\
`## Run the subtyping method`\
`## The normalized expected counts used as input are log2-transformed`\
`quickResult`` ``<-`` `[`runSubtypingBimodal`](https://adeschen.github.io/splitTypeR/reference/runSubtypingBimodal.md)`(``geneLists``=``signaturesDemo``,`\
`    expectedCountsMatrixLog``=`[`log2`](https://rdrr.io/r/base/Log.html)`(``expNormalCountsDemo`` ``+`` ``1``)``,`\
`    permRatio``=``0.75``, permNbr``=``20``, upscaleNbr``=``10``)`

    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)

\
`## Display a summary of the results`\
`quickResult`

    ## A SplitTypeRdata object
    ## Signatures (2): Classical (62 genes), Basal-like (26 genes)
    ## Samples: 30
    ## Completed steps: gsvaResults, permutations, standardDeviation, upscaling, model, threshold, classification
    ## Classification:
    ##   Classical: 14 assigned, 16 unclassified
    ##   Basal-like: 15 assigned, 15 unclassified
    ## Use classification() to get the classification of each sample.

Each step of the method is detailed in the next section, followed by a
complete demonstration on a published dataset.

\

## Method

The following figure represents the statistical method employed to turn
a noisy, single-number enrichment score into a confident binary
classification of each sample. In summary, the method estimates the
uncertainty around each enrichment score, models the cohort as a mixture
of two biological states, and then statistically tests each sample
against that mixture.

![General workflow.](enrichment_pipeline_300dpi_crop2.jpg)

General workflow.

\

The statistical method is split into 5 steps. Each of those steps is
performed for one specific signature at a time. A signature is typically
a predefined set of features (transcriptomic expression in this
situation) that is associated with some biological state, pathway, or
phenotype.

### Step 1. Enrichment score

The enrichment scores are first computed for every single sample with
the Bioconductor *[GSVA](https://bioconductor.org/packages/3.25/GSVA)*
package (Hänzelmann et al. 2013). Those scores represent the real score
for each sample. Later steps treat this real score as the anchor point
around which uncertainty gets modeled.

### Step 2. Permutation

Random subsets of samples, of fixed size, from the full dataset are
repeatedly drawn. For each of these resampled subsets, the enrichment
score for the samples present is recomputed.

This step enables a per-sample uncertainty estimation (standard
deviation).

### Step 3. Upscaling

For each sample, a fixed number of simulated enrichment scores are drawn
from a normal distribution centered on the real score, using the
standard deviation estimated from permutations.

This step enables the upscaling of the total number of values that will
be used in the next step.

### Step 4. Mixture model

The synthetic values across all samples are pooled to fit two
overlapping normal distributions to them. The two normal distributions
are extracted using a mixture model approach implemented in the
*[mixtools](https://CRAN.R-project.org/package=mixtools)* package
(Benaglia et al. 2009). The assumption is that the whole cohort is a
blend of two underlying populations (a “low-mean” population and a
“high-mean” population).

### Step 5. Classification

Each sample is classified with a one-sided hypothesis test based on the
“low-mean” distribution of the mixture model (from Step 4):

- **Null hypothesis (H₀)**: the sample belongs to the “low-mean”
  distribution
- **Alternative hypothesis (H₁)**: the sample belongs to the “high-mean”
  distribution

The one-sided p-value of a sample is the probability of obtaining an
enrichment score at least as high as its real score (from Step 1) from
the “low-mean” distribution. H₀ is rejected when the p-value is lower
than the significance level `alpha` (0.05 by default). This is
equivalent to comparing the real score to a classification threshold,
which is the 95th percentile of the “low-mean” distribution when `alpha`
is 0.05.

![Classification of the samples (schematic). The curve represents the
“low-mean” distribution of the mixture model. The dashed line is the
classification threshold (95th percentile) and the shaded area
represents the upper 5% of the distribution. Sample A, with a score
below the threshold, remains unclassified while sample B, with a score
above the threshold, is assigned to the
signature.](step5Schematic_300dpi_v01.png)

Classification of the samples (schematic). The curve represents the
“low-mean” distribution of the mixture model. The dashed line is the
classification threshold (95th percentile) and the shaded area
represents the upper 5% of the distribution. Sample A, with a score
below the threshold, remains unclassified while sample B, with a score
above the threshold, is assigned to the signature.

When H₀ is rejected, the sample is assigned to the tested signature.
Otherwise, the sample is labeled as “unclassified” for that signature.

Since each signature is tested independently, a sample can be assigned
to one signature, to several signatures, or to none of them.

The significance level applies to each sample individually: a sample
from the “low-mean” distribution has approximately a 5% chance of being
assigned to the signature with the default value. As many samples are
tested, p-values adjusted across samples with the Benjamini-Hochberg
method are also provided for each signature. They are not used for the
classification, but they can be used to control the false discovery rate
among the samples assigned to a signature.

The p-values depend on the fitted mixture model and should be considered
approximate.

\

## Available signatures

The ***splitTypeR*** package provides transcriptomic signatures.

The *getGeneSignaturesNames()* function lists the names of all the
available signatures.

\
`## List the names of the available signatures`\
[`getGeneSignaturesNames`](https://adeschen.github.io/splitTypeR/reference/getGeneSignaturesNames.md)`(``)`

    ## [1] "Tiriac_PDAC_PDO_Basal_like" "Tiriac_PDAC_PDO_Classical" 
    ## [3] "Moffitt_Basal_like"         "Moffitt_Classical"         
    ## [5] "Miyabayashi_Fast"           "Miyabayashi_Slow"

\

The *getGenesInSignature()* function returns the genes of one signature,
while the *getGeneSignatures()* function returns a named list containing
one or more signatures. When no name is given, *getGeneSignatures()*
returns all the available signatures.

\
`## Get the genes of the basal-like signature`\
[`getGenesInSignature`](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)`(``name``=``"Tiriac_PDAC_PDO_Basal_like"``)`

    ##  [1] "ANO1"     "ADORA2B"  "S100A2"   "CSF2"     "ANXA1"    "EREG"    
    ##  [7] "RGS20"    "CELSR1"   "WNT7B"    "AMIGO2"   "PTHLH"    "C12orf54"
    ## [13] "TGM2"     "REEP3"    "DCBLD2"   "NMB"      "IKZF2"    "GPR87"   
    ## [19] "MUC16"    "IVL"      "SPRR1B"   "BCAR3"    "TTC9"     "PTGES"   
    ## [25] "CST6"     "CATSPER1"

\
`## Get all the available signatures and count the genes in each one`\
`allSignatures`` ``<-`` `[`getGeneSignatures`](https://adeschen.github.io/splitTypeR/reference/getGeneSignatures.md)`(``)`\
[`lengths`](https://rdrr.io/r/base/lengths.html)`(``allSignatures``)`

    ## Tiriac_PDAC_PDO_Basal_like  Tiriac_PDAC_PDO_Classical 
    ##                         26                         62 
    ##         Moffitt_Basal_like          Moffitt_Classical 
    ##                         25                         25 
    ##           Miyabayashi_Fast           Miyabayashi_Slow 
    ##                        231                        333

\

The current signatures are:

- **Tiriac_PDAC_PDO_Basal_like**: the basal-like signature (26 genes)
  defined for pancreatic ductal adenocarcinoma (PDAC) patient-derived
  organoids (PDOs) in Tiriac et al. (Tiriac et al. 2018).
- **Tiriac_PDAC_PDO_Classical**: the classical signature (62 genes)
  defined for PDAC PDOs in Tiriac et al. (Tiriac et al. 2018).
- **Moffitt_Basal_like**: the original basal-like signature (25 genes)
  defined for PDAC in Moffitt et al. (Moffitt et al. 2015).
- **Moffitt_Classical**: the original classical signature (25 genes)
  defined for PDAC in Moffitt et al. (Moffitt et al. 2015).
- **Miyabayashi_Fast**: the fast signature (231 genes), updated from the
  Ensembl IDs (GENCODE v48/org.Hs.eg.db), defined for PDAC xenografts in
  Miyabayashi et al. (Miyabayashi et al. 2020).
- **Miyabayashi_Slow**: the slow signature (333 genes), updated from the
  Ensembl IDs (GENCODE v48/org.Hs.eg.db), defined for PDAC xenografts in
  Miyabayashi et al. (Miyabayashi et al. 2020).

\

### Using your own signatures

The method is not limited to the signatures included in the
***splitTypeR*** package. Any named `list` of at least two gene vectors
can be passed to the *runSubtypingBimodal()* function. The names of the
list are used as the signature names in the results. The gene
identifiers must use the same format as the row names of the expression
matrix (e.g., gene names, Ensembl IDs). Genes absent from the expression
matrix are ignored. It is recommended to use signatures with 10 genes or
more to ensure statistical stability and reliability of the enrichment
scores.

\
`## Example of custom signatures`\
`mySignatures`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`    SignatureA``=`[`c`](https://rdrr.io/r/base/c.html)`(``"GENE1"``, ``"GENE2"``, ``"GENE3"``, ``"GENE4"``, ``"GENE5"``, ``"GENE6"``,`\
`            ``"GENE7"``, ``"GENE8"``, ``"GENE9"``, ``"GENE10"``, ``"GENE11"``)``,`\
`    SignatureB``=`[`c`](https://rdrr.io/r/base/c.html)`(``"GENE4"``, ``"GENE9"``, ``"GENE10"``, ``"GENE12"``, ``"GENE13"``, ``"GENE15"``,`\
`            ``"GENE16"``, ``"GENE17"``, ``"GENE18"``, ``"GENE19"``, ``"GENE20"``, ``"GENE21"``)``)`

\

## Demonstration

For this demonstration, we are going to use the published RNA-seq
dataset of pancreatic ductal adenocarcinoma (PDAC) patient-derived
organoids (PDOs) published in Tiriac et al. (Tiriac et al. 2018). The
open-access gene expression files (STAR counts (Dobin et al. 2013),
GENCODE v36) were downloaded from the NCI Genomic Data Commons (GDC)
(Grossman et al. 2016), project ORGANOID-PANCREATIC. Only tumor PDOs
were selected and one PDO per patient was retained, for a total of 38
PDOs. The counts were normalized with
*[DESeq2](https://bioconductor.org/packages/3.25/DESeq2)* (Love et al.
2014) on genes expressed in at least 20% of the PDOs. The normalized
expression is available in a *SummarizedExperiment* object. The samples
are identified by their GDC sample identifiers.

In PDAC, the basal-like and classical subtypes, as defined in Moffitt et
al. (Moffitt et al. 2015), are the two consistently employed molecular
subtypes. The classical signature is associated with better prognosis
and better response to standard chemotherapy, while the basal-like
subtype is associated with worse overall prognosis (Moffitt et al. 2015;
O’Kane et al. 2020). These signatures were later redefined for
patient-derived organoids (Tiriac et al. 2018).

\

### Prepare the signatures

The basal-like and classical gene signatures used in the demonstration
are the ones defined for PDOs in Tiriac et al. (Tiriac et al. 2018).

\
`## Required package`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`splitTypeR`](https://github.com/adeschen/splitTypeR)`)`\
\
`## Prepare the PDOs basal-like and classical signatures`\
`signaturesList`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``)`\
`signaturesList``[[``"Basal-like"``]``]`` ``<-`\
`        `[`getGenesInSignature`](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)`(``"Tiriac_PDAC_PDO_Basal_like"``)`\
`signaturesList``[[``"Classical"``]``]`` ``<-`\
`        `[`getGenesInSignature`](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)`(``"Tiriac_PDAC_PDO_Classical"``)`

\

### Prepare the log2-transformed normalized expected counts

A matrix of normalized counts is required. The rows are the genes, while
the patients (samples) are the columns.

The row annotation must correspond to the signature format. As an
example, if the signatures are composed of gene names, the row
annotation for the normalized expected counts must also be gene names.

For GSVA analysis, the normalized expected counts should be
log-transformed to enable the use of the Gaussian distribution function.
The current behavior of GSVA is to automatically choose one of the
available distribution functions.

\
`## Required package`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`SummarizedExperiment`](https://bioconductor.org/packages/SummarizedExperiment)`)`\
\
`## Load the SummarizedExperiment object`\
`path`` ``<-`` `[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"GDC_PDO_NormCounts.RDS"``,`\
`                        package``=``"splitTypeR"``)`\
`se`` ``<-`` `[`readRDS`](https://rdrr.io/r/base/readRDS.html)`(``path``)`\
\
`## Extract the normalized counts and assign the gene names as row names`\
`## The row names should correspond to the information present in the`\
`## gene signatures. In this case, the gene names are used.`\
`normCounts`` ``<-`` `[`assays`](https://rdrr.io/pkg/SummarizedExperiment/man/SummarizedExperiment-class.html)`(``se``)``[[``"normalizedCounts"``]``]`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``normCounts``)`` ``<-`` `[`rowData`](https://rdrr.io/pkg/SummarizedExperiment/man/SummarizedExperiment-class.html)`(``se``)``$``gene_name`\
\
`## Log2-transform the data, adding a small pseudo-count to`\
`## prevent log2(0) errors`\
`log2normCounts`` ``<-`` `[`log2`](https://rdrr.io/r/base/Log.html)`(``normCounts`` ``+`` ``1``)`

\

### Run the subtyping method

The *runSubtypingBimodal* function runs all the steps. Four parameters
control the permutation, upscaling and classification steps:

| Parameter | Description | Default | Trade-off |
|:---|:---|:--:|:---|
| `permRatio` | Proportion of the samples randomly selected in each permutation (Step 2). Must be between 0 and 1, and must not select all the samples. | 0.75 | A lower value creates more variation between permutations, but each GSVA score is computed on fewer samples. |
| `permNbr` | Number of permutations (Step 2). Must be 5 or higher. | 20 | More permutations give a more stable standard deviation for each sample, but take longer to run since GSVA is run once per permutation. |
| `upscaleNbr` | Number of values drawn from the normal distribution of each sample (Step 3). Must be 2 or higher. | 10 | More values give more data to fit the mixture model (Step 4), with little impact on the run time. |
| `alpha` | Significance level of the test done for each sample (Step 5). Must be between 0 and 1. | 0.05 | A lower value reduces the number of samples wrongly assigned to a signature, but leaves more samples unclassified. |

\

Each sample is present, on average, in `permRatio` × `permNbr`
permutations (15 with the default values), which is the number of values
used to estimate its standard deviation.

\

\
`## Fix seed for reproducible results`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``81``)`\
\
`## Run the subtyping method using the log2-transformed data`\
`result`` ``<-`` `[`runSubtypingBimodal`](https://adeschen.github.io/splitTypeR/reference/runSubtypingBimodal.md)`(``geneLists``=``signaturesList``,`\
`    expectedCountsMatrixLog``=``log2normCounts``,`\
`    permRatio``=``0.75``,`\
`    permNbr``=``20``,`\
`    upscaleNbr``=``12``,`\
`    alpha``=``0.05``)`

    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)
    ## ℹ rowNorm='auto' selects 'ecdf' (the input is not processed as sparse)

\
`## Summary of the classification results`\
`result`

    ## A SplitTypeRdata object
    ## Signatures (2): Basal-like (26 genes), Classical (62 genes)
    ## Samples: 38
    ## Completed steps: gsvaResults, permutations, standardDeviation, upscaling, model, threshold, classification
    ## Classification:
    ##   Basal-like: 9 assigned, 29 unclassified
    ##   Classical: 31 assigned, 7 unclassified
    ## Use classification() to get the classification of each sample.

\

The resulting object contains information from each step of the process.
The information can be accessed using the appropriate getter function.

\

\
`## Get the list of genes in the classical signature`\
[`signatures`](https://adeschen.github.io/splitTypeR/reference/signatures.md)`(``result``)``[[``"Classical"``]``]`

    ##  [1] "MUC13"      "GPR35"      "USH1C"      "BAIAP2L2"   "GAL3ST1"   
    ##  [6] "VIL1"       "DDC"        "LGALS4"     "TSPAN8"     "SLC5A1"    
    ## [11] "SEMA4G"     "TNFRSF11A"  "HSD17B2"    "CKMT1A"     "DPCR1"     
    ## [16] "GCNT3"      "SLC6A20"    "POF1B"      "NR1I2"      "MUC17"     
    ## [21] "HHLA2"      "BTNL8"      "HEPH"       "PDZD3"      "MYO1A"     
    ## [26] "CDH17"      "MYO7B"      "GPA33"      "CALML4"     "ANXA13"    
    ## [31] "TM4SF20"    "SI"         "SLC44A4"    "FAM83E"     "SLC40A1"   
    ## [36] "CTSE"       "BACE2"      "SULT1C2"    "AGR3"       "ATP7B"     
    ## [41] "LYZ"        "TESC"       "TOX3"       "SH3BGRL2"   "GMDS"      
    ## [46] "GATA6"      "GPX2"       "CA2"        "ST6GALNAC1" "FOXA3"     
    ## [51] "AKR1C3"     "TMC5"       "CYP2S1"     "PAQR8"      "HKDC1"     
    ## [56] "IYD"        "DOK4"       "CYP2C18"    "KCNE3"      "FZD5"      
    ## [61] "RASEF"      "GKN1"

\

\
`## Get the GSVA scores for all samples in each signature`\
[`gsvaResults`](https://adeschen.github.io/splitTypeR/reference/gsvaResults.md)`(``result``)`

    ##                  S161       S163       S165       S166       S168       S171
    ## Basal-like -0.3525780 -0.8960252  0.9501677  0.1950645  0.8621289 -0.8297549
    ## Classical   0.2467244  0.8395699 -0.9206480 -0.1777580 -0.7239446  0.7530491
    ##                  S172       S173        S175       S176       S179        S180
    ## Basal-like  0.9277427 -0.4211866 -0.08876449 -0.2793269 -0.1877123 -0.06706269
    ## Classical  -0.8677960  0.3812757  0.12479393  0.2444868  0.1334436  0.12808244
    ##                  S183       S184       S186       S187       S188       S189
    ## Basal-like  0.4039350  0.1848149 -0.5786235  0.9672131 -0.4665966 -0.5316785
    ## Classical  -0.2819017 -0.1382165  0.4730388 -0.9660395  0.3951905  0.4657320
    ##                  S190       S193       S194       S195       S196       S202
    ## Basal-like  0.9344262 -0.4920340 -0.7316610 -0.9180328 -0.2845214  0.7159931
    ## Classical  -0.9249209  0.4016298  0.6530496  0.9039548  0.2585572 -0.5165796
    ##                  S204       S205       S208       S211       S212       S216
    ## Basal-like -0.1198549  0.9204254 -0.1388248  0.8414745  0.3166915 -0.3681060
    ## Classical   0.0834599 -0.7862303  0.1542167 -0.7250725 -0.1478793  0.3967354
    ##                  S217       S219       S220       S221       S222       S223
    ## Basal-like -0.1359503 -0.7153811  0.2635635  0.5949624 -0.7914834 -0.8059594
    ## Classical   0.2155842  0.6394585 -0.2649785 -0.5591883  0.6780304  0.6849766
    ##                  S224       S226
    ## Basal-like -0.1446778 -0.8117495
    ## Classical   0.1924775  0.7237748
    ## attr(,"gsvaParam")
    ## attr(,"gsvaParam")$originalClassWasSE
    ## [1] FALSE
    ## 
    ## attr(,"gsvaParam")$geneSets
    ## attr(,"gsvaParam")$geneSets$`Basal-like`
    ##  [1] "ANO1"     "ADORA2B"  "S100A2"   "CSF2"     "ANXA1"    "EREG"    
    ##  [7] "RGS20"    "CELSR1"   "WNT7B"    "AMIGO2"   "PTHLH"    "C12orf54"
    ## [13] "TGM2"     "REEP3"    "DCBLD2"   "NMB"      "IKZF2"    "GPR87"   
    ## [19] "MUC16"    "IVL"      "SPRR1B"   "BCAR3"    "TTC9"     "PTGES"   
    ## [25] "CST6"     "CATSPER1"
    ## 
    ## attr(,"gsvaParam")$geneSets$Classical
    ##  [1] "MUC13"      "GPR35"      "USH1C"      "BAIAP2L2"   "GAL3ST1"   
    ##  [6] "VIL1"       "DDC"        "LGALS4"     "TSPAN8"     "SLC5A1"    
    ## [11] "SEMA4G"     "TNFRSF11A"  "HSD17B2"    "CKMT1A"     "DPCR1"     
    ## [16] "GCNT3"      "SLC6A20"    "POF1B"      "NR1I2"      "MUC17"     
    ## [21] "HHLA2"      "BTNL8"      "HEPH"       "PDZD3"      "MYO1A"     
    ## [26] "CDH17"      "MYO7B"      "GPA33"      "CALML4"     "ANXA13"    
    ## [31] "TM4SF20"    "SI"         "SLC44A4"    "FAM83E"     "SLC40A1"   
    ## [36] "CTSE"       "BACE2"      "SULT1C2"    "AGR3"       "ATP7B"     
    ## [41] "LYZ"        "TESC"       "TOX3"       "SH3BGRL2"   "GMDS"      
    ## [46] "GATA6"      "GPX2"       "CA2"        "ST6GALNAC1" "FOXA3"     
    ## [51] "AKR1C3"     "TMC5"       "CYP2S1"     "PAQR8"      "HKDC1"     
    ## [56] "IYD"        "DOK4"       "CYP2C18"    "KCNE3"      "FZD5"      
    ## [61] "RASEF"      "GKN1"      
    ## 
    ## 
    ## attr(,"gsvaParam")$assay
    ## [1] NA
    ## 
    ## attr(,"gsvaParam")$annotation
    ## geneIdType: Null
    ## 
    ## attr(,"gsvaParam")$minSize
    ## [1] 1
    ## 
    ## attr(,"gsvaParam")$maxSize
    ## [1] Inf
    ## 
    ## attr(,"gsvaParam")$nzcount
    ## [1] 3306
    ## 
    ## attr(,"gsvaParam")$ondisk
    ## [1] "auto"
    ## 
    ## attr(,"gsvaParam")$checkNA
    ## [1] "auto"
    ## 
    ## attr(,"gsvaParam")$didCheckNA
    ## [1] TRUE
    ## 
    ## attr(,"gsvaParam")$anyNA
    ## [1] FALSE
    ## 
    ## attr(,"gsvaParam")$use
    ## [1] "everything"
    ## 
    ## attr(,"gsvaParam")$rowNorm
    ## [1] "ecdf"
    ## 
    ## attr(,"gsvaParam")$kcdf
    ## [1] "auto"
    ## 
    ## attr(,"gsvaParam")$kcdfNoneMinSampleSize
    ## [1] 200
    ## 
    ## attr(,"gsvaParam")$tau
    ## [1] 1
    ## 
    ## attr(,"gsvaParam")$maxDiff
    ## [1] TRUE
    ## 
    ## attr(,"gsvaParam")$absRanking
    ## [1] FALSE
    ## 
    ## attr(,"gsvaParam")$sparse
    ## [1] FALSE
    ## 
    ## attr(,"gsvaParam")$filterRows
    ## [1] TRUE
    ## 
    ## attr(,"assay")
    ## [1] "es"
    ## attr(,"gsvaVersion")
    ## [1] "3.1.9"
    ## attr(,"geneSets")
    ## attr(,"geneSets")$`Basal-like`
    ##  [1] "ANO1"     "ADORA2B"  "S100A2"   "CSF2"     "ANXA1"    "EREG"    
    ##  [7] "RGS20"    "CELSR1"   "WNT7B"    "AMIGO2"   "PTHLH"    "C12orf54"
    ## [13] "TGM2"     "REEP3"    "DCBLD2"   "NMB"      "IKZF2"    "GPR87"   
    ## [19] "MUC16"    "IVL"      "SPRR1B"   "BCAR3"    "TTC9"     "PTGES"   
    ## [25] "CST6"     "CATSPER1"
    ## 
    ## attr(,"geneSets")$Classical
    ##  [1] "MUC13"      "GPR35"      "USH1C"      "BAIAP2L2"   "GAL3ST1"   
    ##  [6] "VIL1"       "DDC"        "LGALS4"     "TSPAN8"     "SLC5A1"    
    ## [11] "SEMA4G"     "TNFRSF11A"  "HSD17B2"    "CKMT1A"     "GCNT3"     
    ## [16] "SLC6A20"    "POF1B"      "NR1I2"      "MUC17"      "HHLA2"     
    ## [21] "BTNL8"      "HEPH"       "PDZD3"      "MYO1A"      "CDH17"     
    ## [26] "MYO7B"      "GPA33"      "CALML4"     "ANXA13"     "TM4SF20"   
    ## [31] "SI"         "SLC44A4"    "FAM83E"     "SLC40A1"    "CTSE"      
    ## [36] "BACE2"      "SULT1C2"    "AGR3"       "ATP7B"      "LYZ"       
    ## [41] "TESC"       "TOX3"       "SH3BGRL2"   "GMDS"       "GATA6"     
    ## [46] "GPX2"       "CA2"        "ST6GALNAC1" "FOXA3"      "AKR1C3"    
    ## [51] "TMC5"       "CYP2S1"     "PAQR8"      "HKDC1"      "IYD"       
    ## [56] "DOK4"       "CYP2C18"    "KCNE3"      "FZD5"       "RASEF"     
    ## [61] "GKN1"

\

\
`## Get the GSVA scores for the first 5 samples in the first 6 permutations`\
`## (columns) done for the classical signature`\
[`permutations`](https://adeschen.github.io/splitTypeR/reference/permutations.md)`(``result``)``[[``'Classical'``]``]``[`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``5``)``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``6``)``]`

    ##            [,1]       [,2]        [,3]       [,4]       [,5]       [,6]
    ## S161  0.2109427         NA  0.31388368         NA         NA  0.1641491
    ## S163         NA  0.8372794  0.83311772  0.8184154  0.8288747  0.8328383
    ## S165         NA -0.9022893 -0.90143905 -0.9598723 -0.9598723 -0.9607485
    ## S166 -0.3105390 -0.1160396 -0.04417319 -0.2495931 -0.2842452 -0.2702483
    ## S168 -0.7710423         NA -0.70783801 -0.7587852         NA -0.7630534

\

\
`## Get the standard deviation of the GSVA scores for all samples for the`\
`## classical signature`\
`## The standard deviation is inferred from the permutation step`\
[`standardDeviation`](https://adeschen.github.io/splitTypeR/reference/standardDeviation.md)`(``result``)``$``Classical`

    ##       S161       S163       S165       S166       S168       S171       S172 
    ## 0.09644494 0.02469053 0.03323123 0.14070756 0.04368371 0.02320199 0.01653068 
    ##       S173       S175       S176       S179       S180       S183       S184 
    ## 0.06913040 0.12720655 0.07257740 0.09315124 0.10556051 0.08927273 0.08684928 
    ##       S186       S187       S188       S189       S190       S193       S194 
    ## 0.06376963 0.01400060 0.09316899 0.05218452 0.02935723 0.09972979 0.06368417 
    ##       S195       S196       S202       S204       S205       S208       S211 
    ## 0.02469102 0.13284793 0.05638781 0.13965067 0.01435668 0.12420303 0.03392866 
    ##       S212       S216       S217       S219       S220       S221       S222 
    ## 0.08513024 0.06322279 0.09428764 0.03910533 0.08933675 0.06412827 0.05766572 
    ##       S223       S224       S226 
    ## 0.05163700 0.10485204 0.03144836

\

\
`## Get the first 6 upscaling GSVA scores (columns) for the first 5 samples`\
`## for the classical signature`\
[`upscaling`](https://adeschen.github.io/splitTypeR/reference/upscaling.md)`(``result``)``[[``'Classical'``]``]``[`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``5``)``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``6``)``]`

    ##            [,1]       [,2]       [,3]       [,4]        [,5]       [,6]
    ## S161  0.3759781  0.2530579  0.2803208  0.2112869  0.06140323  0.1662000
    ## S163  0.8308454  0.8425820  0.8473845  0.8193295  0.86486063  0.8609061
    ## S165 -0.9390375 -0.8673690 -0.9346321 -0.9413175 -0.85838143 -0.9131101
    ## S166 -0.1155277 -0.1150230 -0.2551915 -0.2585843  0.01005803 -0.1973154
    ## S168 -0.7129835 -0.7438307 -0.7219678 -0.7735057 -0.76394031 -0.7518809

\

\
`## Get the mixture model for the classical signature`\
`## This is a mixEM object`\
`classicalModel`` ``<-`` `[`model`](https://adeschen.github.io/splitTypeR/reference/model.md)`(``result``)``[[``'Classical'``]``]`\
\
`## Get the two distribution means`\
`classicalModel``$``mu`

    ## [1] -0.8329382  0.2576687

\
`## Get the two distribution standard deviations`\
`classicalModel``$``sigma`

    ## [1] 0.1078924 0.3918416

\
`## Get the mixing proportions (the fraction of the values assigned to each`\
`## distribution)`\
`classicalModel``$``lambda`

    ## [1] 0.1856163 0.8143837

\

\
`## Get the classification threshold of each signature`\
`## The threshold is the 95th percentile of the "low-mean" distribution`\
`## as alpha is 0.05`\
[`threshold`](https://adeschen.github.io/splitTypeR/reference/threshold.md)`(``result``)`

    ## $`Basal-like`
    ## [1] 0.4732183
    ## 
    ## $Classical
    ## [1] -0.655471

\

\
`## Get the final classification of the first samples`\
`## for the classical signature`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`classification`](https://adeschen.github.io/splitTypeR/reference/classification.md)`(``result``)``[[``'Classical'``]``]``)`

    ##      GSVA_score      p_value adjusted_p_value classification
    ## S161  0.2467244 7.110530e-24     1.688751e-23      Classical
    ## S163  0.8395699 1.690883e-54     3.212679e-53      Classical
    ## S165 -0.9206480 7.918731e-01     8.247469e-01   unclassified
    ## S166 -0.1777580 6.295345e-10     8.860115e-10      Classical
    ## S168 -0.7239446 1.561981e-01     1.827627e-01   unclassified
    ## S171  0.7530491 3.236487e-49     4.099550e-48      Classical

\

The classification is based on the unadjusted p-value (`p_value`
column). To control the false discovery rate instead, the samples can be
selected with the adjusted p-value (`adjusted_p_value` column).

\
`## Number of samples assigned to the basal-like signature with the`\
`## unadjusted and with the adjusted p-values`\
`basalClass`` ``<-`` `[`classification`](https://adeschen.github.io/splitTypeR/reference/classification.md)`(``result``)``[[``'Basal-like'``]``]`\
[`sum`](https://rdrr.io/r/base/sum.html)`(``basalClass``$``p_value`` ``<`` ``0.05``)`

    ## [1] 9

\
[`sum`](https://rdrr.io/r/base/sum.html)`(``basalClass``$``adjusted_p_value`` ``<`` ``0.05``)`

    ## [1] 7

\

### Visual representation of the results at the permutation step

The *plotPermutationSamplesDistribution()* function enables the
visualization of the GSVA results obtained during the permutation step
for a specific signature and specific samples.

\
`## The GSVA results obtained for three samples during the permutation step`\
`## for the classical signature`\
`## The seed is fixed to ensure reproducibility`\
[`plotPermutationSamplesDistribution`](https://adeschen.github.io/splitTypeR/reference/plotPermutationSamplesDistribution.md)`(``x``=``result``, signature``=``"Classical"``,`\
`    pointColor``=``"darkorange"``, alpha``=``1``, samples``=`[`c`](https://rdrr.io/r/base/c.html)`(``"S187"``, ``"S212"``, ``"S195"``)``,`\
`    seed``=``121``)`

    ## Warning: Removed 29 rows containing missing values or values outside the scale range
    ## (`geom_violin()`).

![](splitTypeR_files/figure-html/graphPermutation-1.png)

\

### Visual representation of the results at the upscaling step

From the permutation step, the standard deviation is calculated for each
sample. The upscaling is done with the real GSVA score as mean and the
calculated standard deviation.

The *plotPermutationSamplesNormal()* function shows the GSVA scores
sampled during the upscaling step. The mean is shown as a vertical
dotted line, while the normal distribution is shown as a dashed line.
The sampled GSVA scores are shown as dots in this graph.

\
`## Fix seed for reproducibility`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``121``)`\
\
`## The GSVA scores sampled for three samples during the upscaling step`\
`## for the classical signature`\
[`plotPermutationSamplesNormal`](https://adeschen.github.io/splitTypeR/reference/plotPermutationSamplesNormal.md)`(``result``, signature``=``"Classical"``,`\
`    samples``=`[`c`](https://rdrr.io/r/base/c.html)`(``"S187"``, ``"S212"``, ``"S195"``)``, pointColor``=``"darkviolet"``)`

![](splitTypeR_files/figure-html/graphUp-1.png)

\

### Visual representation of the results at the mixture model step

The *plotDensityWithUpscalingSamplesBimodal()* function enables the
visualization of the two normal distributions obtained for a specific
signature. In this graph, the GSVA values are those generated during the
upscaling step.

\
[`plotDensityWithUpscalingSamplesBimodal`](https://adeschen.github.io/splitTypeR/reference/plotDensityWithUpscalingSamplesBimodal.md)`(``breaks ``=`` ``26L``,`\
`    signature``=``"Basal-like"``, ``result``)`

![](splitTypeR_files/figure-html/graphDensity-1.png)

\
[`plotDensityWithUpscalingSamplesBimodal`](https://adeschen.github.io/splitTypeR/reference/plotDensityWithUpscalingSamplesBimodal.md)`(``breaks ``=`` ``26L``,`\
`    signature``=``"Classical"``, ``result``)`

![](splitTypeR_files/figure-html/graphDensity-2.png)

\

### Classification of the samples

The classifications obtained for the two signatures can be combined to
assign one subtype to each sample.

\
`## Extract the classification for each signature`\
`classical`` ``<-`` `[`classification`](https://adeschen.github.io/splitTypeR/reference/classification.md)`(``result``)``[[``'Classical'``]``]`\
`basal`` ``<-`` `[`classification`](https://adeschen.github.io/splitTypeR/reference/classification.md)`(``result``)``[[``'Basal-like'``]``]`\
\
`## By default, the samples are considered unclassified`\
`## The samples are classified only if they are assigned to one of the signatures`\
`## When assigned to both signatures, the samples remain unclassified`\
`subtypes`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``Samples``=`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``classical``)``,`\
`    Classical``=``classical``$``GSVA_score``, Basal``=``basal``$``GSVA_score``,`\
`    Subtype``=``"unclassified"``)`\
`isClassical`` ``<-`` ``classical``$``classification`` ``==`` ``"Classical"`\
`isBasal`` ``<-`` ``basal``$``classification`` ``==`` ``"Basal-like"`\
`subtypes``$``Subtype``[``isClassical`` ``&`` ``!``isBasal``]`` ``<-`` ``"Classical"`\
`subtypes``$``Subtype``[``isBasal`` ``&`` ``!``isClassical``]`` ``<-`` ``"Basal-like"`\
\
[`table`](https://rdrr.io/r/base/table.html)`(``subtypes``$``Subtype``)`

    ## 
    ##   Basal-like    Classical unclassified 
    ##            7           29            2

\

The subtypes can be compared with those obtained with a commonly used
approach: an unsupervised hierarchical clustering on the genes of the
original basal-like and classical signatures from Moffitt et al.
(Moffitt et al. 2015). Two clusters are extracted. The cluster with the
highest expression of the basal-like genes, relative to the classical
genes, is labeled as basal-like.

\
`## Moffitt et al. signatures, retaining the genes present in the dataset`\
`moffittBasal`` ``<-`` `[`intersect`](https://generics.r-lib.org/reference/setops.html)`(`[`getGenesInSignature`](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)`(``"Moffitt_Basal_like"``)``,`\
`    `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``log2normCounts``)``)`\
`moffittClassical`` ``<-`` `[`intersect`](https://generics.r-lib.org/reference/setops.html)`(`[`getGenesInSignature`](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)`(``"Moffitt_Classical"``)``,`\
`    `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``log2normCounts``)``)`\
\
`## Scale the expression of each gene (z-score)`\
`zScores`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`scale`](https://rdrr.io/r/base/scale.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``log2normCounts``[`[`c`](https://rdrr.io/r/base/c.html)`(``moffittBasal``, ``moffittClassical``)``, ``]``)``)``)`\
\
`## Hierarchical clustering of the samples in two clusters`\
`clusters`` ``<-`` `[`cutree`](https://rdrr.io/r/stats/cutree.html)`(`[`hclust`](https://rdrr.io/r/stats/hclust.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(`[`t`](https://rdrr.io/r/base/t.html)`(``zScores``)``)``, method``=``"ward.D2"``)``, k``=``2``)`\
\
`## Identify the basal-like cluster`\
`basalScore`` ``<-`` `[`colMeans`](https://rdrr.io/pkg/MatrixGenerics/man/rowMeans.html)`(``zScores``[``moffittBasal``, ``]``)`` ``-`\
`    `[`colMeans`](https://rdrr.io/pkg/MatrixGenerics/man/rowMeans.html)`(``zScores``[``moffittClassical``, ``]``)`\
`basalCluster`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(`[`which.max`](https://rdrr.io/r/base/which.min.html)`(`[`tapply`](https://rdrr.io/r/base/tapply.html)`(``basalScore``, ``clusters``, ``mean``)``)``)`\
`subtypes``$``Clustering`` ``<-`` `[`ifelse`](https://rdrr.io/r/base/ifelse.html)`(``clusters``[``subtypes``$``Samples``]`` ``==`` ``basalCluster``,`\
`    ``"Basal-like"``, ``"Classical"``)`\
\
[`table`](https://rdrr.io/r/base/table.html)`(``splitTypeR``=``subtypes``$``Subtype``, Clustering``=``subtypes``$``Clustering``)`

    ##               Clustering
    ## splitTypeR     Basal-like Classical
    ##   Basal-like            7         0
    ##   Classical             0        29
    ##   unclassified          0         2

\

The two approaches give the same subtype for 36 of the 38 samples. This
comparison is not an independent validation, as both approaches use the
same expression data. In addition, the clusters can change with the
distance and the linkage method selected, and the clustering always
assigns each sample to a cluster, even when its subtype is ambiguous.

The following graph shows the GSVA scores of each sample for both
signatures. The dashed lines represent the classification threshold of
each signature (the 95th percentile of the “low-mean” distribution). A
sample located to the right of the vertical line is assigned to the
classical signature, while a sample located above the horizontal line is
assigned to the basal-like signature. The shape of the points represents
the subtype obtained with the clustering. The unclassified samples are
labeled.

\
`## Required package`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
\
`## Scatter plot of the GSVA scores with the classification thresholds`\
`## The vertical dashed line is the classical threshold and the horizontal`\
`## dashed line is the basal-like threshold`\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``subtypes``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x``=``Classical``, y``=``Basal``)``)`` ``+`\
`    `[`geom_vline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(``xintercept``=`[`threshold`](https://adeschen.github.io/splitTypeR/reference/threshold.md)`(``result``)``[[``'Classical'``]``]``,`\
`        linetype``=``"dashed"``, color``=``"gray40"``)`` ``+`\
`    `[`geom_hline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(``yintercept``=`[`threshold`](https://adeschen.github.io/splitTypeR/reference/threshold.md)`(``result``)``[[``'Basal-like'``]``]``,`\
`        linetype``=``"dashed"``, color``=``"gray40"``)`` ``+`\
`    `[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``color``=``Subtype``, shape``=``Clustering``)``, size``=``3``)`` ``+`\
`    `[`geom_text`](https://ggplot2.tidyverse.org/reference/geom_text.html)`(``data``=``subtypes``[``subtypes``$``Subtype`` ``==`` ``"unclassified"``, ``]``,`\
`        `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``label``=``Samples``)``, hjust``=``-``0.3``, size``=``3.5``)`` ``+`\
`    `[`scale_color_manual`](https://ggplot2.tidyverse.org/reference/scale_manual.html)`(``values``=`[`c`](https://rdrr.io/r/base/c.html)`(``"Classical"``=``"steelblue"``,`\
`        ``"Basal-like"``=``"firebrick"``, ``"unclassified"``=``"gray50"``)``)`` ``+`\
`    `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(``x``=``"GSVA score - Classical signature"``,`\
`        y``=``"GSVA score - Basal-like signature"``,`\
`        color``=``"splitTypeR"``, shape``=``"Clustering"``)`` ``+`\
`    `[`theme_bw`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`

![](splitTypeR_files/figure-html/subtypeGraph-1.png)

\

Samples S202 and S221 are located in the region where both signatures
are assigned and therefore remain unclassified.

\

## Acknowledgment

D.A. Tuveson is a distinguished scholar of the Lustgarten Foundation and
Director of the Lustgarten Foundation-designated Laboratory of
Pancreatic Cancer Research. This project is supported by the Lustgarten
Foundation.

Claude Sonnet 5 was used for improving the workflow figure. It was also
used for proofreading and copyediting sections of this text.

Claude Opus 5.5, through Claude Code, was used to assist with code
maintenance and package development, including bug fixes, refactoring of
the `SplitTypeRdata` class, updates to the documentation, unit tests and
this vignette (including the Step 5 schematic figure), and the
preparation of the package for Bioconductor submission. It was also used
to assist with the design of the package logo. All changes were reviewed
and validated by the package maintainer.

\

## Session info

Here is the output of
[`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html) on the
system on which this document was compiled:

    ## R Under development (unstable) (2026-12-22 r91143)
    ## Platform: x86_64-pc-linux-gnu
    ## Running under: Ubuntu 26.04.1 LTS
    ## 
    ## Matrix products: default
    ## BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3 
    ## LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.32.so;  LAPACK version 3.12.0
    ## 
    ## locale:
    ##  [1] LC_CTYPE=en_US.UTF-8       LC_NUMERIC=C              
    ##  [3] LC_TIME=en_US.UTF-8        LC_COLLATE=en_US.UTF-8    
    ##  [5] LC_MONETARY=en_US.UTF-8    LC_MESSAGES=en_US.UTF-8   
    ##  [7] LC_PAPER=en_US.UTF-8       LC_NAME=C                 
    ##  [9] LC_ADDRESS=C               LC_TELEPHONE=C            
    ## [11] LC_MEASUREMENT=en_US.UTF-8 LC_IDENTIFICATION=C       
    ## 
    ## time zone: UTC
    ## tzcode source: system (glibc)
    ## 
    ## attached base packages:
    ## [1] stats4    stats     graphics  grDevices utils     datasets  methods  
    ## [8] base     
    ## 
    ## other attached packages:
    ##  [1] ggplot2_4.0.5               splitTypeR_0.99.11         
    ##  [3] SummarizedExperiment_1.45.1 Biobase_2.75.1             
    ##  [5] GenomicRanges_1.67.0        Seqinfo_1.5.0              
    ##  [7] IRanges_2.49.0              S4Vectors_0.53.2           
    ##  [9] BiocGenerics_0.61.1         generics_0.1.4             
    ## [11] MatrixGenerics_1.27.0       matrixStats_1.6.0          
    ## [13] knitr_1.53                  BiocStyle_2.43.1           
    ## 
    ## loaded via a namespace (and not attached):
    ##   [1] DBI_1.4.0                   GSEABase_1.77.2            
    ##   [3] rlang_1.3.0                 magrittr_2.0.5             
    ##   [5] otel_0.3.0                  compiler_4.7.0             
    ##   [7] RSQLite_3.54.1              DelayedMatrixStats_1.37.0  
    ##   [9] png_0.1-9                   systemfonts_1.3.6          
    ##  [11] vctrs_0.7.4                 stringr_1.6.0              
    ##  [13] pkgconfig_2.0.3             SpatialExperiment_1.25.0   
    ##  [15] crayon_1.5.3                memuse_4.2-3               
    ##  [17] fastmap_1.2.0               magick_2.9.1               
    ##  [19] XVector_0.55.0              labeling_0.4.3             
    ##  [21] rmarkdown_2.33              graph_1.93.0               
    ##  [23] ragg_1.6.0                  purrr_1.3.0                
    ##  [25] bit_4.6.0                   xfun_0.64                  
    ##  [27] cachem_1.1.0                jsonlite_2.1.0             
    ##  [29] blob_1.3.0                  rhdf5filters_1.27.0        
    ##  [31] DelayedArray_0.41.0         Rhdf5lib_2.3.0             
    ##  [33] BiocParallel_1.49.2         parallel_4.7.0             
    ##  [35] R6_2.6.1                    stringi_1.8.9              
    ##  [37] bslib_0.12.0                RColorBrewer_1.1-3         
    ##  [39] jquerylib_0.1.4             Rcpp_1.1.2                 
    ##  [41] bookdown_0.48               GSVA_3.1.9                 
    ##  [43] mixtools_2.0.0.1            BiocBaseUtils_1.17.0       
    ##  [45] Matrix_1.7-8                splines_4.7.0              
    ##  [47] tidyselect_1.2.1            abind_1.4-8                
    ##  [49] yaml_2.3.12                 codetools_0.2-20           
    ##  [51] lattice_0.23-1              tibble_3.3.1               
    ##  [53] withr_3.0.3                 KEGGREST_1.55.0            
    ##  [55] S7_1.0.1                    evaluate_1.0.5             
    ##  [57] survival_3.8-13             desc_1.4.3                 
    ##  [59] kernlab_0.9-33              Biostrings_2.83.1          
    ##  [61] pillar_1.11.1               BiocManager_1.30.28        
    ##  [63] plotly_4.12.1               sparseMatrixStats_1.27.0   
    ##  [65] scales_1.4.0                xtable_1.8-8               
    ##  [67] glue_1.8.1                  tools_4.7.0                
    ##  [69] data.table_1.18.6.1         annotate_1.93.0            
    ##  [71] fs_2.1.0                    XML_3.99-0.25              
    ##  [73] rhdf5_2.59.6                grid_4.7.0                 
    ##  [75] tidyr_1.3.2                 AnnotationDbi_1.77.1       
    ##  [77] SingleCellExperiment_1.37.1 nlme_3.1-173               
    ##  [79] HDF5Array_1.43.2            cli_3.6.6                  
    ##  [81] textshaping_1.1.0           segmented_2.3-0            
    ##  [83] S4Arrays_1.15.5             viridisLite_0.4.3          
    ##  [85] dplyr_1.2.1                 gtable_0.3.6               
    ##  [87] sass_0.5.0                  digest_0.6.39              
    ##  [89] SparseArray_1.15.0          rjson_0.2.23               
    ##  [91] htmlwidgets_1.6.4           farver_2.1.2               
    ##  [93] memoise_2.0.1               htmltools_0.5.9            
    ##  [95] pkgdown_2.2.0               lifecycle_1.0.5            
    ##  [97] h5mread_1.7.1               httr_1.4.9                 
    ##  [99] MASS_7.3-66                 bit64_4.8.6

\

## References

Aibar, Sara, Carmen Bravo González-Blas, Thomas Moerman, et al. 2017.
“SCENIC: Single-Cell Regulatory Network Inference and Clustering.”
*Nature Methods* 14: 1083–86. <https://doi.org/10.1038/nmeth.4463>.

Benaglia, Tatiana, Didier Chauveau, David R. Hunter, and Derek S. Young.
2009. “Mixtools: An r Package for Analyzing Mixture Models.” *Journal of
Statistical Software* 32 (6): 1–29.
<https://doi.org/10.18637/jss.v032.i06>.

Cascianelli, Silvia, Ivan Molineris, Claudio Isella, Marco Masseroli,
and Enzo Medico. 2020. “Machine Learning for RNA Sequencing-Based
Intrinsic Subtyping of Breast Cancer.” *Scientific Reports* 10
(December). <https://doi.org/10.1038/s41598-020-70832-2>.

Dobin, Alexander, Carrie A. Davis, Felix Schlesinger, et al. 2013.
“STAR: Ultrafast Universal RNA-Seq Aligner.” *Bioinformatics* 29
(January): 15–21. <https://doi.org/10.1093/bioinformatics/bts635>.

Eide, Peter W., Jarle Bruun, Ragnhild A. Lothe, and Anita Sveen. 2017.
“CMScaller: An r Package for Consensus Molecular Subtyping of Colorectal
Cancer Pre-Clinical Models.” *Scientific Reports* 7 (December).
<https://doi.org/10.1038/s41598-017-16747-x>.

Foroutan, Momeneh, Dharmesh D. Bhuva, Ruqian Lyu, Kristy Horan, Joseph
Cursons, and Melissa J. Davis. 2018. “Single Sample Scoring of Molecular
Phenotypes.” *BMC Bioinformatics* 19: 404.
<https://doi.org/10.1186/s12859-018-2435-4>.

Gendoo, Deena M. A., Natchar Ratanasirigulchai, Markus S. Schröder, et
al. 2016. “Genefu: An r/Bioconductor Package for Computation of Gene
Expression-Based Signatures in Breast Cancer.” *Bioinformatics* 32
(April): 1097–99. <https://doi.org/10.1093/bioinformatics/btv693>.

Grossman, Robert L., Allison P. Heath, Vincent Ferretti, et al. 2016.
“Toward a Shared Vision for Cancer Genomic Data.” *New England Journal
of Medicine* 375: 1109–12. <https://doi.org/10.1056/NEJMp1607591>.

Hänzelmann, S., R. Castelo, and J. Guinney. 2013. “GSVA: Gene Set
Variation Analysis for Microarray and RNA-Seq Data.” *BMC
Bioinformatics* 14: 7. <https://doi.org/10.1186/1471-2105-14-7>.

Love, Michael I., Wolfgang Huber, and Simon Anders. 2014. “Moderated
Estimation of Fold Change and Dispersion for RNA-Seq Data with DESeq2.”
*Genome Biology* 15 (December).
<https://doi.org/10.1186/s13059-014-0550-8>.

Miyabayashi, Koji, Lindsey A. Baker, Astrid Deschênes, et al. 2020.
“Intraductal Transplantation Models of Human Pancreatic Ductal
Adenocarcinoma Reveal Progressive Transition of Molecular Subtypes.”
*Cancer Discovery* 10: 1566–89.
<https://doi.org/10.1158/2159-8290.CD-20-0133>.

Moffitt, Richard A., Raoud Marayati, Elizabeth L. Flate, et al. 2015.
“Virtual Microdissection Identifies Distinct Tumor- and Stroma-Specific
Subtypes of Pancreatic Ductal Adenocarcinoma.” *Nature Genetics* 47:
1168–78. <https://doi.org/10.1038/ng.3398>.

O’Kane, Grainne M., Barbara T. Grunwald, Gun Ho Jang, et al. 2020.
“GATA6 Expression Distinguishes Classical and Basal-like Subtypes in
Advanced Pancreatic Cancer.” *Clinical Cancer Research* 26 (September):
4901–10. <https://doi.org/10.1158/1078-0432.CCR-19-3724>.

Tiriac, Hervé, Pascal Belleau, Dannielle D. Engle, et al. 2018.
“Organoid Profiling Identifies Common Responders to Chemotherapy in
Pancreatic Cancer.” *Cancer Discovery* 8: 1112–29.
<https://doi.org/10.1158/2159-8290.CD-18-0349>.

Wang, Beibei, Linlin Huang, Shanliang Ye, Zhongwen Zheng, and Shanying
Liao. 2023. “Identification of Novel Prognostic Biomarkers That Are
Associated with Immune Microenvironment Based on GABA-Related Molecular
Subtypes in Gastric Cancer.” *Pharmacogenomics and Personalized
Medicine* 16: 665–79. <https://doi.org/10.2147/PGPM.S411862>.

Yersal, Ozlem. 2014. “Biological Subtypes of Breast Cancer: Prognostic
and Therapeutic Implications.” *World Journal of Clinical Oncology* 5:
412. <https://doi.org/10.5306/wjco.v5.i3.412>.

Zhang, Xun, Dizhi Jiang, Shunjia Li, Xinyu Zhang, Wendi Zheng, and Bo
Cheng. 2022. “A Signature-Based Classification of Lung Adenocarcinoma
That Stratifies Tumor Immunity.” *Frontiers in Oncology* 12: 1023833.
<https://doi.org/10.3389/fonc.2022.1023833>.
