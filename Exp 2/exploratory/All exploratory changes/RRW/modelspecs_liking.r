###############################
#### MODEL SPECIFICATIONS #####
###############################



#in this model: positive coefficients for the "s" parameter indicate a bias toward the boundary of the partner that is more obtainable and negative coefficients indicate a bias toward the boundary of the less valuable partner
grpVars <- c("Set2")

#freeNSD
#Add NSD as a fixed parameter (NSD = 1)
#Here I group by the three variables but add not effects for them.  This will split the data properly
  columnName <- NULL
  df.code <- NULL
  GroupByVariables <- grpVars
  parameter <- "nSD"
  ParameterName <- "nSD"
  parameterBounds <- c(7, 1, 0.25)

  freeNSD  <- rrwCreateParameterEffect(parameter = parameter,
                                       columnName = columnName,
                                       ParameterName = ParameterName,
                                       parameterBounds = parameterBounds,
                                       df.code = df.code,
                                       GroupByVariables = GroupByVariables)

  #freeDB
  #Add DB as a free parameter
  columnName <- NULL
  df.code <- NULL
  GroupByVariables <- NULL
  parameter <- "db"
  ParameterName <- "db"
  parameterBounds <- c(0.5, 0, 0.001)

  freeDB  <- rrwCreateParameterEffect(parameter = parameter,
                                      columnName = columnName,
                                      ParameterName = ParameterName,
                                      parameterBounds = parameterBounds,
                                      df.code = df.code,
                                      GroupByVariables = GroupByVariables)

  #freeB
  #Add B as a free parameter
  columnName <- "boundaryConstant"
  x1 <- "default"
  v1 <- 1
	df.code <- data.frame(logic = c(x1), value = c(v1))
  GroupByVariables <- grpVars
  parameter <- "b"
  ParameterName <- "bConstant"
  parameterBounds <- c(200, 5, 0.01)

  freeB  <- rrwCreateParameterEffect(parameter = parameter,
                                     columnName = columnName,
                                     ParameterName = ParameterName,
                                     parameterBounds = parameterBounds,
                                     df.code = df.code,
                                     GroupByVariables = GroupByVariables)

   columnName <- "boundarySame"
   x1 <- "Set2 == 'same'"
   v1 <- 1 #when the leftItem is LVO then bias towards the upperBound (choose HVO: bias = right Item)
   x2 <- "default"
   v2 <- 0
 	 df.code <- data.frame(logic = c(x1, x2), value = c(v1, v2))
   GroupByVariables <- grpVars
   parameter <- "b"
   ParameterName <- "bSame"
   parameterBounds <- c(100, -100, 0.01)

   sameB  <- rrwCreateParameterEffect(parameter = parameter,
                                      columnName = columnName,
                                      ParameterName = ParameterName,
                                      parameterBounds = parameterBounds,
                                      df.code = df.code,
                                      GroupByVariables = GroupByVariables)



  #likingSE
  #now assess whether there is a bias induced by the left (or right) item with "leftItem" by a shift in the startpoint (s).  Do that by adding a dummy coded dataframe (df.code)
  #Here, we input the conditional statements for coding the dummy or effect variable.  X is the conditional, V is the value.
    x1 <- "Set2 == 'HighInterest_HVO'"
    v1 <- 1
    #when the leftItem is LVO then bias towards the upperBound (choose HVO: bias = right Item)
    x2 <- "Set2 == 'LowInterest_HVO'"
    v2 <- -1
    #when the leftItem is HV0 then bias towards the lowerBound (choose LVO: bias = right Item)
    #when the no bias towards any bound
    x3 <- "default"
    v3 <- 0

    #this is the columnName of the dummy/effect variable
    columnName <- "likingSEColumn"
    #this dataframe contains the coding inforamtion of the dummy/effect variable
    df.code <- data.frame(logic = c(x1,x2,x3), value = c(v1,v2,v3))
    #here we have the grouping variable(s) that will be used by the ddply to create the summary dataset.
    GroupByVariables <- grpVars
    #this is the name given to the parameter that will measure the effect of this dummy/effect variable
    ParameterName <- "s_liking"
    #this is the parameter name for the RRW model. There are specific names: s, b, nSD, db, da, vc.
    parameter <- "s"
    #These are the bounds of the parameter values: c(high, low, interval)
    parameterBounds <- c(0.8, -0.8, 0.001)

    #add them to an existing model: here we add them to the simple model to create the overall Start Effect Model
    likingSE  <- rrwCreateParameterEffect(parameter = parameter,
                                            columnName = columnName,
                                            ParameterName = ParameterName,
                                            parameterBounds = parameterBounds,
                                            df.code = df.code,
                                            GroupByVariables = GroupByVariables)


	  #likingVC
	  #now assess whether there is a bias induced by the left (or right) item with "leftItem" by a shift in the startpoint (s).  Do that by adding a dummy coded dataframe (df.code)
	  #Here, we input the conditional statements for coding the dummy or effect variable.  X is the conditional, V is the value.
	    x1 <- "Set2 == 'HighInterest_HVO'"
	    #when the leftItem is LVO then bias towards the upperBound (choose HVO: bias = right Item)
	    v1 <- 1
	    x2 <- "Set2 == 'LowInterest_HVO'"
	    #when the leftItem is HV0 then bias towards the lowerBound (choose LVO: bias = right Item)
	    v2 <- -1
	    x3 <- "default"
	    v3 <- 0

	    #this is the columnName of the dummy/effect variable
	    columnName <- "likingVCColumn"
	    #this dataframe contains the coding inforamtion of the dummy/effect variable
	    df.code <- data.frame(logic = c(x1,x2,x3), value = c(v1,v2,v3))
	    #here we have the grouping variable(s) that will be used by the ddply to create the summary dataset.
	    GroupByVariables <- grpVars
	    #this is the name given to the parameter that will measure the effect of this dummy/effect variable
	    ParameterName <- "vc_liking"
	    #this is the parameter name for the RRW model. There are specific names: s, b, nSD, db, da, vc.
	    parameter <- "vc"
	    #These are the bounds of the parameter values: c(high, low, interval)
	    parameterBounds <- c(5, -5, 0.01)

	    #add them to an existing model: here we add them to the simple model to create the overall Start Effect Model
	    likingVC  <- rrwCreateParameterEffect(parameter = parameter,
                                              columnName = columnName,
                                              ParameterName = ParameterName,
                                              parameterBounds = parameterBounds,
                                              df.code = df.code,
                                              GroupByVariables = GroupByVariables)


