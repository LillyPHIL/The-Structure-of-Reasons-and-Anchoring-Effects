find_closest_phoneme <- function(agent, phoneme_to_merge) {
  # Find the most frequent remaining phoneme
  phoneme_counts <- table(agent$memory$phoneme[agent$memory$valid == TRUE])
  
  # Remove the phoneme being merged
  phoneme_counts <- phoneme_counts[names(phoneme_counts) != phoneme_to_merge]
  
  # Choose the most common surviving phoneme
  if (length(phoneme_counts) > 0) {
    return(names(which.max(phoneme_counts)))
  } else {
    return(NA)  # If no other phoneme exists, return NA (should not happen in practice)
  }
}