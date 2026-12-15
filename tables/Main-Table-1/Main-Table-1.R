# Table 1. Borrowing across three heterogeneity levels, with m = 15 and n_k = 100.
source("tables/Main-Table-1/borrowing-table.R")

group_results <- readRDS("tables/Main-Table-1/Main-Table-1.rds")
output_dir <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Table-1")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
write_borrowing_table(group_results, file.path(output_dir, "Main-Table-1"))
