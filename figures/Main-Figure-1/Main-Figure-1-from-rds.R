# Figure 1. Estimation error and relative efficiency across 24 settings.
source("figures/plot-device.R")
source("figures/simulation-figures.R")

errors <- readRDS("figures/Main-Figure-1/Main-Figure-1.rds")
stopifnot(nrow(errors) == 24000L, all(table(errors$h, errors$n, errors$m, errors$method) == 200L))
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Figure-1")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
plot_source_sample_sizes(errors, file.path(folder, "Main-Figure-1.tex"))
