perceive_token <- function(pop, agent, producedToken, interactionsLog, nrSim, intNR, params) {
  
  if (base::is.null(producedToken)) {
    return(pop)  # Return pop unchanged if no token is produced
  }

  perceiverPhoneme <- base::unique(agent$memory$phoneme[agent$memory$word == producedToken$word& agent$memory$valid == TRUE])
  features <- exemplar2features(producedToken$exemplar, agent, params)
  
  
  memorise <- TRUE
  
  for (strategy in params[["memoryIntakeStrategy"]]) {
    memorise <- memory_intake_strategy(strategy, producedToken$exemplar, features, perceiverPhoneme, agent, params)
    if (!memorise) break
  }
  candidateWord <- NA
  
  if (memorise) {
    if (stats::runif(1) < params[["forgettingRate"]]) {
    # candidateRows <- base::which(agent$memory$valid == TRUE & agent$memory$phoneme == producedToken$phoneme)
      candidateRows <- base::which(agent$memory$valid == TRUE) #& agent$memory$word == producedToken$word
      max_age <- max(agent$memory$age[candidateRows])
      candidateRows <- candidateRows[agent$memory$age[candidateRows] == max_age]
      

    
     if (base::length(candidateRows) > 0) {
       
       # Compute per-candidate Mahalanobis distances
       dists <- base::sapply(candidateRows, function(r) {
         candFeatures <- exemplar2features(agent$memory$exemplar[r], agent, params)
         compute_mahal_distance_to_candidate(
           agent = agent,
           features = features,
           candidate_features = candFeatures,
           phoneme = producedToken$phoneme,
           params = params
         )
       })
       
      # candidateRow <- candidateRows[base::which.min(dists)]
       candidateRow <- sample(candidateRows, 1)
       candidateWord <- agent$memory$word[candidateRow]
       candidateFeatures <-  exemplar2features(agent$memory$exemplar[candidateRow], agent, params)
       
       data.table::set(agent$memory, candidateRow, "valid", FALSE)
       set_cache_value(agent, "nForgotten", get_cache_value(agent, "nForgotten") + 1)
       
       
       
     } else{}}
    


   # New_features = ( 0.5 * candidateFeatures + 0.5 * features) 
    New_features = features 
   # New_features =  New_features / sqrt(sum( New_features^2))
    New_features = features2exemplar( New_features, agent, params)
    producedToken$exemplar =  New_features 
    producedToken$age = 0
    rowToWrite <- row_to_write(agent, producedToken, params)
    write_memory(agent, params, producedToken, rowToWrite, perceiverPhoneme)
    set_cache_value(agent, "nAccepted", get_cache_value(agent, "nAccepted") + 1)
    

    
    if (base::any(params[["memoryIntakeStrategy"]] %in% c("maxPosteriorProb", "posteriorProbThr"))) {
      invalidate_cache(agent, "qda")
    }

    }
    
  # **Update canCommunicate if agent runs out of valid words**
 # if (base::sum(agent$memory$word != producedToken$word & agent$memory$valid, na.rm = TRUE) <= params[["minTokens"]]) {
 # print(candidateWord)
 if (!is.na(candidateWord)) {
 # if  (memorise == TRUE){
  #  print(candidateWord)
  if (base::sum(agent$memory$word  ==  candidateWord & agent$memory$valid, na.rm = TRUE) < params[["minTokens"]]) {
    print("word")
    print(candidateWord)
    pop[[agent$agentID]]$canCommunicate <- FALSE  # **Modify pop directly**
    print(agent$agentID)
    print("eliminated")
  } 
 }
  
  write_interactions_log(interactionsLog, producedToken, agent, perceiverPhoneme, memorise, strategy, features, nrSim, intNR)
  
  if (get_cache_value(agent, "nAccepted") %% params[["computeGMMsInterval"]] == 0) {
    update_features(agent, compute_features(agent, params))
    if (base::any(params[["memoryIntakeStrategy"]] %in% c("maxPosteriorProb", "posteriorProbThr"))) {
      invalidate_cache(agent, "qda")
    }
  }
  if (params[["useFlexiblePhonology"]] && get_cache_value(agent, "nAccepted") %% params[["computeGMMsInterval"]] == 0) {
    estimate_GMM(agent, params)
  }
  
  return(pop)  # **Return updated pop**
}