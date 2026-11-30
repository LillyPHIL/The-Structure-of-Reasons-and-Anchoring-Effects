### Generate Data; 

generate_data <- function( logDir, params){
  library(dplyr)
  library(tidyr)
  
  
  n_agents <- 20
  M        <- 20              # arguments per agent
  total_args <- n_agents * M
  target_total_pro <- total_args / 2 
  
  
  
  agents <- tibble(
    Agent_ID = 0:(n_agents - 1),
    Subgroup = rep(c("w1_majority_pro", "w1_majority_contra"), each = n_agents/2)
  )
  
  n_majority <- n_agents / 2
  
  
  # -----------------------
  # 2. Random majority per agent
  #    pro-subgroup: pro > 10 (11..20)
  #    contra-subgroup: pro < 10 (0..9)
  # -----------------------
  n_pro_pro     <- sample((M/2 + 1):M, n_majority, replace = TRUE)   # 11..20
  n_pro_contra  <- sample(0:(M/2 - 1),  n_majority, replace = TRUE)  # 0..9
  
  
  n_majority <- n_agents / 2
  
  
  agents <- agents %>%
    group_by(Subgroup) %>%
    mutate(
      idx = row_number(),
      n_pro = if_else(
        Subgroup == "w1_majority_pro",
        n_pro_pro[idx],
        n_pro_contra[idx]
      )
    ) %>%
    ungroup() %>%
    select(-idx)
  
  
  
  
  current_total_pro <- sum(agents$n_pro)
  delta <- current_total_pro - target_total_pro   # >0: too many pro; <0: too few pro
  
  
  ### Adjust argument share if required: 
  
  while (delta != 0) {
    if (delta > 0) {
      # need to DECREASE total pro by 1
      cand <- which(
        (agents$Subgroup == "w1_majority_pro"    & agents$n_pro > (M/2 + 1)) |  # still >10 after decrement
          (agents$Subgroup == "w1_majority_contra" & agents$n_pro > 0)           # can't go below 0
      )
      if (length(cand) == 0) stop("Cannot decrease pro counts without breaking constraints.")
      idx <- sample(cand, 1)
      agents$n_pro[idx] <- agents$n_pro[idx] - 1
      delta <- delta - 1
    } else {
      # need to INCREASE total pro by 1
      cand <- which(
        (agents$Subgroup == "w1_majority_pro"    & agents$n_pro < M)           # can't exceed 20
        |
          (agents$Subgroup == "w1_majority_contra" & agents$n_pro < (M/2 - 1))   # must stay <10
      )
      if (length(cand) == 0) stop("Cannot increase pro counts without breaking constraints.")
      idx <- sample(cand, 1)
      agents$n_pro[idx] <- agents$n_pro[idx] + 1
      delta <- delta + 1
    }
  }
  
  agents <- agents %>%
    mutate(n_contra = M - n_pro)
  
  
  # 4. Expand to arguments
  agents_args <- agents %>%
    rowwise() %>%
    mutate(
      arg_type = list(c(rep("pro", n_pro),
                        rep("contra", n_contra)))
    ) %>%
    unnest(arg_type) %>%
    group_by(Agent_ID) %>%
    mutate(Argument_ID = row_number()) %>%
    ungroup()
  
  sample_points <- function(n, sign = c("pro", "contra")) {
    sign <- match.arg(sign)
    
    P1 <- runif(n, -1, 1)
    P2 <- runif(n, -1, 1)
    s  <- P1 + P2
    
    if (sign == "pro") {
      while (any(s <= 0)) {
        idx <- which(s <= 0)
        P1[idx] <- runif(length(idx), -1, 1)
        P2[idx] <- runif(length(idx), -1, 1)
        s[idx]  <- P1[idx] + P2[idx]
      }
    } else {
      while (any(s >= 0)) {
        idx <- which(s >= 0)
        P1[idx] <- runif(length(idx), -1, 1)
        P2[idx] <- runif(length(idx), -1, 1)
        s[idx]  <- P1[idx] + P2[idx]
      }
    }
    
    tibble(P1 = P1, P2 = P2)
  }
  
  is_pro <- agents_args$arg_type == "pro"
  
  pts_pro    <- sample_points(sum(is_pro),  "pro")
  pts_contra <- sample_points(sum(!is_pro), "contra")
  
  agents_args$P1[is_pro]   <- pts_pro$P1
  agents_args$P2[is_pro]   <- pts_pro$P2
  agents_args$P1[!is_pro]  <- pts_contra$P1
  agents_args$P2[!is_pro]  <- pts_contra$P2
  
  agents_args <- agents_args %>%
    mutate(
      Pro_Contra = if_else(P1 + P2 > 0, "pro", "contra")
    )
  
  
  
  means_df <- agents_args %>%
    group_by(Agent_ID) %>%
    summarise(
      mean_P1 = mean(P1),
      mean_P2 = mean(P2),
      n_arguments = n(),
      .groups = "drop"
    )
  
  agents_args$Argument_Type = 1
  agents_args$Argument_Type2 = 1
  
  return(agents_args)
  
}

