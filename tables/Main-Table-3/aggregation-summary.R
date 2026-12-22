# Report coefficient aggregation separately from dominant-candidate weights of sources.
source("figures/Main-Figure-1/trans-lasso-weights.R")
diagnostics <- readRDS("data/intermediate/trans-lasso-diagnostics.rds")
full <- diagnostics[[1]]
kinases <- c("FYN", "YES", "LCK", "P38beta", "P38gamma", "P38delta", "Aurora-A", "AKT1", "MAPKAPK3")
rows <- do.call(rbind, lapply(1:2, function(fold) {
  sets <- full$candidate_sets[[fold]]
  category <- vapply(sets, function(a) if (!length(a)) "Target only" else
    if (setequal(a, 4L)) "p38beta only" else if (setequal(a, c(4L, 9L))) "p38beta and MK3" else "Other source subsets", character(1))
  data.frame(fold = fold, candidate = seq_along(sets), category = category,
    sources = vapply(sets, function(a) paste(kinases[a], collapse = ";"), character(1)),
    effective_weight = full$effective_weights[[fold]])
}))
summary <- aggregate(effective_weight ~ category, rows, sum)
summary$effective_weight <- summary$effective_weight / 2
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Table-3")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
write.csv(rows, file.path(folder, "full-sample-candidate-aggregation.csv"), row.names = FALSE)
write.csv(summary, file.path(folder, "full-sample-aggregation-summary.csv"), row.names = FALSE)
