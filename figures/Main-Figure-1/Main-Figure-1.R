# Figure 1. Coefficient error with 100 and 300 observations per source.
source("figures/Main-Figure-1/fit-simulation.R")
source("figures/plot-device.R")
source("figures/simulation-figures.R")

errors <- rbind(simulation_fits(100, "errors"), simulation_fits(300, "errors"))
output_dir <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Figure-1")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
saveRDS(errors, file.path(output_dir, "Main-Figure-1.rds"))
plot_simulation_results(errors, file.path(output_dir, "Main-Figure-1.tex"))
