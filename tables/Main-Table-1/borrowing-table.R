# Format the simulation table in manuscript order.
write_borrowing_table <- function(weights, stem) {
  if (!"source_weight_definition" %in% names(weights) ||
      any(weights$source_weight_definition[weights$method %in% c("Trans-LASSO", "Trans-lasso")] != "dominant candidate")) {
    stop("Table 1 requires dominant-candidate Trans-lasso weights.")
  }
  sizes <- effective_sample_size(weights)
  rows <- aggregate(share ~ m + n + method + group, sizes, function(x) {
    c(mean = mean(x), mcse = sd(x) / sqrt(length(x)), replications = length(x))
  })
  summary <- cbind(rows[1:4], as.data.frame(rows$share))
  stopifnot(all(summary$replications == 200))

  write.csv(summary, paste0(stem, ".csv"), row.names = FALSE)

  methods <- c("Trans-AW", "Trans-lasso", "RIW-TL")
  groups <- c("compatible", "mildly compatible", "non-compatible")
  lines <- c(
    "\\begin{table}[!htbp]",
    "\\resultstableformat",
    "\\renewcommand{\\tablefont}{\\fontsize{8.5}{9.5}\\selectfont}",
    "\\renewcommand{\\arraystretch}{1.0}",
    "\\setlength{\\tabcolsep}{3pt}",
    "\\tbl{Mean effective source sample sizes for compatible, mildly compatible, and non-compatible sources across methods, numbers of sources \\(m\\), and source sample sizes \\(n_k\\).}{%",
    "\\begin{minipage}{.96\\linewidth}",
    "\\begin{tabular*}{\\linewidth}{@{\\extracolsep{\\fill}}rrlrrr@{}}",
    "\\noalign{\\hrule height .6pt\\vskip 3pt}",
    "$m$ & $n_k$ & Method & Compatible & Mildly compatible & Non-compatible \\\\",
    "\\noalign{\\vskip 3pt\\hrule height .3pt\\vskip 3pt}"
  )
  for (m in c(5, 10, 15, 20)) {
    if (m != 5) lines <- c(lines, "\\noalign{\\vskip 3pt\\hrule height .3pt\\vskip 3pt}")
    for (n in c(100, 300)) {
      if (n != 100) lines <- c(lines, "\\noalign{\\vskip 1.5pt}")
      for (method in methods) {
        values <- vapply(groups, function(group) {
          row <- summary[summary$n == n & summary$m == m &
                         summary$method == method & summary$group == group, ]
          stopifnot(nrow(row) == 1)
          sprintf("%.1f (%.1f)", row$mean, row$mcse)
        }, character(1))
        first <- method == methods[1]
        m_label <- if (first && n == 100) sprintf("\\multirow{6}{*}[-.75pt]{%d}", m) else ""
        n_label <- if (first) sprintf("\\multirow{3}{*}{%d}", n) else ""
        fields <- c(m_label, n_label, if (method == "Trans-lasso") "Trans-lasso" else method, values)
        lines <- c(lines, paste0(paste(fields, collapse = " & "), " \\\\"))
      }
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
  writeLines(lines, paste0(stem, ".tex"))
}
