# Figure 2. Molecular fingerprints and kinase inhibition
source("figures/Main-Figure-2/plot-kinases.R")

panel <- read.csv("data/kinase-inhibition.csv", check.names = FALSE)
kinases <- c("P38alpha", "P38beta", "MAPKAPK3", "P38gamma", "P38delta",
             "FYN", "YES", "LCK", "Aurora-A", "AKT1")
fingerprints <- as.matrix(panel[paste0("bit", 0:255)])

# Panel (a) includes the three compounds from Figure 4.
compounds <- c("CHEMBL95502", "CHEMBL275666", "CHEMBL275798",
               "CHEMBL266707", "CHEMBL313417")
shown <- c(1, 5, 15, 19, 21, 28, 36, 40, 51, 61, 64, 76,
           90, 107, 110, 133, 147, 155, 173, 193, 204, 215, 223, 242)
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
coefficients <- data.frame(bit = which(varying) - 1L, estimates, check.names = FALSE)
write.csv(coefficients, file.path(folder, "ols-coefficients.csv"), row.names = FALSE)
draw_kinase_figure(snapshot, coefficients, folder)
