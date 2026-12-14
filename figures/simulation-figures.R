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


# Keep the errors paired by replication when comparing methods.
simulation_error_summary <- function(errors) {
  # Earlier saved runs contain only the h = 6 setting.
  if (!"h" %in% names(errors)) errors$h <- 6
  keys <- c("h", "n", "m", "rep", "method")
  stopifnot(!anyDuplicated(errors[keys]), all(is.finite(errors$coef_error)))

  method_groups <- split(
    errors, interaction(errors$h, errors$n, errors$m, errors$method)
  )
  mean_errors <- lapply(method_groups, function(group) {
    error <- group$coef_error
    mean_error <- mean(error)
    standard_error <- sd(error) / sqrt(length(error))
    margin <- qt(.975, length(error) - 1) * standard_error

    data.frame(
      group[1, c("h", "n", "m", "method")],
      mean = mean_error,
      MCSE = standard_error,
      lower95 = mean_error - margin,
      upper95 = mean_error + margin
    )
  })

  settings <- split(errors, interaction(errors$h, errors$n, errors$m))
  transfer_methods <- c("Trans-AW", "Trans-lasso", "RIW-TL", "Trans-AW (plug-in)")
  relative_efficiency <- list()

  for (setting in settings) {
    target <- subset(setting, method == "Target-lasso")
    for (method in intersect(transfer_methods, setting$method)) {
      method_rows <- setting[setting$method == method, ]
      paired <- merge(target, method_rows, by = "rep")
      stopifnot(nrow(paired) == nrow(target), nrow(paired) == nrow(method_rows))

      target_error <- paired$coef_error.x
      method_error <- paired$coef_error.y
      ratio <- mean(target_error) / mean(method_error)
      # The paired delta method gives uncertainty on the log-ratio scale.
      log_standard_error <- sd(
        target_error / mean(target_error) - method_error / mean(method_error)
      ) / sqrt(length(target_error))
      margin <- qt(.975, length(target_error) - 1) * log_standard_error

      relative_efficiency[[length(relative_efficiency) + 1L]] <- data.frame(
        h = setting$h[1], n = setting$n[1], m = setting$m[1], method = method,
        mean = ratio,
        log_MCSE = log_standard_error,
        lower95 = exp(log(ratio) - margin),
        upper95 = exp(log(ratio) + margin)
      )
    }
  }

  list(
    errors = do.call(rbind, mean_errors),
    efficiency = do.call(rbind, relative_efficiency)
  )
}

