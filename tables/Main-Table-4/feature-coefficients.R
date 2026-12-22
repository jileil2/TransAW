write_feature_table <- function(fit, stem) {
  examples <- read.csv("data/intermediate/fingerprint-examples.csv")
  bits <- examples$bit
  estimates <- fit$coefficients[bits, "trans_aw"]
  labels <- sub(" environment$", " motif", examples$environment_label)
  labels <- gsub("--", "–", labels, fixed = TRUE)
  frequency <- with(examples, sprintf("%d/%d (%.1f%%)", fragment_compounds,
                                      bit_compounds, 100 * environment_coverage))

  result <- data.frame(bit = as.integer(sub("^bit", "", bits)),
                       environment = labels, trans_aw_pp = estimates, frequency = frequency)
  write.csv(result, paste0(stem, ".csv"), row.names = FALSE)

  rows <- sprintf("%d & %s & $%.2f$ & %s \\\\", result$bit,
                  gsub("–", "--", labels, fixed = TRUE), estimates,
                  gsub("%", "\\%", frequency, fixed = TRUE))
  writeLines(c("\\begin{tabular}{llrr}",
               "Fingerprint bit & Molecular environment & $\\widehat{\\beta}$ (pp) & Frequency \\\\",
               rows, "\\end{tabular}"), paste0(stem, ".tex"))
}
