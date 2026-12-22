write_snapshot <- function(snapshot) {
  bits <- grep("^bit", names(snapshot), value = TRUE)
  bit_numbers <- as.integer(sub("^bit", "", bits))
  headings <- sprintf("\\makebox[%dpt]{%d}", ifelse(bit_numbers < 100, 12, 15), bit_numbers)

  table_row <- function(compound, values, inhibition, gap = "$\\cdots$") {
    cells <- append(values, gap, after = length(bits) %/% 2)
    paste0(paste(c(compound, cells, inhibition), collapse = " & "), " \\\\")
  }

  rows <- vapply(seq_len(nrow(snapshot)), function(i) {
    id <- sub("^CHEMBL", "", snapshot$compound[i])
    table_row(id, unlist(snapshot[i, bits]), sprintf("%.2f", snapshot$P38alpha[i]))
  }, character(1))

  columns <- length(bits) + 1L
  table <- c(
    "\\begingroup", "\\setlength{\\tabcolsep}{1.7pt}", "\\renewcommand{\\arraystretch}{1.02}",
    sprintf("\\begin{tabular}{@{}l@{\\hspace{8pt}}*{%d}{c}@{\\hspace{8pt}}c@{}}", columns),
    "\\toprule",
    sprintf(" & \\multicolumn{%d}{c}{Morgan fingerprint bits} & p38$\\alpha$ \\\\", columns),
    sprintf("\\cmidrule(lr){2-%d}", columns + 1),
    table_row("Compound", headings, "inhibition (\\%)"),
    "\\midrule", rows[1:3], "\\addlinespace[3pt]", rows[4:5],
    table_row("\\multicolumn{1}{@{}c@{\\hspace{8pt}}}{$\\vdots$}",
              rep("$\\vdots$", length(bits)), "$\\vdots$", gap = "$\\ddots$"),
    "\\bottomrule", "\\end{tabular}", "\\endgroup"
  )
  writeLines(table, "snapshot-table.tex")
}

# Use the same scale for the cells and the legend, with more contrast near zero.
color_position <- function(beta) asinh(abs(beta) / 5) / asinh(60 / 5)

draw_heatmap <- function(coefficients) {
  slopes <- as.matrix(coefficients[-1])
  reds <- colorRampPalette(c("#FFFFFF", "#FFEFED", "#FDCAC4", "#FF8E82",
                             "#F94B42", "#D7151B", "#92000C"), space = "Lab")(241)
  colors <- reds[1 + round(240 * pmin(color_position(t(slopes)), 1))]
  left <- 71
  width <- 384
  step <- width / nrow(slopes)
  columns <- left + (seq_len(nrow(slopes)) - 1) * step
  rows <- 490 - (seq_len(ncol(slopes)) - 1) * 10

  pdf("heatmap-cells.pdf", width = 459 / 72, height = 152 / 72, useDingbats = FALSE)
  par(mar = rep(0, 4), xaxs = "i", yaxs = "i")
  plot.new()
  plot.window(xlim = c(0, 459), ylim = c(365, 517))
  x <- rep(columns, each = ncol(slopes))
  y <- rep(rows, times = nrow(slopes))
  rect(x, y - 10, x + step + .02, y, col = colors, border = NA)
  segments(left, 480, left + width, 480, lwd = .7, col = "#4B3030")
  dev.off()

  labels <- c("p38$\\alpha$ (target)", "p38$\\beta$", "MK3", "p38$\\gamma$", "p38$\\delta$",
              "FYN", "YES", "LCK", "Aurora A", "AKT1")
  ticks <- c(seq(0, 240, 16), 255)
  tick_x <- columns[match(ticks, coefficients$bit)] + step / 2
  values <- c(0, 2, 5, 10, 20, 40, 60)
  legend_x <- 274 + 132 * color_position(values)
  strip_width <- 132 / length(reds)
  strip_x <- 274 + (seq_along(reds) - 1) * strip_width
  tex <- c(
    "\\documentclass[border=2pt]{standalone}",
    "\\usepackage{mathpazo,tikz}",
    "\\definecolor{ink}{HTML}{263542}",
    sprintf("\\definecolor{red%d}{HTML}{%s}", seq_along(reds), substring(reds, 2)),
    "\\begin{document}\\begin{tikzpicture}[x=1pt,y=1pt,text=ink,font=\\fontsize{9}{10}\\selectfont]",
    "\\node[anchor=south west,inner sep=0pt] at (0,365) {\\includegraphics[width=459pt,height=152pt]{heatmap-cells.pdf}};",
    "\\node at (263,511) {Morgan fingerprint bit};",
    sprintf("\\draw[ink,line width=.3pt] (%.2f,490) -- ++(0,2);", tick_x),
    sprintf("\\node at (%.2f,498) {%d};", tick_x, ticks),
    sprintf("\\node[anchor=east,inner sep=0pt] at (67,%d) {%s};", rows - 5, labels),
    "\\node[anchor=east,inner sep=0pt,font=\\fontsize{8}{9}\\selectfont] at (263,377) {Absolute coefficient (percentage points)};",
    sprintf("\\fill[red%d] (%.3f,376) rectangle ++(%.3f,6);", seq_along(reds), strip_x, strip_width + .035),
    "\\draw[black!35,line width=.22pt] (274,376) rectangle ++(132,6);",
    sprintf("\\node[font=\\fontsize{8}{9}\\selectfont] at (%.2f,369) {%d};", legend_x, values),
    "\\end{tikzpicture}\\end{document}"
  )
  writeLines(tex, "coefficient-heatmap.tex")
}

draw_kinase_figure <- function(snapshot, coefficients, folder) {
  file.copy("figures/Main-Figure-2/Main-Figure-2.tex", folder, overwrite = TRUE)
  previous <- setwd(folder)
  on.exit(setwd(previous))
  write_snapshot(snapshot)
  draw_heatmap(coefficients)
  for (file in c("coefficient-heatmap.tex", "Main-Figure-2.tex")) {
    status <- system2("pdflatex", c("-interaction=batchmode", "-halt-on-error", file))
    if (status != 0) stop("Could not compile ", file)
  }
}
