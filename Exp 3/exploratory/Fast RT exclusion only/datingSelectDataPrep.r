library(chMorals)
library(chutils)
library(stringr)
library(dplyr)

cleanOverlapFile <- FALSE

#set up the new RT variables
fitCol <- "fit.RT"
resCol <- "res.RT"
useTwoParameterModel <- TRUE
overlapDataIsComplete <- TRUE
respChoiceVal <- c("Right", "Left")
item1cols <- c("rightItem.org")
item2cols <- c("leftItem.org")
overlapItem1cols <- c("IA1")
overlapItem2cols <- c("IB1")

# read in parameters
params<-ch.readMoralsDBfile("datingSelectDBfile.txt")

#set up the group and item directories
mainDir <- getwd()
ch.newDir (mainDir, params$gpSubDir)
gpDir <- getwd()
setwd(mainDir)

ch.newDir (mainDir, params$itemSubDir)
itemDir <- getwd()
setwd(mainDir)


statsOutputFile <- file.path(mainDir,paste(params$dt.set, params$statsOutputFilePrefix))
sink(statsOutputFile, append = F)
  cat("\n***** New Run ****\n\n")
sink(NULL)


### read in data
data.raw <-read.table(params$moralsTaskDataFile, header=T, sep="\t", quote="\"")
data.ovrlp <-read.table(params$valueOverlapDataFile, header=T, sep="\t", quote="\"")

######_____REMOVE PRACTICE TRIALS _____######
data.raw <- data.raw[data.raw$trial_type >=1, ]

### maniulation check exclusion
source("maniexclusion.r")
data.raw <- mani.exclusion(mani.data = "select_correct.txt", outputFileName = statsOutputFile, append = TRUE)

### incomplete trial exclusion 
source("incomplete_exclusion.r")
data.raw <- incomplete_exclusion(max_trial_n = 240, percent_complete_trials = 0.75, outputFileName = statsOutputFile, append = TRUE)

### fast RT exclusion 
source("fast_rt_exclusion.r")
data.raw <- fast_rt_exclusion(fast_ms = 250, trial_percent = .10, outputFileName = statsOutputFile, append = TRUE)

### do Prep analysis
processedData <- ch.moralsDataPrep(data.raw, data.ovrlp, "sn", "keybRT", "overlap", "direction", "trial", "keyDef", respChoiceVal = respChoiceVal, item1cols = item1cols, item2cols = item2cols, overlapItem1cols = overlapItem1cols, overlapItem2cols = overlapItem2cols, statsOutputFile = statsOutputFile, params = params, overlapDataIsComplete = overlapDataIsComplete)

### Filter data
analysisReadyData <- ch.moralsFilterDataQ(processedData, "sn", "keybRT", "overlapRound", "correct",c(1,0), statsOutputFile = statsOutputFile, params = params)

#-1 == leftHVO; 1 == rightHVO
analysisReadyData$Set2 <- ifelse((analysisReadyData$dateProbRight == "NotSelective" & analysisReadyData$dateProbLeft == "VerySelective" & analysisReadyData$direct.xVy > 0) | (analysisReadyData$dateProbRight == "VerySelective" & analysisReadyData$dateProbLeft == "NotSelective" & analysisReadyData$direct.xVy < 0), "NotSelective_HVO", ifelse((analysisReadyData$dateProbRight == "VerySelective" & analysisReadyData$dateProbLeft == "NotSelective" & analysisReadyData$direct.xVy > 0) | (analysisReadyData$dateProbRight == "NotSelective" & analysisReadyData$dateProbLeft == "VerySelective" & analysisReadyData$direct.xVy < 0), "VerySelective_HVO", "same" ) )

### Do RT and p(Hit Analysis on Group Data - remove learning effects for the group)
analysisReadyData.gp <- ch.moralsGrpRTpHit(analysisReadyData, "trial", "keybRT", fitCol, resCol, "overlapRound", "keyDef",respChoiceVal, "correct",c(1,0), useTwoParameterModel = useTwoParameterModel, params = params)
write.table(analysisReadyData.gp, file="analysisReadyData.gp.txt", append=FALSE, quote=FALSE, sep="\t", row.names=FALSE, col.names=TRUE)

### Do RT and p(Hit Analysis on individual subject Data - remove learning effects for each subject)
analysisReadyData.sn <- ch.moralsSnRTpHit(analysisReadyData, "sn", "trial", "keybRT", fitCol, resCol, "overlap", "correct", c(1,0),  useTwoParameterModel = useTwoParameterModel, params = params, minUniqueOverlaps = 2)
#analysisReadyData.sn <- ch.rmLearningBySN(analysisReadyData, "sn", "trial", "keybRT", fitCol, resCol, outputFile = NULL)
write.table(analysisReadyData.sn, file="analysisReadyData.sn.txt", append=FALSE, quote=FALSE, sep="\t", row.names=FALSE, col.names=TRUE)

#Do d'analysis as a group, but use the data whereby the learning effects were removed by subject
df.dPrime <- ch.moralsDprimeAnalysis(analysisReadyData.sn, "overlapRound", "correct", c(1,0), "targetPresent", c(TRUE,FALSE), resCol, params = params, filenameID = "gp")
write.table(df.dPrime, file="df.dPrime.txt", append=FALSE, quote=FALSE, sep="\t", row.names=FALSE, col.names=TRUE)


#### For experiments with catagory variable manipulations (e.g., different groups), do an analysis
#### by group
#### this one is by side
    grpFitModels <- ch.moralsPlotsByGrpsAndGetModels(analysisReadyData.gp, c("Set2"), resCol, "overlapRound", "keyDef", yesNoVal = respChoiceVal, "correct", c(1,0), "targetPresent", c(TRUE,FALSE), useTwoParameterModel = useTwoParameterModel, params = params, minNperOverlap = 0)
    ### and plot the data
    setwd(gpDir)
    ch.moralsPlotFitsByGrps(grpFitModels, c("Set2"), "overlapRound", analysisReadyData.gp, filenameID = params$dt.set)
    setwd(mainDir)

    grpFitModels <- ch.moralsPlotsByGrpsAndGetModels(analysisReadyData.sn, c("Set"), resCol, "overlapRound", "keyDef", yesNoVal = respChoiceVal, "correct", c(1,0), "targetPresent", c(TRUE,FALSE), useTwoParameterModel = useTwoParameterModel, params = params, minNperOverlap = 0)
    ### and plot the data
    setwd(gpDir)
    ch.moralsPlotFitsByGrps(grpFitModels, c("Set"), "overlapRound", analysisReadyData.sn, filenameID = params$dt.set)
    setwd(mainDir)
