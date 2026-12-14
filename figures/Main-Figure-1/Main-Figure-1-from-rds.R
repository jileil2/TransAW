# Figure 1. Estimation error and relative efficiency across 24 settings.
source("figures/plot-device.R")
source("figures/simulation-figures.R")

errors <- readRDS("figures/Main-Figure-1/Main-Figure-1.rds")
replications <- table(errors$h, errors$n, errors$m, errors$method)
stopifnot(nrow(errors) == 24000L, all(replications == 200L))
output_dir <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Figure-1")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
plot_simulation_results(errors, file.path(output_dir, "Main-Figure-1.tex"))