plot_simulation_results <- function(errors, path) {
  library(ggplot2)
  library(patchwork)

  summaries <- simulation_error_summary(errors)
  write.csv(summaries$errors, file.path(dirname(path), "coefficient-error.csv"),
            row.names = FALSE)
  write.csv(summaries$efficiency, file.path(dirname(path), "relative-efficiency.csv"),
            row.names = FALSE)

  # Labels and styles share one ordering; saved method names stay unchanged.
  styles <- data.frame(
    method = c("Trans-AW", "Trans-AW (plug-in)", "Trans-lasso", "RIW-TL", "Target-lasso"),
    label = c("Trans-AW", "Trans-AW (no orth.)", "Trans-LASSO", "RIW-TL", "Target-only LASSO"),
    color = c("magenta", "magenta", "deepskyblue", "indianred1", "black"),
    linetype = c("solid", "dashed", "solid", "solid", "dashed"),
    shape = c(16, 1, 17, 15, 18),
    linewidth = c(.85, .6, .6, .6, .6)
  )
  colors <- setNames(styles$color, styles$method)
  labels <- setNames(styles$label, styles$method)
  shapes <- setNames(styles$shape, styles$method)
  linetypes <- setNames(styles$linetype, styles$method)
  line_widths <- setNames(styles$linewidth, styles$method)

  panel <- function(data, heading, relative = FALSE) {
    methods <- intersect(styles$method, data$method)
    if (relative) methods <- setdiff(methods, "Target-lasso")
    data$method <- factor(data$method, levels = styles$method)
    data$source_size <- factor(
      paste0("italic(n)[italic(k)] == ", data$n),
      levels = paste0("italic(n)[italic(k)] == ", c(100, 300))
    )
    data$heterogeneity <- factor(
      paste0("italic(h) == ", data$h),
      levels = paste0("italic(h) == ", c(2, 4, 6))
    )
    y_label <- if (relative) "Relative efficiency" else "Mean squared coefficient error"
    upper_limit <- max(data$upper95) * 1.04

    plot <- ggplot(data, aes(m, mean, color = method, shape = method,
                             linetype = method, group = method))
    if (relative) {
      plot <- plot + geom_hline(
        yintercept = 1, color = "grey65", linetype = "dotted",
        linewidth = .3, show.legend = FALSE
      )
    }

    plot +
      geom_line(aes(linewidth = method)) +
      geom_point(size = 2.1, stroke = .7) +
      geom_errorbar(aes(ymin = lower95, ymax = upper95), width = .35,
                    linewidth = .3, linetype = "solid", show.legend = FALSE) +
      facet_grid(source_size ~ heterogeneity, labeller = label_parsed) +
      scale_color_manual(values = colors, breaks = methods,
                         labels = labels[methods], limits = methods) +
      scale_shape_manual(values = shapes, breaks = methods,
                         labels = labels[methods], limits = methods) +
      scale_linetype_manual(values = linetypes, breaks = methods,
                            labels = labels[methods], limits = methods) +
      scale_linewidth_manual(values = line_widths, guide = "none") +
      scale_x_continuous(breaks = c(5, 10, 15, 20)) +
      scale_y_continuous(limits = c(0, upper_limit),
                         expand = expansion(mult = c(0, .01))) +
      labs(x = "Number of sources", y = y_label, title = heading,
           color = NULL, shape = NULL, linetype = NULL) +
      guides(
        color = guide_legend(nrow = 2, byrow = TRUE,
                             override.aes = list(linewidth = unname(line_widths[methods]))),
        shape = guide_legend(nrow = 2, byrow = TRUE),
        linetype = guide_legend(nrow = 2, byrow = TRUE)
      ) +
      theme_bw(base_size = 12) +
      theme(
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(color = "grey92", linewidth = .25),
        panel.border = element_rect(color = "grey65", linewidth = .3),
        panel.spacing.x = grid::unit(.16, "in"),
        panel.spacing.y = grid::unit(.12, "in"),
        strip.background = element_blank(),
        strip.text = element_text(size = 13),
        axis.text = element_text(size = 12, color = "grey25"),
        axis.title = element_text(size = 12.5),
        axis.ticks = element_line(linewidth = .3),
        legend.position = "bottom",
        legend.key.width = grid::unit(1.1, "cm"),
        legend.key.height = grid::unit(.48, "cm"),
        legend.text = element_text(size = 12),
        legend.margin = margin(1, 0, 0, 0),
        legend.box.spacing = grid::unit(2, "pt"),
        plot.title.position = "plot",
        plot.title = element_text(size = 13, face = "plain", hjust = 0,
                                  margin = margin(b = 5)),
        plot.margin = margin(2, 2, 2, 2)
      )
  }

  error_plot <- panel(summaries$errors, "(a) Estimation error") +
    theme(plot.margin = margin(2, 2, 10, 2))
  efficiency_plot <- panel(summaries$efficiency, "(b) Relative efficiency", relative = TRUE) +
    guides(color = "none", shape = "none", linetype = "none")
  combined <- (error_plot / efficiency_plot) +
    plot_layout(guides = "collect") & theme(legend.position = "bottom")

  tikzDevice::tikz(
    path, width = 9, height = 8, standAlone = TRUE, sanitize = TRUE,
    timestamp = FALSE,
    packages = c(getOption("tikzLatexPackages"), "\\usepackage{newtxtext}",
                 "\\usepackage[subscriptcorrection]{newtxmath}",
                 "\\usepackage[paperwidth=9in,paperheight=8in,margin=0pt]{geometry}",
                 "\\setlength{\\parindent}{0pt}")
  )
  print(combined)
  dev.off()
  compile_plot(path)
}
