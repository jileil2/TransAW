# Reduce the compound-level errors before averaging across scaffold splits.
kinase_errors <- function(predictions) {
  labels <- c(target = "Target-only lasso", trans_lasso = "Trans-lasso",
              riw = "RIW-TL", trans_aw = "Trans-AW", equal = "Trans-AW, equal weights for all sources")
  methods <- intersect(names(labels), names(predictions))
  by_split <- lapply(split(predictions, predictions$split), function(p) {
    stopifnot(nrow(p) == 109, !anyDuplicated(p$compound))
    sapply(p[methods], function(y) sqrt(mean((y - p$observed)^2)))
  })
  errors <- as.data.frame(do.call(rbind, by_split))
  colnames(errors) <- unname(labels[methods])
  errors
}
