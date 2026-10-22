# A function to count and exclude participants based on maniulation check criteria

# mani.data  The data frame that contains the manipulation check data (variables must include id and correct)

# Returns a txt file with informaiton about exclusion and the data frame after exclusion

mani.exclusion <- function(mani.data, outputFileName = NULL, append = TRUE){

  # Import maniulation check data
    df.mani.tmp <- read.table(mani.data,
                              header = T,
                              sep = "\t",
                              quote = "\"")

  # Recode id  in data.raw
    data.raw$id <- stringr::str_extract(data.raw$sn,
                                        "(?<=_)[0-9]+(?=_)")

    data.raw$id <- as.integer(data.raw$id)

  # Extract sample n
    sample.n <- length(unique(data.raw$sn))

  # Extract the number of incorrect responses
    incorrect.mani.n <- length(which(df.mani.tmp$correct == "no"))

  # Filter out incorrect responses
    df.mani.tmp.correct <- dplyr::filter(df.mani.tmp, correct == "yes")

  # List of correct id
    id.list.correct <- df.mani.tmp.correct$id

  # Exclude participants with incorrect responses from data.raw
    data.raw <- dplyr::filter(data.raw, id %in% id.list.correct)

  # Sample number after exclusion
    sample.n.after <- length(unique(data.raw$sn))

  # Number of participants excluded for not answering the mani question
    did.not.answer.n <- sample.n - incorrect.mani.n - sample.n.after

  # remove id variable in data.raw
    data.raw <- data.raw[, -which(names(data.raw) == "id")]

  # Saving the output
    if(!is.null(outputFileName)) {
      sink(outputFileName,
           type = c("output", "message"),
           append = append)
        cat("#############################################\n")
        cat("Manipulation Check Exclusion\n")
        cat("#############################################\n")
        cat("\n")
        cat("Sample size before exclusion:\n")
        cat(paste0(sample.n))
        cat("\n")
        cat("\n")
        cat("Sample excluded for incorrectly answering the manipulation check:\n")
        cat(paste0(incorrect.mani.n))
        cat("\n")
        cat("\n")
        cat("Sample excluded for not answering the manipulation check:\n")
        cat(paste0(did.not.answer.n))
        cat("\n")
        cat("\n")
        cat("Sample size after maniulation check exclusions:\n")
        cat(paste0(sample.n.after))
        cat("\n")
        cat("\n")
        cat("#############################################\n")
        cat("End of Manipulation Check Exclusion\n")
        cat("#############################################\n")

      sink()
    }

    return(data.raw)

}
