#' @title Classification of heterogeneous biological samples 
#' based on gene signature lists using a mixture of two normal distributions
#'
#' @description This function classifies heterogeneous biological samples 
#' based on gene signature lists, effectively isolating signature-positive 
#' samples through an automated statistical framework. 
#' 
#' The workflow begins by calculating a Gene Set Variation Analysis (GSVA) 
#' score for each sample to quantify the relative pathway activity. A 
#' subsequent permutation step extracts sample-specific standard 
#' deviations to capture the variance. By combining these metrics, a unique 
#' normal distribution is established for each sample. Through an up-scaling 
#' step, values are randomly drawn from these individual distributions 
#' and pooled to construct a comprehensive mixture of normal 
#' distributions that represent the entire sample population. A 
#' hypothesis-testing approach in which the null hypothesis posits that a 
#' sample belongs to this alternative distribution with the lower mean is 
#' applied. Samples that successfully reject the null hypothesis are 
#' assigned to the signature classification. 
#'
#' @param geneLists a \code{list} containing signature gene lists. At least 
#' two signature gene lists must be present.
#'
#' @param expectedCountsMatrixLog  a log2-normalized gene expression data 
#' \code{matrix} with rows corresponding to genes and columns to samples. 
#' Other data can also be used as long as it conforms with the Gaussian 
#' behavior. As examples, log2(TPM + 1), log2(CPM + 1), or vst(counts) would 
#' be acceptable.
#'
#' @param permRatio a \code{numeric} between 0 and 1 representing the
#' number of samples that are retained for the permutation step. The 
#' rounded value of the number of samples multiplied by this \code{numeric}  
#' should be lower than the total number of samples so that the 
#' permutation step is not done on the entire cohort.
#' Default: \code{0.75}.
#'
#' @param permNbr an \code{integer}, 5 or higher, representing the
#' number of permutation sampling done. In addition, the number of permutations 
#' must be lower than or equal to the total number of unique permutations 
#' possible with the dataset considering the parameters selected by the user. 
#' Default: \code{20}.
#' 
#' @param upscaleNbr an \code{integer}, 2 or higher, representing the
#' number of values taken for the normal distribution for each sample to run 
#' the up-scaling step. Default: \code{10}.
#'
#' @param alpha a \code{numeric} between 0 and 1 (exclusive) representing the
#' significance level of the one-sided test done for each sample. A sample 
#' is assigned to a signature when its unadjusted p-value is lower than 
#' \code{alpha}. The classification threshold is the (1 - \code{alpha}) 
#' quantile of the "low-mean" distribution. Default: \code{0.05}.
#'
#' @return a \code{SplitTypeRdata} object containing the signature-specific  
#' classification for each sample as well as all the results generated at 
#' each step of the statistical workflow. The results can be accessed with 
#' the getters (\code{signatures()}, \code{gsvaResults()}, 
#' \code{permutations()}, \code{standardDeviation()}, \code{upscaling()}, 
#' \code{model()}, \code{threshold()} and \code{classification()}). The 
#' classification includes, for each sample, the one-sided p-value and the 
#' p-value adjusted across samples with the Benjamini-Hochberg method.
#' 
#' @examples
#'
#' ## Loading signatures
#' data("signaturesDemo")
#'
#' ## Load demo normalized expected counts for 30 patients
#' data("expNormalCountsDemo")
#' 
#' ## Fix seed for reproducibility
#' set.seed(121)
#' 
#' ## Run classification on the 30 patients using 20 permutations on 75% of 
#' ## the dataset, and 10 points per patient for the up-scaling step
#' results <- runSubtypingBimodal(geneLists=signaturesDemo, 
#'     expectedCountsMatrixLog=expNormalCountsDemo, 
#'     permRatio=0.75, permNbr=20, upscaleNbr=10)
#'
#' @author Astrid Deschênes
#' @importFrom GSVA gsvaParam gsva
#' @encoding UTF-8
#' @export
runSubtypingBimodal <- function(geneLists, expectedCountsMatrixLog, 
    permRatio=0.75, permNbr=20, upscaleNbr=10, alpha=0.05) {

    ## Validate parameters
    validateRunSubtyping(geneLists=geneLists,
        expectedCountsMatrixLog=expectedCountsMatrixLog, permRatio=permRatio, 
        permNbr=permNbr, upscaleNbr=upscaleNbr, alpha=alpha)

    ## If fewer than 10 samples, a warning
    if (ncol(expectedCountsMatrixLog) < 10) {
        warning("! A minimum of 10 samples is recommended to run a GSVA ", 
            "analysis.")
    }
    
    ## Retain genes present in the expression matrix
    genes <- unique(unlist(geneLists, use.names=FALSE))
    genes <- genes[genes %in% rownames(expectedCountsMatrixLog)]

    ## Subset matrix to retained genes
    retained <- expectedCountsMatrixLog[genes, ]

    ## Object that will contain all results
    finalSaveData <- SplitTypeRdata(signatures=geneLists)
    
    ## GSVA on the real dataset
    gsvaParameter <- gsvaParam(exprData=as.matrix(retained),
        geneSets=geneLists)
    resGSVA <- gsva(param=gsvaParameter, verbose=FALSE)
    gsvaResults(finalSaveData) <- resGSVA

    ## Permutation step
    permResult <- permuteGSVA(geneLists=geneLists, countMatrix=retained, 
        permRatio=permRatio, permNbr=permNbr)
    permutations(finalSaveData) <- permResult$PERMUTATIONS
    standardDeviation(finalSaveData) <- permResult$SD

    ## Up-scaling step
    normResult <- extractFromNormalDist(geneLists=geneLists, gsvaRes=resGSVA, 
        gsvaSD=permResult$SD, nbValues=upscaleNbr)
    upscaling(finalSaveData) <- normResult

    ## Mixture of normal distributions step
    resMix <- normalMix(geneLists=geneLists, resultNorm=normResult)
    model(finalSaveData) <- resMix

    ## Classification threshold of each signature
    threshold(finalSaveData) <- calculateThreshold(geneLists=geneLists, 
        modelMix=resMix, alpha=alpha)
    
    ## Classification step
    resClass <- sampleClassification(geneLists=geneLists, gsvaRes=resGSVA, 
            modelMix=resMix, alpha=alpha)
    classification(finalSaveData) <- resClass
    
    return(finalSaveData)
}

