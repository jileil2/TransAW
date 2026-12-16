# Figure S1. Sensitivity to the penalty on the weights of sources.
source("figures/plot-device.R")
source("figures/Supplement-Figure-S1/plot-sensitivity.R")

output_dir <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Supplement-Figure-S1")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

if ("--refit" %in% commandArgs(trailingOnly = TRUE)) {
  source("figures/Supplement-Figure-S1/simulate-sensitivity.R")
  errors <- simulate_sensitivity()
  saveRDS(errors, file.path(output_dir, "Supplement-Figure-S1.rds"))
} else {
  errors <- readRDS("figures/Supplement-Figure-S1/Supplement-Figure-S1.rds")
}

estimates <- summarize_sensitivity(errors)
write.csv(estimates, file.path(output_dir, "coefficient-error.csv"), row.names = FALSE)
plot_sensitivity(estimates, file.path(output_dir, "Supplement-Figure-S1.tex"))
