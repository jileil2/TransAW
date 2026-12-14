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


# Pair methods within the same design setting and Monte Carlo replication.
simulation_error_summary <- function(errors) {
  if (!"h" %in% names(errors)) errors$h <- 6
  keys <- c("h", "n", "m", "rep", "method")
  stopifnot(!anyDuplicated(errors[keys]), all(is.finite(errors$coef_error)))
  cells <- split(errors, interaction(errors$h, errors$n, errors$m, errors$method))
  means <- do.call(rbind, lapply(cells, function(x) {
    se <- sd(x$coef_error) / sqrt(nrow(x))
    margin <- qt(.975, nrow(x) - 1) * se
    data.frame(x[1, c("h", "n", "m", "method")], mean = mean(x$coef_error),
               MCSE = se, lower95 = mean(x$coef_error) - margin,
               upper95 = mean(x$coef_error) + margin)
  }))
  cells <- split(errors, interaction(errors$h, errors$n, errors$m))
  ratios <- do.call(rbind, lapply(cells, function(cell) {
    target <- subset(cell, method == "Target-lasso")
    methods <- intersect(c("Trans-AW", "Trans-lasso", "RIW-TL", "Trans-AW (plug-in)"), cell$method)
    do.call(rbind, lapply(methods, function(method) {
      other <- cell[cell$method == method, ]
      pair <- merge(target, other, by = "rep")
      stopifnot(nrow(pair) == nrow(target), nrow(pair) == nrow(other))
      x <- pair$coef_error.x
      y <- pair$coef_error.y
      ratio <- mean(x) / mean(y)
      log_se <- sd(x / mean(x) - y / mean(y)) / sqrt(length(x))
      margin <- qt(.975, length(x) - 1L) * log_se
      data.frame(h = cell$h[1], n = cell$n[1], m = cell$m[1], method = method,
                 mean = ratio, log_MCSE = log_se,
                 lower95 = exp(log(ratio) - margin), upper95 = exp(log(ratio) + margin))
    }))
  }))
  list(errors = means, efficiency = ratios)
}

