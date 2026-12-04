#' @title Class Union for list or NULL
#' 
#' @description A virtual class that groups list and \code{NULL} 
#' together.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' 
#' @name ListOrNULL-class
#' @rdname ListOrNULL-class
#' @keywords internal
setClassUnion("ListOrNULL", members = c("list", "NULL"))


#' @title Class Union for matrix or NULL
#' 
#' @description A virtual class that groups matrix and \code{NULL} 
#' together.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' 
#' @name MatrixOrNULL-class
#' @rdname MatrixOrNULL-class
#' @keywords internal
setClassUnion("MatrixOrNULL", members = c("matrix", "NULL"))


#' @title An S4 class to represent the splitTypeR data
#'
#' @slot signatures \code{NULL} or a \code{list} of the genes   
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @slot gsvaResults \code{NULL} or a  \code{numeric} \code{matrix} with 
#' the sample GSVA results for each signature. The \code{matrix} should 
#' have one row per signature. 
#' Default: \code{NULL}.
#' 
#' @slot permutations \code{NULL} or a \code{list} of the permutations results  
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @slot standardDeviation \code{NULL} or a \code{list} of the sample standard 
#' deviation for each signature. The \code{list} should have one entry 
#' per signature. 
#' Default: \code{NULL}.
#' 
#' @slot upscaling \code{NULL} or a \code{list} of the upscaling data 
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @slot model \code{NULL} or a \code{list} of the mixture models calculated 
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @slot threshold \code{NULL} or a \code{list} of the classification 
#' thresholds for each signature. The threshold corresponds to the 95th 
#' percentile of the "low-mean" distribution of the mixture model. The 
#' \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @slot classification \code{NULL} or a \code{list} of the classification for 
#' each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @aliases SplitTypeRdata-class
#' @name SplitTypeRdata-class
#' @rdname SplitTypeRdata-class
#' 
#' @keywords classes
#' @exportClass SplitTypeRdata
#' @export
setClass("SplitTypeRdata",
        slots = c(
            signatures="ListOrNULL",
            gsvaResults="MatrixOrNULL",
            permutations="ListOrNULL",
            standardDeviation="ListOrNULL",
            upscaling="ListOrNULL",
            model="ListOrNULL",
            threshold="ListOrNULL",
            classification="ListOrNULL"
        ),
        prototype = list(
            signatures=NULL,
            gsvaResults=NULL,
            permutations=NULL,
            standardDeviation=NULL,
            upscaling=NULL,
            model=NULL,
            threshold=NULL,
            classification=NULL
        )
)

## Slots that contain one entry per signature
perSignatureSlots <- c("permutations", "standardDeviation", "upscaling",
    "model", "threshold", "classification")

## TRUE when the entry is a single NA value, used for a signature
## for which the mixture model could not be calculated
isSingleNA <- function(x) {
    length(x) == 1 && !is.list(x) && is.na(x)
}

## Validate the signatures slot
validateSignaturesSlot <- function(signatures) {
    sNames <- names(signatures)
    if (length(signatures) == 0 || is.null(sNames) || any(sNames == "") ||
            anyDuplicated(sNames) > 0) {
        return(paste0("the 'signatures' slot must be a list with a ",
            "unique non-empty name for each signature"))
    }
    if (!all(vapply(signatures, is.character, logical(1)))) {
        return(paste0("each entry of the 'signatures' slot must be a ",
            "character vector of gene names"))
    }
    character(0)
}

## Validate that the slots match the signatures
validateSignatureNames <- function(object) {
    sNames <- names(object@signatures)
    msg <- character(0)
    gsva <- object@gsvaResults
    if (!is.null(gsva) && (!is.numeric(gsva) || nrow(gsva) != length(sNames)
            || !setequal(rownames(gsva), sNames))) {
        msg <- c(msg, paste0("the 'gsvaResults' slot must be a numeric ",
            "matrix with one row per signature (row names identical to ",
            "the signature names)"))
    }
    for (slotName in perSignatureSlots) {
        value <- slot(object, slotName)
        if (!is.null(value) && !identical(names(value), sNames)) {
            msg <- c(msg, paste0("the names of the '", slotName, "' slot ",
                "must be identical to the signature names"))
        }
    }
    thr <- object@threshold
    if (!is.null(thr) && !all(vapply(thr, function(x) {
            isSingleNA(x) || (is.numeric(x) && length(x) == 1)},
            logical(1)))) {
        msg <- c(msg, paste0("each entry of the 'threshold' slot must be a ",
            "single numeric value or NA"))
    }
    msg
}

