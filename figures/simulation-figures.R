effective_sample_size <- function(weights) {
  keys <- intersect(c("n", "setting", "rep", "m", "h", "method"), names(weights))
  id <- do.call(interaction, c(weights[keys], list(drop = TRUE)))
  total <- ave(weights$mass, id, FUN = sum)
  tl <- weights$method %in% c("Trans-LASSO", "Trans-lasso")
  stopifnot(all(is.finite(total)), all(total[!tl] > 0), all(weights$mass >= 0))
  weights$share <- weights$mass
  weights$share[!tl] <- weights$mass[!tl] / total[!tl]
  # Dominant-candidate averages for Trans-lasso may sum to 0, 1/2 or 1.
  stopifnot(all(vapply(total[tl], function(z) min(abs(z - c(0, .5, 1))) < 1e-10, logical(1))))
  sizes <- if ("source_n" %in% names(weights)) weights$source_n else
    if ("n" %in% names(weights)) weights$n else rep(100, nrow(weights))
  weights$source_n <- sizes
  groups <- c(keys, "group")
  rows <- split(weights, do.call(interaction, c(weights[groups], list(drop = TRUE))))
  do.call(rbind, lapply(rows, function(x) {
    group_weight <- sum(x$share)
    value <- if (group_weight == 0) 0 else
      group_weight / sum((x$share / group_weight)^2 / x$source_n)
    cbind(x[1, groups, drop = FALSE], share = value)
  }))
}


# Keep each target-only error paired with the corresponding method error.
simulation_error_summary <- function(errors) {
  means <- do.call(rbind, lapply(split(errors, interaction(errors$n, errors$m, errors$method)), function(x) {
    se <- sd(x$coef_error) / sqrt(nrow(x))
    margin <- qt(.975, nrow(x) - 1) * se
    data.frame(x[1, c("n", "m", "method")], mean = mean(x$coef_error), MCSE = se,
      lower95 = mean(x$coef_error) - margin, upper95 = mean(x$coef_error) + margin)
  }))
  ratios <- do.call(rbind, lapply(split(errors, interaction(errors$n, errors$m)), function(cell) {
    baseline <- subset(cell, method == "Target-lasso")
    do.call(rbind, lapply(unique(cell$method), function(method) {
      pair <- merge(baseline, cell[cell$method == method, ], by = "rep")
      x <- pair$coef_error.x
      y <- pair$coef_error.y
      ratio <- mean(x) / mean(y)
      log_se <- sd(x / mean(x) - y / mean(y)) / sqrt(length(x))
      margin <- qt(.975, length(x) - 1) * log_se
      data.frame(n = cell$n[1], m = cell$m[1], method = method, mean = ratio,
        log_MCSE = log_se, lower95 = exp(log(ratio) - margin), upper95 = exp(log(ratio) + margin))
    }))
  }))
  list(errors = means, efficiency = ratios)
}

plot_source_sample_sizes <- function(errors, path) {
  library(ggplot2)
  library(patchwork)
  summary <- simulation_error_summary(errors)
  write.csv(summary$errors, file.path(dirname(path), "coefficient-error.csv"), row.names = FALSE)
  write.csv(summary$efficiency, file.path(dirname(path), "relative-efficiency.csv"), row.names = FALSE)
  colors <- c("Trans-AW" = "magenta", "Trans-lasso" = "deepskyblue",
              "RIW-TL" = "indianred1", "Target-lasso" = "black")
  labels <- c("Trans-AW", "Trans-lasso", "RIW-TL", "Target-only lasso")
  shapes <- c("Trans-AW" = 16, "Trans-lasso" = 17, "RIW-TL" = 15, "Target-lasso" = 18)
  panel <- function(n, relative = FALSE) {
    rows <- if (relative) summary$efficiency else summary$errors
    d <- rows[rows$n == n, ]
    if (relative) d <- subset(d, method != "Target-lasso")
    d$method <- factor(d$method, levels = names(colors))
    upper <- if (relative) 5 * ceiling(max(rows$upper95) / 5) else 1.3
    breaks <- if (relative) seq(0, upper, 5) else seq(0, 1.25, .25)
    g <- ggplot(d, aes(m, mean, color = method, shape = method, group = method)) +
      geom_line(linewidth = .65) + geom_point(size = 2.1) +
      geom_errorbar(aes(ymin = lower95, ymax = upper95), width = .45, linewidth = .45) +
      scale_color_manual(values = colors, limits = names(colors), labels = labels, drop = FALSE) +
      scale_shape_manual(values = shapes, limits = names(shapes), labels = labels, drop = FALSE) +
      scale_x_continuous(breaks = c(5, 10, 15, 20)) +
      scale_y_continuous(breaks = breaks, limits = c(0, upper), expand = expansion(mult = c(0, .02))) +
      labs(x = if (relative) "Number of sources" else NULL,
        y = if (n == 100) {if (relative) "Relative efficiency" else "Mean squared coefficient error"} else NULL,
        title = if (relative) NULL else paste("Source sample size =", n), color = NULL, shape = NULL) +
      theme_bw(base_size = 10.5) +
      theme(panel.grid.minor = element_blank(), plot.title = element_text(size = 11, hjust = .5),
            legend.position = "bottom", plot.margin = margin(5, 8, 5, 5))
    if (!relative) g <- g + theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())
    if (relative) g <- g + guides(color = "none", shape = "none")
    g
  }
  plot <- ((panel(100) + panel(300)) / (panel(100, TRUE) + panel(300, TRUE))) +
    plot_layout(guides = "collect") & theme(legend.position = "bottom")
  tikzDevice::tikz(path, width = 7, height = 5.4, standAlone = TRUE, sanitize = TRUE,
    timestamp = FALSE, packages = c(getOption("tikzLatexPackages"), "\\usepackage{mathpazo}"))
  print(plot)
  dev.off()
  compile_plot(path)
}
