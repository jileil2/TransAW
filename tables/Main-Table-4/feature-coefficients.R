write_feature_table <- function(fit, stem) {
  environments <- read.csv("data/intermediate/fingerprint-examples.csv")
  labels <- sprintf("%s (bit %s)", environments$environment_label,
                    sub("bit", "", environments$bit, fixed = TRUE))
  beta <- fit$coefficients[environments$bit, "trans_aw"]
  coverage <- with(environments, sprintf("%d/%d (%.1f%%)", fragment_compounds,
                                         bit_compounds, 100 * environment_coverage))
  result <- data.frame(bit = environments$bit, environment = labels,
                       trans_aw = beta, coverage = coverage)
  write.csv(result, paste0(stem, ".csv"), row.names = FALSE)
  rows <- sprintf("%s & %.2f & %s \\\\", labels, beta,
                  gsub("%", "\\%", coverage, fixed = TRUE))
  writeLines(c("\\begin{tabular}{lrr}",
               "Molecular environment & Trans-AW & Coverage \\\\",
               rows, "\\end{tabular}"), paste0(stem, ".tex"))
}