## Validate that the slots match the samples of the GSVA results
validateSampleNames <- function(object) {
    samples <- colnames(object@gsvaResults)
    if (is.null(samples)) return(character(0))
    getNames <- list(standardDeviation=names, permutations=rownames,
        upscaling=rownames, classification=rownames)
    msg <- character(0)
    for (slotName in names(getNames)) {
        value <- slot(object, slotName)
        ok <- vapply(value, function(x) {
            isSingleNA(x) || identical(getNames[[slotName]](x), samples)},
            logical(1))
        if (!all(ok)) {
            msg <- c(msg, paste0("the samples of the '", slotName, "' slot ",
                "must be identical to the samples (column names) of the ",
                "'gsvaResults' slot"))
        }
    }
    msg
}

## Validation
setValidity("SplitTypeRdata", function(object) {

    otherSlots <- c("gsvaResults", perSignatureSlots)
    if (is.null(object@signatures)) {
        filled <- !vapply(otherSlots, function(s) is.null(slot(object, s)),
            logical(1))
        if (any(filled)) {
            return(paste0("the 'signatures' slot must be set when the ",
                "following slots are set: ",
                paste0(otherSlots[filled], collapse=", ")))
        }
        return(TRUE)
    }

    msg <- validateSignaturesSlot(object@signatures)
    if (length(msg) == 0) {
        msg <- c(validateSignatureNames(object), validateSampleNames(object))
    }

    if (length(msg) == 0) TRUE else msg
})


#' Show a summary of a SplitTypeRdata object
#'
#' @description A function that displays a summary of a
#' \code{SplitTypeRdata} object: the signatures with their number of genes,
#' the number of samples, the steps of the method that have been run and,
#' for each signature, the number of samples assigned to the signature. The
#' function is called when the object is printed at the console.
#'
#' @param object a \code{SplitTypeRdata} object.
#'
#' @return \code{NULL}, invisibly. The function is called for its side
#' effect: the summary of the object is displayed at the console.
#'
#' @examples
#'
#' ## Two demo signatures
#' sign <- list("SignatureA"=c("EGFR", "CTTN", "ACTB"),
#'     "SignatureB"=c("ACTR2", "AKT1"))
#'
#' ## Create a SplitTypeRdata object with the signatures
#' demo <- SplitTypeRdata(signatures=sign)
#'
#' ## Show the summary of the object
#' demo
#'
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods show slot
#' @export
setMethod("show", "SplitTypeRdata", function(object) {

    cat("A SplitTypeRdata object\n")

    ## Signatures with their number of genes
    sign <- object@signatures
    if (is.null(sign)) {
        cat("Signatures: none\n")
    } else {
        nbGenes <- lengths(sign)
        cat("Signatures (", length(sign), "): ",
            paste0(names(sign), " (", nbGenes, 
                ifelse(nbGenes == 1, " gene)", " genes)"), collapse=", "), 
            "\n", sep="")
    }

    ## Number of samples
    if (!is.null(object@gsvaResults)) {
        cat("Samples: ", ncol(object@gsvaResults), "\n", sep="")
    }

    ## Steps of the method that have been run
    steps <- c("gsvaResults", "permutations", "standardDeviation",
        "upscaling", "model", "threshold", "classification")
    done <- vapply(steps, function(s) !is.null(slot(object, s)), logical(1))
    cat("Completed steps: ", if (any(done))
        paste(steps[done], collapse=", ") else "none", "\n", sep="")

    ## Number of samples assigned to each signature
    classRes <- object@classification
    if (!is.null(classRes)) {
        cat("Classification:\n")
        for (i in names(classRes)) {
            if (all(is.na(classRes[[i]]))) {
                cat("  ", i, ": mixture model not available\n", sep="")
            } else {
                nbAssigned <- sum(classRes[[i]]$classification == i)
                cat("  ", i, ": ", nbAssigned, " assigned, ",
                    nrow(classRes[[i]]) - nbAssigned, " unclassified\n",
                    sep="")
            }
        }
        cat("Use classification() to get the classification of each",
            "sample.\n")
    }

    invisible(NULL)
})


