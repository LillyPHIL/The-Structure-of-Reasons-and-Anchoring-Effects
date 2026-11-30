estimate_raw_clusters <- function(agent, params) {

  mclust::Mclust(
    data = base::as.matrix(agent$features)[agent$memory$valid, , drop = FALSE],
    modelNames = get_model_names(agent, params),
    #G = 2,  # Specify the number of clusters
    G = 1:2,
    verbose = FALSE
  )
}
