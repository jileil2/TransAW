# Summarize the group-specific effective sample sizes in manuscript order.
summarize_borrowing <- function(group_results) {
  methods <- c("Trans-AW", "Trans-lasso", "RIW-TL")
  groups <- c("compatible", "mildly compatible", "non-compatible")
  keys <- c("h", "n", "m", "rep", "method", "group")
  stopifnot(
    nrow(group_results) == 5400L,
    all(group_results$m == 15), all(group_results$n == 100),
    !anyDuplicated(group_results[keys]),
    all(is.finite(group_results$effective_n)),
    all(group_results$effective_n >= 0)
  )

  summaries <- list()
  for (h in c(2, 4, 6)) {
    for (method in methods) {
      for (group in groups) {
        selected <- group_results$h == h & group_results$method == method &
          group_results$group == group
        replications <- group_results$rep[selected]
        stopifnot(identical(sort(replications), 1:200))
        effective_n <- group_results$effective_n[selected]
        summaries[[length(summaries) + 1L]] <- data.frame(
          h = h, m = 15, n = 100, method = method, group = group,
          mean = mean(effective_n),
          MCSE = sd(effective_n) / sqrt(length(effective_n)),
          replications = length(effective_n)
        )
      }
    }
  }
  do.call(rbind, summaries)
}

write_borrowing_table <- function(group_results, output_path) {
  summary <- summarize_borrowing(group_results)
  write.csv(summary, paste0(output_path, ".csv"), row.names = FALSE)

  methods <- c("Trans-AW", "Trans-lasso", "RIW-TL")
  groups <- c("compatible", "mildly compatible", "non-compatible")
  lines <- c(
    "\\begin{table}[!htbp]",
    "\\resultstableformat",
    "\\renewcommand{\\tablefont}{\\fontsize{9}{11}\\selectfont}",
    "\\renewcommand{\\arraystretch}{1.0}",
    "\\setlength{\\tabcolsep}{3pt}",
    "\\tbl{Mean effective source sample sizes for compatible, mildly compatible, and non-compatible sources across three heterogeneity levels (\\(h=2,4,6\\)), with \\(m=15\\) and \\(n_k=100\\).}{%",
    "\\begin{minipage}{.96\\linewidth}",
    "\\begin{tabular*}{\\linewidth}{@{\\extracolsep{\\fill}}rlrrr@{}}",
    "\\noalign{\\hrule height .6pt\\vskip 3pt}",
    "$h$ & Method & Compatible & Mildly compatible & Non-compatible \\\\",
    "\\noalign{\\vskip 3pt\\hrule height .3pt\\vskip 3pt}"
  )
  for (h in c(2, 4, 6)) {
    if (h != 2) {
      lines <- c(lines, "\\noalign{\\vskip 3pt\\hrule height .3pt\\vskip 3pt}")
    }
    for (method in methods) {
      estimates <- vapply(groups, function(group) {
        row <- summary[summary$h == h & summary$method == method &
                         summary$group == group, ]
        sprintf("%.1f (%.1f)", row$mean, row$MCSE)
      }, character(1))
      h_label <- if (method == methods[1]) sprintf("\\multirow{3}{*}{%d}", h) else ""
      method_label <- if (method == "Trans-lasso") "Trans-LASSO" else method
      cells <- c(h_label, method_label, estimates)
      lines <- c(lines, paste0(paste(cells, collapse = " & "), " \\\\"))
    }
  }
  lines <- c(lines,
    "\\noalign{\\vskip 3pt\\hrule height .6pt}",
    "\\end{tabular*}",
    "\\resultstablenote{Parentheses give Monte Carlo standard errors based on 200 replications.}",
    "\\end{minipage}}",
    "\\label{tab:highdim-category-neff}",
    "\\end{table}"
  )
  writeLines(lines, paste0(output_path, ".tex"))
  invisible(summary)
}