###########################################################################
## All the getter functions for the SplitTypeRdata class
###########################################################################

#' Generic function for getting the signatures slot in a class
#' 
#' @description A generic function for getting the signatures slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(signatures="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", signatures="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # signatures(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("signatures", function(x) standardGeneric("signatures"))


#' Getter for the signatures slot in a SplitTypeRdata class
#' 
#' @description A function for getting the signatures slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the genes for each signature. 
#' The \code{list} should have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the signature slot for the object
#' signatures(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' 
#' @export
setMethod("signatures", "SplitTypeRdata", function(x) {
    return(x@signatures)
})


#' Generic function for getting the gsvaResults slot in a class
#' 
#' @description A generic function for getting the gsvaResults slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(gsvaResults="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", gsvaResults="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # gsvaResults(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("gsvaResults", function(x) standardGeneric("gsvaResults"))


#' Getter for the signatures slot in a SplitTypeRdata class
#' 
#' @description A function for getting the gsvaResults slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{matrix} of the GSVA results for each 
#' signature. The \code{matrix} should have one row per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the gsvaResults slot for the object
#' gsvaResults(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' 
#' @export
setMethod("gsvaResults", "SplitTypeRdata", function(x) {
    return(x@gsvaResults)
})


#' Generic function for getting the permutations slot in a class
#' 
#' @description A generic function for getting the permutations slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(permutations="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", permutations="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # permutations(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("permutations", function(x) standardGeneric("permutations"))


#' Getter for the permutations slot in a SplitTypeRdata class
#' 
#' @description A function for getting the permutations slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the permutation results for 
#' each signature. The \code{list} should have one entry per signature.
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the permutations slot for the object
#' permutations(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("permutations", "SplitTypeRdata", function(x) {
    return(x@permutations)
})


#' Generic function for getting the standardDeviation slot in a class
#' 
#' @description A generic function for getting the standardDeviation slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(standardDeviation="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", standardDeviation="123")
#' 
# # Call the generic (assuming a method is implemented)
# # standardDeviation(obj)
#' 
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("standardDeviation", function(x) 
        standardGeneric("standardDeviation"))


#' Getter for the standardDeviation slot in a SplitTypeRdata class
#' 
#' @description A function for getting the standardDeviation slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the sample standard deviation 
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the sd slot for the object
#' standardDeviation(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("standardDeviation", "SplitTypeRdata", function(x) {
    return(x@standardDeviation)
})


#' Generic function for getting the upscaling slot in a class
#' 
#' @description A generic function for getting the upscaling slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(upscaling="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", upscaling="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # upscaling(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("upscaling", function(x) 
    standardGeneric("upscaling"))


#' Getter for the upscaling slot in a SplitTypeRdata class
#' 
#' @description A function for getting the upscaling slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the upscaling data for each 
#' signature. The \code{list} should have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the upscaling slot for the object
#' upscaling(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("upscaling", "SplitTypeRdata", function(x) {
    return(x@upscaling)
})


#' Generic function for getting the model slot in a class
#' 
#' @description A generic function for getting the model slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(model="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", model="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # model(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("model", function(x) 
    standardGeneric("model"))


#' Getter for the model slot in a SplitTypeRdata class
#' 
#' @description A function for getting the model slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the mixture models calculated  
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the model slot for the object
#' model(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("model", "SplitTypeRdata", function(x) {
    return(x@model)
})


#' Generic function for getting the threshold slot in a class
#' 
#' @description A generic function for getting the threshold slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(threshold="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", threshold="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # threshold(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("threshold", function(x) 
    standardGeneric("threshold"))


