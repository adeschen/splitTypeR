## Create the GDC_PDO_NormCounts.RDS file
##
## The gene expression of pancreatic ductal adenocarcinoma (PDAC)
## patient-derived organoids (PDOs) is downloaded from the NCI Genomic Data
## Commons (GDC), project ORGANOID-PANCREATIC. Only open-access files are
## used. The samples are identified by the GDC identifiers.
##
## Usage: Rscript create_GDC_NormCounts.R <download directory> <output file>

library(jsonlite)
library(DESeq2)
library(SummarizedExperiment)

args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args) == 2)
downloadDir <- args[1]
outputFile <- args[2]
dir.create(downloadDir, showWarnings=FALSE, recursive=TRUE)

## Select the open-access gene expression files for the tumor organoids
equalTo <- function(field, value) {
    list(op="=", content=list(field=field, value=value))
}
filters <- list(op="and", content=list(
    equalTo("cases.project.project_id", "ORGANOID-PANCREATIC"),
    equalTo("data_type", "Gene Expression Quantification"),
    equalTo("analysis.workflow_type", "STAR - Counts"),
    equalTo("cases.samples.tissue_type", "Tumor"),
    equalTo("access", "open")))
fields <- c("file_id", "md5sum", "access", "cases.submitter_id",
    "cases.demographic.sex_at_birth", "cases.samples.submitter_id",
    "cases.samples.tissue_type")
query <- paste0("https://api.gdc.cancer.gov/files?size=1000&fields=",
    paste(fields, collapse=","), "&filters=",
    URLencode(toJSON(filters, auto_unbox=TRUE), reserved=TRUE))
hits <- fromJSON(query, simplifyVector=FALSE)$data$hits

samples <- do.call(rbind, lapply(hits, FUN=function(x) {
    ## Each file must correspond to one sample from one case
    stopifnot(length(x$cases) == 1, length(x$cases[[1]]$samples) == 1)
    case <- x$cases[[1]]
    data.frame(Sample_ID=case$samples[[1]]$submitter_id,
        Case_ID=case$submitter_id,
        Sex_At_Birth=case$demographic$sex_at_birth,
        Tissue_Type=case$samples[[1]]$tissue_type,
        GDC_File_ID=x$file_id, access=x$access, md5=x$md5sum)
}))
stopifnot(all(samples$access == "open"), all(samples$Tissue_Type == "Tumor"),
    !anyDuplicated(samples$Sample_ID))
samples <- samples[order(as.integer(sub("^S", "", samples$Sample_ID))), ]

## Retain only one PDO per patient, so that the samples are independent
## The PDO with the lowest sample identifier is selected
samples <- samples[!duplicated(samples$Case_ID), ]
rownames(samples) <- samples$Sample_ID

## Download the missing files and validate their content
files <- file.path(downloadDir, paste0(samples$GDC_File_ID, ".tsv"))
isValid <- function() {
    !is.na(tools::md5sum(files)) & tools::md5sum(files) == samples$md5
}
toGet <- which(!isValid())
if (length(toGet) > 0) {
    options(timeout=600)
    download.file(paste0("https://api.gdc.cancer.gov/data/",
        samples$GDC_File_ID[toGet]), destfile=files[toGet],
        method="libcurl", quiet=TRUE)
}
stopifnot(all(isValid()))

## Extract the unstranded STAR counts
## The first lines contain the alignment statistics (N_unmapped, etc.)
readCounts <- function(file) {
    data <- read.delim(file, comment.char="#")
    data[grepl("^ENSG", data$gene_id), ]
}
allData <- lapply(files, FUN=readCounts)
genes <- allData[[1]][, c("gene_id", "gene_type", "gene_name")]
stopifnot(all(vapply(allData, FUN=function(x) {
    identical(x$gene_id, genes$gene_id)}, logical(1))))
counts <- vapply(allData, FUN=function(x) {as.integer(x$unstranded)},
    integer(nrow(genes)))
dimnames(counts) <- list(genes$gene_id, samples$Sample_ID)

## Retain the genes expressed in at least 20% of the PDOs
keep <- rowSums(counts > 0) >= 0.2 * ncol(counts)

## Normalize with the DESeq2 size factors
dds <- DESeqDataSetFromMatrix(countData=counts[keep, ],
    colData=samples["Sample_ID"], design=~ 1)
dds <- estimateSizeFactors(dds)

annotation <- DataFrame(genes[keep, ], row.names=genes$gene_id[keep])
se <- SummarizedExperiment(
    assays=list(normalizedCounts=counts(dds, normalized=TRUE)),
    rowData=annotation,
    colData=DataFrame(samples[, c("Sample_ID", "Case_ID", "Sex_At_Birth",
        "Tissue_Type", "GDC_File_ID")]))

saveRDS(se, file=outputFile, compress="xz")
