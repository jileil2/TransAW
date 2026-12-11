# Supplementary Figure S2. Sensitivity to the penalty on the weights of sources at n_k = 300.
source("figures/plot-device.R")
source("figures/Supplement-Figure-S1/plot-sensitivity.R")

saved <- "figures/Supplement-Figure-S2/Supplement-Figure-S2.rds"
if (!file.exists(saved)) stop("The updated sensitivity results are not yet available; see this directory's README.")
records <- readRDS(saved)
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Supplement-Figure-S2")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
plot_sensitivity(records, 300, file.path(folder, "Supplement-Figure-S2.tex"))
