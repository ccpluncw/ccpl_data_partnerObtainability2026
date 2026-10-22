### A script to exclude participant whos RT is to fast

### Fast ms is the threshold for what RT is considered to fast
### trial_percent is the threshold for percentage of trails required to be slower than fast_ms

fast_rt_exclusion <- function(fast_ms = 250, 
                              trial_percent = .10, 
                              outputFileName = NULL, 
                              append = TRUE){

    ### Sample n before exclusion 
        sample.n.pre <- length(unique(data.raw$sn))

    ### Data process to create list of excluded participants
        df.tmp <- data.raw %>%
            dplyr::mutate(keybRT_less250 = ifelse(keybRT <= fast_ms, 1, 0)) %>%
            dplyr::summarise(mean_RT = mean(keybRT), 
                             sd_RT = sd(keybRT), 
                             percent_fastRT = sum(keybRT_less250)/dplyr::n(), 
                             .by = "sn")
            
        df.tmp2 <- df.tmp %>%
            dplyr::filter(percent_fastRT >= trial_percent)

        exclusion.list <-  as.character(df.tmp2$sn)
        num.excluded <- length(exclusion.list)

    ### Excluded data 
        data.raw <- data.raw %>%
            dplyr::filter(!sn %in% exclusion.list)

        sample.n.after <- length(unique(data.raw$sn))

   # Saving the output
    if(!is.null(outputFileName)) {
      sink(outputFileName,
           type = c("output", "message"),
           append = append)
        cat("\n")
        cat("#############################################\n")
        cat("Fast RT Exclusion\n")
        cat("#############################################\n")
        cat("\n")
        cat("The threshold for fast RT in ms:\n")
        cat(paste0(fast_ms))
        cat("\n")
        cat("\n")
        cat("The threshold of percent of trials under threshold for fast RT:\n")
        cat(paste0("%", trial_percent*100))
        cat("\n")
        cat("\n")
        cat("Sample size before exclusion:\n")
        cat(paste0(sample.n.pre))
        cat("\n")
        cat("\n")
        cat("Sample excluded for fast RT:\n")
        cat(paste0(num.excluded))
        cat("\n")
        cat("\n")
        cat("Sample size after fast RT exclusions:\n")
        cat(paste0(sample.n.after))
        cat("\n")
        cat("\n")
        print(df.tmp2)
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