plot_source_sample_sizes <- function(errors, path) {
  library(ggplot2)
  library(patchwork)
  summary <- simulation_error_summary(errors)
  means <- summary$errors
  ratios <- summary$efficiency
  write.csv(means, file.path(dirname(path), "coefficient-error.csv"), row.names = FALSE)
  write.csv(ratios, file.path(dirname(path), "relative-efficiency.csv"), row.names = FALSE)
  # Display mappings are separate from the identifiers stored in the results.
  method_order <- c("Trans-AW", "Trans-AW (plug-in)", "Trans-lasso", "RIW-TL", "Target-lasso")
  labels <- c("Trans-AW" = "Trans-AW", "Trans-AW (plug-in)" = "Trans-AW (no orth.)",
              "Trans-lasso" = "Trans-LASSO", "RIW-TL" = "RIW-TL",
              "Target-lasso" = "Target-only LASSO")
  colors <- c("Trans-AW" = "magenta", "Trans-AW (plug-in)" = "magenta",
              "Trans-lasso" = "deepskyblue", "RIW-TL" = "indianred1", "Target-lasso" = "black")
  linetypes <- c("Trans-AW" = "solid", "Trans-AW (plug-in)" = "dashed",
                 "Trans-lasso" = "solid", "RIW-TL" = "solid", "Target-lasso" = "dashed")
  shapes <- c("Trans-AW" = 16, "Trans-AW (plug-in)" = 1, "Trans-lasso" = 17,
              "RIW-TL" = 15, "Target-lasso" = 18)
  line_widths <- c("Trans-AW" = .85, "Trans-AW (plug-in)" = .6, "Trans-lasso" = .6,
                   "RIW-TL" = .6, "Target-lasso" = .6)
  panel <- function(data, relative = FALSE, plugin_only = FALSE, heading = NULL) {
    levels <- if (plugin_only) c("Trans-AW", "Trans-AW (plug-in)") else
      if (relative) intersect(setdiff(method_order, "Target-lasso"), unique(data$method)) else intersect(method_order, unique(data$method))
    if (plugin_only) data <- subset(data, method %in% levels)
    data$method <- factor(data$method, levels = method_order)
    data$source_size <- factor(paste0("italic(n)[italic(k)] == ", data$n),
                              levels = paste0("italic(n)[italic(k)] == ", c(100, 300)))
    data$heterogeneity <- factor(paste0("italic(h) == ", data$h),
                                levels = paste0("italic(h) == ", c(2, 4, 6)))
    upper <- max(data$upper95) * 1.04
    legend_rows <- if (plugin_only) 1L else 2L
    plot <- ggplot(data, aes(m, mean, color = method, shape = method,
                            linetype = method, group = method))
    if (relative) {
      plot <- plot + geom_hline(yintercept = 1, color = "grey65",
                               linetype = "dotted", linewidth = .3, show.legend = FALSE)
    }
    plot +
      geom_line(aes(linewidth = method)) +
      geom_point(size = 2.1, stroke = .7) +
      geom_errorbar(aes(ymin = lower95, ymax = upper95), width = .35,
                    linewidth = .3, linetype = "solid", show.legend = FALSE) +
      facet_grid(source_size ~ heterogeneity, labeller = label_parsed) +
      scale_color_manual(values = colors, breaks = levels, labels = labels[levels], limits = levels) +
      scale_shape_manual(values = shapes, breaks = levels, labels = labels[levels], limits = levels) +
      scale_linetype_manual(values = linetypes, breaks = levels, labels = labels[levels], limits = levels) +
      scale_linewidth_manual(values = line_widths, guide = "none") +
      scale_x_continuous(breaks = c(5, 10, 15, 20)) +
      scale_y_continuous(limits = c(0, upper), expand = expansion(mult = c(0, .01))) +
      labs(x = "Number of sources", y = if (relative) "Relative efficiency" else "Mean squared coefficient error",
           title = heading, color = NULL, shape = NULL, linetype = NULL) +
      guides(color = guide_legend(nrow = legend_rows, byrow = TRUE,
                                  override.aes = list(linewidth = unname(line_widths[levels]))),
             shape = guide_legend(nrow = legend_rows, byrow = TRUE),
             linetype = guide_legend(nrow = legend_rows, byrow = TRUE)) +
      theme_bw(base_size = 12) +
      theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
            panel.grid.major.y = element_line(color = "grey92", linewidth = .25),
            panel.border = element_rect(color = "grey65", linewidth = .3),
            panel.spacing.x = grid::unit(.16, "in"), panel.spacing.y = grid::unit(.12, "in"),
            strip.background = element_blank(), strip.text = element_text(size = 13),
            axis.text = element_text(size = 12, color = "grey25"),
            axis.title = element_text(size = 12.5), axis.ticks = element_line(linewidth = .3),
            legend.position = "bottom", legend.key.width = grid::unit(1.1, "cm"),
            legend.key.height = grid::unit(.48, "cm"), legend.text = element_text(size = 12),
            legend.margin = margin(1, 0, 0, 0), legend.box.spacing = grid::unit(2, "pt"),
            plot.title.position = "plot", plot.title = element_text(size = 13, face = "plain", hjust = 0,
                                                                     margin = margin(b = 5)),
            plot.margin = margin(2, 2, 2, 2))
  }

  error_plot <- panel(means, heading = "(a) Estimation error")
  efficiency_plot <- panel(ratios, relative = TRUE, heading = "(b) Relative efficiency")
  combined <- ((error_plot + theme(plot.margin = margin(2, 2, 10, 2))) /
                 (efficiency_plot + guides(color = "none", shape = "none", linetype = "none"))) +
    plot_layout(guides = "collect") & theme(legend.position = "bottom")
  tikzDevice::tikz(path, width = 9, height = 8, standAlone = TRUE, sanitize = TRUE,
    timestamp = FALSE,
    packages = c(getOption("tikzLatexPackages"), "\\usepackage{newtxtext}",
                 "\\usepackage[subscriptcorrection]{newtxmath}",
                 "\\usepackage[paperwidth=9in,paperheight=8in,margin=0pt]{geometry}",
                 "\\setlength{\\parindent}{0pt}"))
  print(combined)
  dev.off()
  compile_plot(path)
}
