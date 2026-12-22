# Run the authors' original code on the prepared kinase data.
source("figures/Main-Figure-1/trans-lasso.R")

fit_author_trans_lasso <- function(dat, seed = 20261118L, return_sources = FALSE) {
  fit <- fit_trans_lasso_reference(dat, seed)
  if (!return_sources) return(fit$beta)
  m <- length(dat$X_sources)
  orientations <- lapply(seq_len(2L), function(j) {
    membership <- t(vapply(fit$candidate_sets[[j]], function(set) {
      seq_len(m) %in% set
    }, logical(m)))
    list(membership = membership, probability = fit$effective_theta[[j]])
  })
  list(beta = fit$beta, orientations = orientations, source_summary = fit$source_summary,
       penalty_constant = fit$penalty_constant, rank = fit$rank)
}

selected_source_weights <- function(fit) {
  stopifnot(!is.null(fit$source_summary))
  selected <- t(fit$source_summary$fold_weights > 0)
  list(selected = selected, inclusion = rowMeans(selected),
       weights = fit$source_summary$weights, diagnostics = fit$source_summary)
}
