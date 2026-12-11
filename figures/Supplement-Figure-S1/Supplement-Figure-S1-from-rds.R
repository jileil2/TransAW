# Supplementary Figure S1. Sensitivity to the penalty on the weights of sources at n_k = 100.
source("figures/plot-device.R")
source("figures/Supplement-Figure-S1/plot-sensitivity.R")

saved <- "figures/Supplement-Figure-S1/Supplement-Figure-S1.rds"
if (!file.exists(saved)) stop("The updated sensitivity results are not yet available; see this directory's README.")
records <- readRDS(saved)
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Supplement-Figure-S1")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
plot_sensitivity(records, 100, file.path(folder, "Supplement-Figure-S1.tex"))