#' @title List the names of the available signatures
#'
#' @description The function lists the names of all the available signatures.
#'
#' @return a \code{vector} of available signature names
#'
#' @details
#' 
#' The PDAC PDO classical and basal-like signatures are 
#' associated with this publication:
#' 
#' Tiriac et al. Organoid Profiling Identifies Common Responders to 
#' Chemotherapy in Pancreatic Cancer. Cancer Discov. 2018 Sep;8(9):1112-1129. 
#' doi: 10.1158/2159-8290.CD-18-0349. Epub 2018 May 31. PMID: 29853643; 
#' PMCID: PMC6125219.
#' 
#' @examples
#'
#' ## Print the names of the available signatures
#' getGeneSignaturesNames()
#'
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
getGeneSignaturesNames <- function() {
    return(names(internalSignatures))
}


#' @title Return the selected gene list signatures
#'
#' @description The function returns the selected gene list signatures.
#'
#' @param nameList a \code{list} of signature names. At least one name is 
#' required. The signature names must all be present in the gene list 
#' signatures. When \code{NULL}, all gene signatures are returned. 
#' Default: \code{NULL}. 
#' 
#' @return a \code{list} of selected signatures. Each signature is composed of 
#' a \code{vector} of gene names.
#' 
#' @details
#' 
#' The PDAC PDO classical and basal-like signatures are 
#' associated with this publication:
#' 
#' Tiriac et al. Organoid Profiling Identifies Common Responders to 
#' Chemotherapy in Pancreatic Cancer. Cancer Discov. 2018 Sep;8(9):1112-1129. 
#' doi: 10.1158/2159-8290.CD-18-0349. Epub 2018 May 31. PMID: 29853643; 
#' PMCID: PMC6125219.
#' 
#' @examples
#'
#' ## Extract the basal-like signature from Tiriac et al 2018
#' getGeneSignatures(nameList=c("Tiriac_PDAC_PDO_Basal_like"))
#'
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
getGeneSignatures <- function(nameList=NULL) {
    if (!is.null(nameList) &&!(is.character(nameList) && 
                        is.vector(nameList))) {
        stop("The \'nameList\' parameter must be a vector of characters ", 
            "representing the selected signature names or \'NULL\'.")
    }

    if (!is.null(nameList) && !all(nameList %in% names(internalSignatures))) {
        stop("At least one signature is not available.")
    }

    res <- internalSignatures
    if (!is.null(nameList)) {
        res <- internalSignatures[nameList]
    }

    return(res)
}



#' @title Return the genes for a specific signature
#'
#' @description The function returns the genes for the selected signature.
#'
#' @param name a \code{character} string representing the name of the 
#' signature names. The signature name must all be present in the gene list 
#' signatures. 
#' 
#' @return a \code{list} of genes associated to a specific signature. 
#' 
#' @details
#' 
#' The PDAC PDO classical and basal-like signatures are 
#' associated with this publication:
#' 
#' Tiriac et al. Organoid Profiling Identifies Common Responders to 
#' Chemotherapy in Pancreatic Cancer. Cancer Discov. 2018 Sep;8(9):1112-1129. 
#' doi: 10.1158/2159-8290.CD-18-0349. Epub 2018 May 31. PMID: 29853643; 
#' PMCID: PMC6125219.
#' 
#' @examples
#'
#' ## Extract the genes for the basal-like signature from Tiriac et al 2018
#' getGenesInSignature(name="Tiriac_PDAC_PDO_Basal_like")
#'
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
getGenesInSignature <- function(name) {
    if (!(is.character(name) && length(name) == 1)) {
        stop("The \'name\' parameter must be one string of characters ", 
                "representing the selected signature name.")
    }
    
    if (!(name %in% names(internalSignatures))) {
        stop("The signature is not available.")
    }
    
    return(internalSignatures[[name]])
}