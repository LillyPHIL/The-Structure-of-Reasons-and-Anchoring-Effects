compute_mahal_distance_to_candidate <- function(agent, features, candidate_features, phoneme, params) {
  # Covariance matrix for the relevant comparison set (valid + same phoneme)
  same_phoneme_idx <- agent$memory$valid == TRUE & agent$memory$phoneme == phoneme
  X <- base::as.matrix(agent$features)[same_phoneme_idx, , drop = FALSE]
  
  # Fallback: if covariance can’t be computed (e.g., too few rows), use global valid set
  if (nrow(X) < 2L) {
    X <- base::as.matrix(agent$features)[agent$memory$valid == TRUE, , drop = FALSE]
  }
  
  S <- stats::cov(X)
  
  # Robust fallback if S is singular or NA
  if (any(!is.finite(S)) || base::tryCatch(isTRUE(det(S) == 0), error = function(e) TRUE)) {
    S <- diag(ncol(X))
  }
  
  # Mahalanobis distance between two points with covariance S
  # Note: stats::mahalanobis allows 'center' to be a vector, which we set to candidate_features
  stats::mahalanobis(x = features, center = candidate_features, cov = S, tol = 1e-100)
}