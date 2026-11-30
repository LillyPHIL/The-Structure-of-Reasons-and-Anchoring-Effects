### Generate Data; 

generate_data_2 <- function(logDir, params){
  
  library(dplyr)
  library(tidyr)
  
  n_agents <- 20
  M        <- 20
  total_args <- n_agents * M
  
  if (total_args %% 2 != 0) stop("total_args must be even to enforce exactly 50/50 pro/contra.")
  target_total_pro <- total_args / 2  # 200
  
  # (optional) reproducibility if you pass params$seed
  #if (!is.null(params$seed)) set.seed(params$seed)
  
  # ---- 1) Build globally balanced argument labels and distribute randomly across agents ----
  arg_pool <- sample(c(rep("pro", target_total_pro),
                       rep("contra", total_args - target_total_pro)))
  
  agents_args <- tibble(
    Agent_ID     = rep(0:(n_agents - 1), each = M),
    Argument_ID  = rep(1:M, times = n_agents),
    arg_type     = arg_pool
  )
  
  # ---- 2) Your same helper to sample P1/P2 with sign constraint on P1+P2 ----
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
  
  # ---- 3) Assign P1/P2 consistent with arg_type ----
  is_pro <- agents_args$arg_type == "pro"
  
  pts_pro    <- sample_points(sum(is_pro),  "pro")
  pts_contra <- sample_points(sum(!is_pro), "contra")
  
  agents_args$P1 <- NA_real_
  agents_args$P2 <- NA_real_
  
  agents_args$P1[is_pro]  <- pts_pro$P1
  agents_args$P2[is_pro]  <- pts_pro$P2
  agents_args$P1[!is_pro] <- pts_contra$P1
  agents_args$P2[!is_pro] <- pts_contra$P2
  
  # ---- 4) Same derived fields as before ----
  agents_args <- agents_args %>%
    mutate(
      Pro_Contra = if_else(P1 + P2 > 0, "pro", "contra"),
      Argument_Type  = 1,
      Argument_Type2 = 1
    )
  
  return(agents_args)
}