#' Getter for the threshold slot in a SplitTypeRdata class
#' 
#' @description A function for getting the threshold slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the classification thresholds  
#' for each signature. The threshold corresponds to the 95th percentile of 
#' the "low-mean" distribution of the mixture model. The \code{list} should 
#' be have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the threshold slot for the object
#' threshold(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("threshold", "SplitTypeRdata", function(x) {
    return(x@threshold)
})


#' Generic function for getting the classification slot in a class
#' 
#' @description A generic function for getting the classification slot in a 
#' class. The function is implemented for the \code{SplitTypeRdata} class.
#' 
#' @param x an object.
#' 
#' @return an object.
#' 
#' @examples
#' 
#' # Define a dummy class to show usage
#' setClass("MyClass", slots = list(classification="character"))
#' 
#' # Create an instance
#' obj <- new("MyClass", classification="123")
#' 
#' # Call the generic (assuming a method is implemented)
#' # classification(obj)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setGeneric("classification", function(x) 
    standardGeneric("classification"))


#' Getter for the classification slot in a SplitTypeRdata class
#' 
#' @description A function for getting the classification slot in a 
#' \code{SplitTypeRdata} class. 
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @return \code{NULL} or a \code{list} of the classification 
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @examples
#' 
#' ## Create a SplitTypeRdata object
#' splitData <- SplitTypeRdata()
#' 
#' ## Extract the model slot for the object
#' classification(splitData)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @export
setMethod("classification", "SplitTypeRdata", function(x) {
    return(x@classification)
})

###########################################################################
## All the setter functions for the SplitTypeRdata class
###########################################################################


#' Generic function for replacement of signatures slot in a class
#' 
#' @description A generic function for replacement of signatures slot in a 
#' S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("signatures<-", function(x, value) standardGeneric("signatures<-"))


