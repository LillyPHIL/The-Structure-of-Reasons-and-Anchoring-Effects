perform_single_interaction <- function( pop, interactionsLog, intNR, nrSim, groupsInfo, params) {
  


  repeat {
    # Choose interaction partners
    
    communicativeAgents <- which(unlist(lapply(pop, function(agent) agent$canCommunicate)))

    # Exit condition: If fewer than 2 agents can communicate, stop the simulation
    if (length(communicativeAgents) <= 2) {
      print("Not enough communicative agents left. Exiting interaction loop.")
      return()  # Exit function
    }
    if (params$pairwiseInteractions){

    groupsInfo <- groupsInfo[agentID %in% communicativeAgents]
    interactionPartners <- choose_interaction_partners(groupsInfo, params)
    # Retrieve producer and perceiver
    producer <- pop[[interactionPartners[["prodNr"]]]]
    perceiver <- pop[[interactionPartners[["percNr"]]]]
    # Check if both can communicate
    if (producer$canCommunicate == TRUE && perceiver$canCommunicate == TRUE) {
      # Both can communicate, proceed with interaction
      pt <- produce_token(producer, intNR, params)
      pop <-perceive_token( pop, perceiver, pt, interactionsLog,intNR, nrSim, params)
     # break  # Exit the repeat loop
    } else {
      # Retry selecting interaction partners
      print("Retrying selection of interaction partners...")
    }
    
    }
    
    else { 
    producer <- pop[[sample(communicativeAgents, 1L)]]
    pt <- produce_token(producer, intNR, params)
    perc_order <- sample(setdiff(communicativeAgents, producer$agentID), replace = FALSE)
    
      for (perc_idx in perc_order) {
          if (!isTRUE(pop[[perc_idx]]$canCommunicate)) next
          pop <- perceive_token(pop, pop[[perc_idx]], pt, interactionsLog, intNR, nrSim, params)
          }
    
     }
    
   
   
    
  break

  }
  return(pop)  # **Return updated pop**
}
