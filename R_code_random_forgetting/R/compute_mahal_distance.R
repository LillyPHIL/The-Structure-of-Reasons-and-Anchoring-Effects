compute_mahal_distance <- function(agent, features, phoneme, params) {
  
  if (!params[["useFlexiblePhonology"]]) {
    

    X <- base::as.matrix(agent$features)[agent$memory$valid == TRUE &
                                           agent$memory$phoneme == phoneme, , drop = FALSE]
    
    # conditional browser — only if problem likely
    if (nrow(X) <= ncol(X) || any(apply(X, 2, var, na.rm = TRUE) == 0)) {
     # message("⚠️ Possible singular covariance for phoneme: ", phoneme)
    }
    S <- stats::cov(X)
    if (any(apply(X, 2, var, na.rm = TRUE) == 0) || abs(det(S)) < 1e-12) {
     # message("⚠️ Singular covariance; regularizing.")
      S <- S + diag(1e-6, ncol(X))
    }
    mu <- base::apply(X, 2, base::mean)
    stats::mahalanobis(features, mu, S, tol = 1e-100)
    
    
    } else {
    GMM <- get_cache_value(agent, "GMM")

    tryCatch({
      compute_mahal_distances_GMM(GMM$models[[phoneme]], features) %>% base::min()
    }, error = function(c) {
      write_log(base::paste("compute_mahal_distances_GMM", "phoneme", phoneme, conditionMessage(c), 
                            base::paste(conditionCall(c), collapse = " "), sep = "\n"), params)
      dump_obj(GMM, "GMM", params)
      stop(c)
    })
  }
}
