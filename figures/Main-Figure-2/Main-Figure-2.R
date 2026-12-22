# Figure 2. Molecular fingerprints and kinase inhibition
source("figures/Main-Figure-2/plot-kinases.R")

panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
kinases <- c("P38alpha", "P38beta", "MAPKAPK3", "P38gamma", "P38delta",
             "FYN", "YES", "LCK", "Aurora-A", "AKT1")
fingerprints <- as.matrix(panel[paste0("bit", 1:256)])

# Choose five examples that show variation across the displayed bits.
compounds <- c("CHEMBL220241", "CHEMBL269827", "CHEMBL373751",
               "CHEMBL476351", "CHEMBL505915")
shown <- c(1:12, 245:256)
snapshot <- panel[match(compounds, panel$compound),
                  c("compound", paste0("bit", shown), "P38alpha")]

# Panel (b) uses a separate least squares regression for each kinase.
varying <- apply(fingerprints, 2, sd) > 0
x <- fingerprints[, varying]
slopes <- function(inhibition) coef(lm(inhibition ~ x))[-1]
estimates <- vapply(panel[kinases], slopes, numeric(ncol(x)))
rownames(estimates) <- colnames(x)
stopifnot(all(is.finite(estimates)))

cat(sprintf("%d of %d coefficients are below 2 pp in absolute value.\n",
            sum(abs(estimates) < 2), length(estimates)))

folder <- file.path(Sys.getenv("TRANSAW_WORKDIR", "results"), "Main-Figure-2")
dir.create(folder, recursive = TRUE, showWarnings = FALSE)
write.csv(snapshot, file.path(folder, "snapshot.csv"), row.names = FALSE)
coefficients <- data.frame(bit = which(varying), estimates, check.names = FALSE)
write.csv(coefficients, file.path(folder, "ols-coefficients.csv"), row.names = FALSE)
draw_kinase_figure(snapshot, coefficients, folder)