#' Replacement of signatures slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the signatures slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the genes   
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("signatures<-", "SplitTypeRdata", function(x, value) {
    x@signatures <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of gsvaResults slot in a class
#' 
#' @description A generic function for replacement of gsvaResults slot in a 
#' S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("gsvaResults<-", function(x, value) 
    standardGeneric("gsvaResults<-"))


#' Replacement of gsvaResults slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the gsvaResults slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{matrix} of the GSVA results for each 
#' signature. The \code{matrix} should have one row per signature. 
#' Default: \code{NULL}.
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("gsvaResults<-", "SplitTypeRdata", function(x, value) {
    x@gsvaResults <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of permutations slot in a class
#' 
#' @description A generic function for replacement of permutations slot in a 
#' S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("permutations<-", function(x, value) 
    standardGeneric("permutations<-"))


#' Replacement of permutations slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the permutations slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the permutations results 
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("permutations<-", "SplitTypeRdata", function(x, value) {
    x@permutations <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of model slot in a class
#' 
#' @description A generic function for replacement of model slot in a 
#' S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("model<-", function(x, value) 
    standardGeneric("model<-"))


#' Replacement of model slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the model slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the mixture models calculated 
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("model<-", "SplitTypeRdata", function(x, value) {
    x@model <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of threshold slot in a class
#' 
#' @description A generic function for replacement of threshold slot in a 
#' S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("threshold<-", function(x, value) 
    standardGeneric("threshold<-"))


#' Replacement of threshold slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the threshold slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the classification thresholds 
#' for each signature. The \code{list} should have one entry per signature. 
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("threshold<-", "SplitTypeRdata", function(x, value) {
    x@threshold <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of standardDeviation slot in a class
#' 
#' @description A generic function for replacement of standardDeviation slot 
#' in a S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("standardDeviation<-", function(x, value) 
    standardGeneric("standardDeviation<-"))


#' Replacement of the standardDeviation slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the standardDeviation slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the sample standard
#' deviations for each signature. The \code{list} should have one entry
#' per signature. Each entry is a named \code{numeric} \code{vector}
#' containing the standard deviation of the GSVA scores obtained for each
#' sample during the permutation step.
#'
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("standardDeviation<-", "SplitTypeRdata", function(x, value) {
    x@standardDeviation <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' Generic function for replacement of the upscaling slot in a class
#' 
#' @description A generic function for replacement of the upscaling slot 
#' in a S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("upscaling<-", function(x, value) 
    standardGeneric("upscaling<-"))


#' Replacement of the upscaling slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the upscaling slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the upscaling data for 
#' each signature. The \code{list} should have one entry per signature.
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("upscaling<-", "SplitTypeRdata", function(x, value) {
    x@upscaling <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})



#' Generic function for replacement of the classification slot in a class
#' 
#' @description A generic function for replacement of the classification slot 
#' in a S4 object.
#' 
#' @param x a S4 object.
#' 
#' @param value the new value to assign or update.
#' 
#' @return the modified S4 object when the new value is valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @keywords internal
setGeneric("classification<-", function(x, value) 
    standardGeneric("classification<-"))


#' Replacement of the classification slot in a \code{SplitTypeRdata} object
#' 
#' @description A function for replacement of the classification slot in a 
#' \code{SplitTypeRdata} class.
#' 
#' @param x a \code{SplitTypeRdata} object.
#' 
#' @param value \code{NULL} or a \code{list} of the classification data for 
#' each signature. The \code{list} should have one entry per signature.
#' 
#' @return the modified \code{SplitTypeRdata} object when the new value is 
#' valid.
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods validObject
#' @keywords internal
setMethod("classification<-", "SplitTypeRdata", function(x, value) {
    x@classification <- value
    
    # Validate and return the modified object
    validObject(x) 
    return(x)
})


#' @title Create a SplitTypeRdata object 
#'
#' @description This function creates a SplitTypeRdata object using the values 
#' present in the parameters.
#' 
#' @param signatures \code{NULL} or a \code{list} of the genes   
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @param gsvaResults \code{NULL} or a \code{matrix} of the GSVA results  
#' for each signature. The \code{matrix} should have one row per signature. 
#' Default: \code{NULL}.
#' 
#' @param permutations \code{NULL} or a \code{list} of the permutations results  
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @param standardDeviation \code{NULL} or a \code{list} of the standard 
#' deviation results  for each signature. The \code{list} should have one 
#' entry per signature. 
#' Default: \code{NULL}.
#' 
#' @param upscaling \code{NULL} or a \code{list} of the upscaling data 
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @param model \code{NULL} or a \code{list} of the mixture models calculated 
#' for each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @param threshold \code{NULL} or a \code{list} of the classification 
#' thresholds for each signature. The \code{list} should have one entry 
#' per signature. 
#' Default: \code{NULL}.
#' 
#' @param classification \code{NULL} or a \code{list} of the classification for 
#' each signature. The \code{list} should have one entry per signature. 
#' Default: \code{NULL}.
#' 
#' @return an object of class \code{SplitTypeRdata} that contains the 
#' signatures and the results of each step of the splitTypeR workflow.
#' 
#'
#' @examples
#' 
#' ## New object of class "SplitTypeRdata" with default parameters
#' newSplitData1 <- SplitTypeRdata()
#' 
#' ## New object of class "SplitTypeRdata" with non-default parameters
#' newSplitData2 <- SplitTypeRdata(signatures=list("Signature1"=c("ABL1", 
#'     "BLM", "BRCA1"), "Signature2"=c("COP1", "RAD50", "FANCD2", "TERF2")), 
#'     gsvaResults=NULL, permutations=NULL,   
#'     standardDeviation=NULL, upscaling=NULL, model=NULL, threshold=NULL,
#'     classification=NULL)
#' 
#' @author Astrid Deschênes
#' @encoding UTF-8
#' @importFrom methods new
#' @export
SplitTypeRdata <- function(signatures=NULL, gsvaResults=NULL, 
    permutations=NULL, standardDeviation=NULL, upscaling=NULL, model=NULL, 
    threshold=NULL, classification=NULL) {
    
    new("SplitTypeRdata", signatures=signatures, gsvaResults=gsvaResults, 
        permutations=permutations, standardDeviation=standardDeviation,
        upscaling=upscaling, model=model, threshold=threshold, 
        classification=classification)
}