# Recompute dataset-level weights from the saved, verified candidate diagnostics.
source("figures/Main-Figure-1/trans-lasso-weights.R")
saved <- readRDS("data/intermediate/trans-lasso-diagnostics.rds")
rows <- dominant <- list()
kinases <- c("FYN", "YES", "LCK", "P38beta", "P38gamma", "P38delta", "Aurora-A", "AKT1", "MAPKAPK3")
for (i in seq_along(saved)) {
  x <- saved[[i]]
  s <- trans_lasso_source_summary(x$candidate_sets, x$effective_weights, x$source_sizes)
  stopifnot(identical(s$weights, x$weights))
  rows[[i]] <- data.frame(split = i - 1L, source = kinases, weight = s$weights)
  dominant[[i]] <- data.frame(split = i - 1L, fold = 1:2,
    target_only = vapply(s$dominant, `[[`, logical(1), "target_only"),
    sources = vapply(s$dominant, function(a) paste(kinases[a$sources], collapse = ";"), character(1)))
}
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Table-3")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
write.csv(do.call(rbind, rows), file.path(folder, "all-split-source-weights.csv"), row.names = FALSE)
write.csv(do.call(rbind, dominant), file.path(folder, "all-split-dominant-candidates.csv"), row.names = FALSE)
source("tables/Main-Table-3/aggregation-summary.R")
