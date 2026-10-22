### A function to exclude participants that had a percent of trials incompleted 

### 

### Returns a txt file with the count and SN numbers that were excluded to do incomplete data 

incomplete_exclusion <- function(max_trial_n,
                                 percent_complete_trials = 0.75, 
                                 outputFileName = NULL, 
                                 append = TRUE){

    ### Extract sample n before exclusion 
        sample.n.pre <- length(unique(data.raw$sn))   

    ### Estimate the percent of trails 
        df.ie.exclusion <- data.raw %>%
            dplyr::summarise(n_row = dplyr::n(), 
                             percent_complete = n_row/max_trial_n,
                             .by = "sn")

    ### Exclude list
        df.excluded <- dplyr::filter(df.ie.exclusion, percent_complete < percent_complete_trials) 
        excluded.list <- as.character(df.excluded$sn)

    ### Number of participants excluded
        sample.n.post <- length(excluded.list)

    ### Excluded data
        data.raw <- data.raw %>%
            dplyr::filter(!sn %in% excluded.list)

    ### Sample size after exclusion 
        sample.n.afterexclusion <- length(unique(data.raw$sn)) 

    ### min percent of trails
        min_percent_trials <- percent_complete_trials*100

  # Saving the output
    if(!is.null(outputFileName)) {
      sink(outputFileName,
           type = c("output", "message"),
           append = append)
        cat("\n")
        cat("#############################################\n")
        cat("Incomplete Trial Exclusion\n")
        cat("#############################################\n")
        cat("\n")
        cat("Minimum percent of trials needed to be completed:\n")
        cat(paste0("%", min_percent_trials))
        cat("\n")
        cat("\n")
        cat("Sample size before exclusion:\n")
        cat(paste0(sample.n.pre))
        cat("\n")
        cat("\n")
        cat("Sample excluded for too much incomplete data:\n")
        cat(paste0(sample.n.post))
        cat("\n")
        cat("\n")
        cat("Sample size after maniulation check exclusions:\n")
        cat(paste0(sample.n.afterexclusion))
        cat("\n")
        cat("\n")
        cat("#############################################\n")
        cat("End of Incomplete Trial Exclusion\n")
        cat("#############################################\n")

      sink()
    }

    ### Return 
        return(data.raw)

}