#' @title Parameter validation for the runSubtyping function
#' 
#' @description This function validates the parameters for the 
#' runSubtyping function. When a parameter is incorrect, a message is sent to 
#' the user before quitting the program.
#' 
#' @param geneLists a \code{list} containing signature gene lists. At least 
#' two signature gene lists must be present.
#' 
#' @param expectedCountsMatrixLog a log2-normalized gene expression data 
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
#'
#' @param permNbr an \code{integer} bigger than or equal to 5 representing the
#' number of permutation sampling done. 
#' 
#' @param upscaleNbr an \code{integer}, 2 or higher, representing the
#' number of values taken for the normal distribution for each sample to run 
#' the upscaling step. 
#' 
#' @param alpha a \code{numeric} between 0 and 1 (exclusive) representing the
#' significance level of the one-sided test done for each sample.
#' 
#' @return \code{TRUE} when all parameters are valid
#' 
#' @examples
#'
#' ## Create a list with 2 signatures
#' gList <- list()
#' gList[["signature1"]] <- c("ABC1", "ABC2", "SMAD3", "MUC12")
#' gList[["signature2"]] <- c("FYN", "RAS", "SMAD4")
#' 
#' ## Create a small gene matrix
#' expCounts <- matrix(data=rep(22:25, 15), nrow=4)
#' rownames(expCounts) <- c("ABC1", "RAS", "FYN", "SMAD3")
#' colnames(expCounts) <- c(paste0("Sample_", 1:15))
#' expCountsLog <- log2(expCounts + 1)
#' 
#' ## The function returns TRUE when all parameters are valid
#' splitTypeR:::validateRunSubtyping(geneLists=gList, 
#'      expectedCountsMatrixLog=expCountsLog, permRatio=0.8, permNbr=10, 
#'      upscaleNbr=20, alpha=0.05)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
validateRunSubtyping <- function(geneLists, expectedCountsMatrixLog, 
        permRatio, permNbr, upscaleNbr, alpha) {
    
    if (!(inherits(geneLists, "list") && length(geneLists) > 1)) {
        stop("The \'geneLists\' object must be a list with ",
            "at least 2 entries.")
    }

    if (!(inherits(expectedCountsMatrixLog, "matrix"))) {
        stop("The \'expectedCountsMatrixLog\' object must be a matrix.")
    }

    genes <- unique(unlist(geneLists, use.names=FALSE))

    if (sum(genes %in% rownames(expectedCountsMatrixLog)) < 1) {
        stop("None of the genes in the signatures are present in the row ", 
            "names of the \'expectedCountsMatrixLog\' matrix.")
    }
    
    test01 <- lapply(geneLists, FUN=function(x) 
                    {sum(x %in% rownames(expectedCountsMatrixLog)) > 0})

    if (!all(unlist(test01))){
        stop("For at least one gene signature, none of the genes are present ", 
            "in the row names of the \'expectedCountsMatrixLog\' matrix.")
    }

    test02 <- lapply(geneLists, FUN=function(x) 
                    {sum(x %in% rownames(expectedCountsMatrixLog)) > 1})

    if (!all(unlist(test02))){
        stop("For at least one gene signature, only one gene is present ", 
            "in the row names of the \'expectedCountsMatrixLog\' matrix.")
    }

    return(validateRunSubtypingSubSection(nbAll=ncol(expectedCountsMatrixLog), 
        permRatio=permRatio, permNbr=permNbr, upscaleNbr=upscaleNbr, 
        alpha=alpha))
}

#' @title Permutation parameters validation for the runSubtyping function
#' 
#' @description This function validates the permutation parameters for the 
#' runSubtyping function. When a parameter is incorrect, a message is sent to 
#' the user before quitting the program.
#' 
#' @param nbAll an \code{integer} representing the total number of samples 
#' present in the expression matrix. 
#' 
#' @param permRatio a \code{numeric} between 0 and 1 representing the
#' number of samples that are retained for the permutation step. The 
#' rounded value of the number of samples multiplied by this \code{numeric}  
#' should be lower than the total number of samples so that the 
#' permutation step is not done on the entire cohort.
#'
#' @param permNbr an \code{integer} bigger than or equal to 5 representing the
#' number of permutation samplings done. 
#' 
#' @param upscaleNbr an \code{integer}, 2 or higher, representing the
#' number of values taken from the normal distribution for each sample to run 
#' the upscaling step. 
#' 
#' @param alpha a \code{numeric} between 0 and 1 (exclusive) representing the
#' significance level of the one-sided test done for each sample.
#' 
#' @return \code{TRUE} when all parameters are valid
#' 
#' @examples
#' 
#' ## The function returns TRUE when all parameters are valid
#' splitTypeR:::validateRunSubtypingSubSection(nbAll=15, permRatio=0.8, 
#'     permNbr=10, upscaleNbr=10, alpha=0.05)
#' 
#' @author Astrid Deschênes
#' @importFrom S4Vectors isSingleNumber
#' @encoding UTF-8
#' @keywords internal
validateRunSubtypingSubSection <- function(nbAll, permRatio, permNbr, 
    upscaleNbr, alpha) {
    
    if (!(isSingleNumber(permRatio) && permRatio > 0 && 
            permRatio < 1)) {
        stop("The \'permRatio\' must be a numeric between 0 and 1.")
    }

    if (!(isSingleNumber(permNbr) && permNbr == round(permNbr) && 
            permNbr >= 5)) {
        stop("The \'permNbr\' must be an integer higher than or equal to 5.")
    }

    nb <- round(nbAll * permRatio)

    if (nb == nbAll) {
        stop("The \'permRatio\' is too close to one. All samples are ", 
            "selected for the permutation step rather than a subset.")
    }

    if (permNbr > choose(nbAll, nb)) {
        stop("The \'permNbr\' is too high for the number of samples. ",
            "The number of unique combinations for selecting ", nb, 
            " out of ", nbAll, " samples is ", choose(nbAll, nb), ".")
    }  

    if (!(isSingleNumber(upscaleNbr) && upscaleNbr == round(upscaleNbr) && 
            upscaleNbr >= 2)) {
        stop("The \'upscaleNbr\' must be an integer equal to or ", 
            "higher than 2.")
    }

    if (!(isSingleNumber(alpha) && alpha > 0 && alpha < 1)) {
        stop("The \'alpha\' must be a numeric between 0 and 1.")
    }
    
    return(TRUE)    
}