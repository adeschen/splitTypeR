### Unit tests for externalGraphFunctions functions

library(splitTypeR)
library(testthat)

data("expNormalCountsDemo")
data("signaturesDemo")


#############################################################################
### Tests plotDensityWithUpscalingSamplesBinomal() 
#############################################################################

test_that("plotDensityWithUpscalingSamplesBimodal() must return an error when x is a list", {
    
    error_message <- "The x object must be of class \'SplitTypeRdata\'."
    
    gList <- list()
    gList[["test"]] <- c("ABC1", "ABC2")
    
    expect_error(plotDensityWithUpscalingSamplesBimodal(x=gList, 
        signature="test"), error_message)
})

test_that("plotDensityWithUpscalingSamplesBimodal() must return an error when signature is not in object", {

    error_message <- paste0("The signature \'DO_NOT_TEST\' must be present ", 
        "in the 'SplitTypeRdata\' object.")
    
    set.seed(1221)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    expect_error(plotDensityWithUpscalingSamplesBimodal(x=results, 
        signature="DO_NOT_TEST"), error_message)
})

test_that("plotDensityWithUpscalingSamplesBimodal() must return an error when x is not bimodal", {
    
    error_message <- "The x object must contain a distribution model (model slot)."
    
    set.seed(121)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=5, upscaleNbr=3)
    
    model(results) <- NULL

    expect_error(plotDensityWithUpscalingSamplesBimodal(x=results, 
        signature="Basal-like"), error_message, 
        fixed=TRUE)
})

test_that("plotDensityWithUpscalingSamplesBimodal() must return NULL invisibly when all parameters valid", {
    
    set.seed(121)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=10, upscaleNbr=5)

    ## Use a null device to prevent the creation of a Rplots.pdf file
    pdf(NULL)
    expect_invisible(res <- plotDensityWithUpscalingSamplesBimodal(x=results,
        signature="Basal-like"))
    expect_null(res)
    dev.off()
})

test_that("plotDensityWithUpscalingSamplesBimodal() must restore the graphical parameters", {
    
    set.seed(121)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=10, upscaleNbr=5)

    ## Use a null device to prevent the creation of a Rplots.pdf file
    pdf(NULL)
    parBefore <- par(no.readonly=TRUE)
    plotDensityWithUpscalingSamplesBimodal(x=results, signature="Basal-like")
    parAfter <- par(no.readonly=TRUE)
    dev.off()
    
    expect_equal(parAfter$lwd, parBefore$lwd)
    expect_equal(parAfter$new, parBefore$new)
})

#############################################################################
### Tests plotPermutationSamplesDistribution() 
#############################################################################

test_that("plotPermutationSamplesDistribution() must return an error when x is a list", {
    
    error_message <- "The x object must be of class \'SplitTypeRdata\'."
    
    gList <- list()
    gList[["test"]] <- c("ABC1", "ABC2")
    
    expect_error(plotPermutationSamplesDistribution(x=gList, 
        signature="test", samples=c("sample_1", "sample_2")), error_message)
})

test_that("plotPermutationSamplesDistribution() must return an error when the signature is not in the object", {
    
    error_message <- paste0("The signature \'DO_NOT_TEST\' must be present ", 
        "in the 'SplitTypeRdata\' object.")
    
    set.seed(1221)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=log2(expNormalCountsDemo + 1), 
        permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    expect_error(plotPermutationSamplesDistribution(x=results, 
        signature="DO_NOT_TEST", samples=c("sample_1", "sample_2")), 
        error_message)
})

test_that("plotPermutationSamplesDistribution() must return an error when one sample is not in the object", {
    
    error_message <- paste0("All the samples must all be present in ", 
                    "the \'SplitTypeRdata\' object")
    
    set.seed(1221)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    expect_error(plotPermutationSamplesDistribution(x=results, 
        signature="Basal-like", 
        samples=c("sample_154", "sample_2")), error_message)
})

test_that("plotPermutationSamplesDistribution() must return a ggplot object when successful", {
    
    set.seed(1241)

    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
        expectedCountsMatrixLog=expNormalCountsDemo, 
        permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    resultGraph <- plotPermutationSamplesDistribution(x=results, 
        signature="Basal-like", 
        samples=c("Patient_3", "Patient_13", "Patient_29"))

    expect_true(inherits(resultGraph, "ggplot"))
})


#############################################################################
### Tests plotPermutationSamplesNormal() 
#############################################################################

test_that("plotPermutationSamplesNormal() must return an error when x is a list", {
    
    error_message <- "The x object must be of class \'SplitTypeRdata\'."
    
    gList <- list()
    gList[["test"]] <- c("ABC1", "ABC2")
    
    expect_error(plotPermutationSamplesNormal(x=gList, signature="test"), 
                 error_message)
})

test_that("plotPermutationSamplesNormal() must return an error when signature is not in object", {
    
    error_message <- paste0("The signature \'DO_NOT_TEST\' must be present ", 
                            "in the 'SplitTypeRdata\' object.")
    
    set.seed(1221)
    
    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
                expectedCountsMatrixLog=log2(expNormalCountsDemo+1), 
                permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    expect_error(plotPermutationSamplesNormal(x=results, 
                        signature="DO_NOT_TEST"), error_message)
})

test_that("plotPermutationSamplesNormal() must return an error when one sample is not in the object", {
    
    error_message <- paste0("All the samples must all be present in ", 
                                "the \'SplitTypeRdata\' object")
    
    set.seed(1221)
    
    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
                                   expectedCountsMatrixLog=expNormalCountsDemo, 
                                   permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    expect_error(plotPermutationSamplesNormal(x=results, 
            signature="Basal-like", 
            samples=c("sample_154", "sample_2")), error_message)
})

test_that("plotPermutationSamplesNormal() must return a ggplot object when successful", {
    
    set.seed(1241)
    
    results <- runSubtypingBimodal(geneLists=signaturesDemo, 
                expectedCountsMatrixLog=log2(expNormalCountsDemo+1), 
                permRatio=0.75, permNbr=10, upscaleNbr=5)
    
    resultGraph <- plotPermutationSamplesNormal(x=results, 
            signature="Basal-like", 
        samples=c("Patient_3", "Patient_13", "Patient_29"))
    
    expect_true(inherits(resultGraph, "ggplot"))
})
