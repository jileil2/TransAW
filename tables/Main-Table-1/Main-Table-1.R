# Table 1. Effective source sample sizes for both source sample sizes.
source("figures/Main-Figure-1/fit-simulation.R")
source("figures/simulation-figures.R")
source("tables/Main-Table-1/borrowing-table.R")

weights <- rbind(simulation_fits(100, "weights"), simulation_fits(300, "weights"))
folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Table-1")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
saveRDS(weights, file.path(folder, "Main-Table-1.rds"))
write_borrowing_table(weights, file.path(folder, "Main-Table-1"))
