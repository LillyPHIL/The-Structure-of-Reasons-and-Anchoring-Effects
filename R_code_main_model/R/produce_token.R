produce_token <- function(agent, intNR, params) {
  
   
    # valid memory rows
    valid_idx <- which(agent$memory$valid == TRUE)
    
    if (length(valid_idx) == 0) {
      return(NULL)
    }
    
    # normal random token selection
    selected_idx <- sample(valid_idx, 1)
    
    producedToken <- agent$memory[selected_idx]
    
    # coordinates of the selected reason
    selected_features <- agent$features[selected_idx, , drop = FALSE]
    
    # intervention active?
    force_token <-
      !is.null(params[["forced_interval"]]) &&
      !is.null(params[["forced_token_type"]]) &&
      intNR >= params[["forced_interval"]][1] &&
      intNR <= params[["forced_interval"]][2]
    
   
    
    if (force_token) {
      
      reason_sum <- selected_features$P1 + selected_features$P2
      
      current_type <- ifelse(
        reason_sum >= 0,
        "pro",
        "contra"
      )
      
      # flip only if selected reason has the wrong polarity
      if (current_type != params[["forced_token_type"]]) {
        
        flipped_features <- -1 * as.numeric(selected_features[1, c("P1", "P2")])
        
        producedToken$exemplar <- features2exemplar(
          flipped_features,
          agent,
          params
        )
      }
    }
    
    if (is.null(producedToken)) {
      return(NULL)
    }
    
  
  if (params$GMMproduction == TRUE){
  producedPhoneme <- agent$memory$phoneme[agent$memory$word == producedWord & agent$memory$valid == TRUE][1]
#  print( producedPhoneme )

  # if (base::length(producedInitial) == 0) {
  #   write_log(paste("initial for word", producedWord, "unknown to agent", agent$agentID, agent$speaker), params)
  #   producedInitial <- agent$initial$initial %>% base::unique() %>% base::sample(1)
  # }
  nrOfTimesHeard <- agent$memory$nrOfTimesHeard[agent$memory$word == producedWord & agent$memory$valid == TRUE][1]

  basisIdx <- base::which(agent$memory$word == producedWord & agent$memory$valid == TRUE)
  basisTokens <- base::as.matrix(agent$features)[basisIdx, , drop = FALSE]

  if (params[["useSMOTE"]]) {
    nExtraTokens <- params[["minTokens"]] - base::length(basisIdx)
    if (nExtraTokens > 0) {
      extendedIdx <- NULL
      if (params[["fallBackOnPhoneme"]]) {
        extendedIdx <- base::which(agent$memory$phoneme == producedPhoneme & agent$memory$valid == TRUE)
      }
      extraTokens <- smote_resampling(agent$features, extendedIdx, basisIdx, params[["SMOTENN"]], nExtraTokens)
      basisTokens <- base::rbind(basisTokens, extraTokens)
    }
  }
  gaussParams <- estimate_gaussian(basisTokens)

  features <- mvtnorm::rmvnorm(1, gaussParams$mean, gaussParams$cov)
  producedToken <- data.table::data.table(word = producedWord,
                                          phoneme = producedPhoneme,
                                          exemplar = features2exemplar(features, agent, params),
                                          nrOfTimesHeard = nrOfTimesHeard,
                                          producerID = agent$agentID)
  
  }
  return(producedToken)
}