#########################
### build models
#########################


simpleModelList <- NULL
simpleModelList <- rrwAddParameterEffectListToRRWModel(simpleModelList, c(freeNSD, freeDB, freeB))

#liking start bias
likingSEModelList <- rrwAddParameterEffectListToRRWModel(simpleModelList, c(likingSE))

#liking start bias
likingVCModelList <- rrwAddParameterEffectListToRRWModel(simpleModelList, c(likingVC))

#liking start bias
likingVClikingSEModelList <- rrwAddParameterEffectListToRRWModel(likingSEModelList, c(likingVC))

#Simple model sameb
sameBsimpleModelList <- rrwAddParameterEffectListToRRWModel(simpleModelList, c(sameB))

#liking value change sameb
sameBlikingVCModelList <- rrwAddParameterEffectListToRRWModel(likingVCModelList, c(sameB))

#liking start bias sameb
sameBlikingSEModelList <- rrwAddParameterEffectListToRRWModel(likingSEModelList, c(sameB))

#liking start bias and value change sameb
sameBlikingVClikingSEModelList <- rrwAddParameterEffectListToRRWModel(likingVClikingSEModelList, c(sameB))

allModels <- list(simpleModelList= simpleModelList,
    			  likingSEModelList = likingSEModelList,
				  likingVCModelList = likingVCModelList,
				  likingVClikingSEModelList = likingVClikingSEModelList,
				  sameBsimpleModelList = sameBsimpleModelList,
				  sameBlikingVCModelList = sameBlikingVCModelList,
    			  sameBlikingSEModelList = sameBlikingSEModelList,
				  sameBlikingVClikingSEModelList = sameBlikingVClikingSEModelList)

allFixedModels <- NULL
