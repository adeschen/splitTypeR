# Transcriptomic classification using mixture of normal distributions

The `splitTypeR` package provides an automated statistical framework for
classifying heterogeneous biological samples based on gene signature
lists, effectively isolating signature-positive samples. This
classification method is designed for bulk transcriptomic datasets.

## Details

The workflow begins by calculating a Gene Set Variation Analysis (GSVA)
score for each sample to quantify the relative pathway activity. A
subsequent permutation step extracts sample-specific standard deviations
to capture the variance. By combining these metrics, the package
establishes a unique normal distribution for each sample. Through an
up-scaling step, values are randomly drawn from these individual
distributions and pooled to construct a comprehensive mixture of normal
distributions that represent the entire sample population.

Within this mixture model, the sub-distribution with the lower mean
value is designated as the alternative distribution. The framework
applies a hypothesis-testing approach in which the null hypothesis
posits that a sample belongs to this alternative distribution. Samples
that successfully reject the null hypothesis are assigned to the
signature classification. Conversely, samples that fail to reject the
null hypothesis remain unclassified.

By automating the classification workflow, the `splitTypeR` package
provides an objective method to identify patient or sample subgroups in
heterogeneous transcriptomic datasets.

## See also

- [runSubtypingBimodal](https://adeschen.github.io/splitTypeR/reference/runSubtypingBimodal.md)
  for the classification of heterogeneous biological samples based on
  gene signature lists using a mixture of two normal distributions

- [getGeneSignaturesNames](https://adeschen.github.io/splitTypeR/reference/getGeneSignaturesNames.md)
  for the names of the available and ready-to-use gene signature lists

- [getGeneSignatures](https://adeschen.github.io/splitTypeR/reference/getGeneSignatures.md)
  for the available and ready-to-use gene signature lists

- [getGenesInSignature](https://adeschen.github.io/splitTypeR/reference/getGenesInSignature.md)
  for the genes of a specific ready-to-use gene signature list

- [SplitTypeRdata-class](https://adeschen.github.io/splitTypeR/reference/SplitTypeRdata-class.md)
  for the object returned by
  [runSubtypingBimodal](https://adeschen.github.io/splitTypeR/reference/runSubtypingBimodal.md),
  whose content is accessed with the getters
  [signatures](https://adeschen.github.io/splitTypeR/reference/signatures.md),
  [gsvaResults](https://adeschen.github.io/splitTypeR/reference/gsvaResults.md),
  [permutations](https://adeschen.github.io/splitTypeR/reference/permutations.md),
  [standardDeviation](https://adeschen.github.io/splitTypeR/reference/standardDeviation.md),
  [upscaling](https://adeschen.github.io/splitTypeR/reference/upscaling.md),
  [model](https://adeschen.github.io/splitTypeR/reference/model.md),
  [threshold](https://adeschen.github.io/splitTypeR/reference/threshold.md)
  and
  [classification](https://adeschen.github.io/splitTypeR/reference/classification.md)

- [plotPermutationSamplesDistribution](https://adeschen.github.io/splitTypeR/reference/plotPermutationSamplesDistribution.md)
  for a graph of the enrichment results obtained during the permutation
  step for selected samples

- [plotPermutationSamplesNormal](https://adeschen.github.io/splitTypeR/reference/plotPermutationSamplesNormal.md)
  for violin plots of the enrichment results obtained during the
  permutation step for selected samples

- [plotDensityWithUpscalingSamplesBimodal](https://adeschen.github.io/splitTypeR/reference/plotDensityWithUpscalingSamplesBimodal.md)
  for a graph of the signature and alternative distributions obtained
  from the up-scaling step

## Author

Astrid Deschênes, Pascal Belleau

Maintainer: Astrid Deschênes \<adeschen@hotmail.com\>
