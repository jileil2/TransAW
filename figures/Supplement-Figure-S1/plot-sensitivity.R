library(ggplot2)
library(tikzDevice)

# Each point and confidence interval uses the same 200 Monte Carlo replications.
summarize_errors <- function(records, by) {
  groups <- split(records, interaction(records[by], drop = TRUE))
  estimates <- lapply(groups, function(group) {
    error <- group$error
    stopifnot(identical(sort(group$rep), 1:200), all(is.finite(error)))
    average <- mean(error)
    mcse <- sd(error) / sqrt(length(error))
    margin <- qt(.975, df = length(error) - 1) * mcse
    data.frame(group[1, by, drop = FALSE], mean_error = average, MCSE = mcse,
               lower = average - margin, upper = average + margin)
  })
  do.call(rbind, estimates)
}

summarize_sensitivity <- function(errors) {
  trans_aw <- summarize_errors(errors$trans_aw, c("n", "m", "h", "multiplier"))
  target <- summarize_errors(errors$target_lasso, c("n", "m"))
  stopifnot(nrow(trans_aw) == 168L, nrow(target) == 8L)

  # The target sample is the same at every heterogeneity level.
  benchmark <- merge(target, data.frame(h = c(2, 4, 6)))
  benchmark$multiplier <- NA_real_
  benchmark$method <- "Target-only LASSO"
  trans_aw$method <- "Trans-AW"

  # Compare each mean squared error with the default penalty in the same setting.
  reference <- subset(trans_aw, multiplier == .01, select = c(n, m, h, mean_error))
  names(reference)[4] <- "default_error"
  trans_aw <- merge(trans_aw, reference, by = c("n", "m", "h"))
  trans_aw$percent_change <- 100 * (trans_aw$mean_error / trans_aw$default_error - 1)
  trans_aw$default_error <- NULL
  benchmark$percent_change <- NA_real_

  estimates <- rbind(trans_aw, benchmark)
  estimates[with(estimates, order(n, m, h, method, multiplier)), ]
}

plot_sensitivity <- function(estimates, path) {
  trans_aw <- subset(estimates, method == "Trans-AW")
  multipliers <- sort(unique(trans_aw$multiplier))
  stopifnot(identical(multipliers, c(0, .0025, .005, .01, .02, .05, .1)),
            all(table(trans_aw$n, trans_aw$m, trans_aw$h, trans_aw$multiplier) == 1))
  trans_aw$x <- match(trans_aw$multiplier, multipliers)
  trans_aw$series <- sprintf("Trans-AW ($n_k=%d$)", trans_aw$n)

  # Both sample sizes share a single target-only LASSO line in each panel.
  target <- subset(estimates, method == "Target-only LASSO")
  benchmark <- unique(target[c("m", "h", "mean_error", "lower", "upper")])
  stopifnot(nrow(benchmark) == 12L)
  benchmark$series <- "Target-only LASSO"
  series <- c("Trans-AW ($n_k=100$)", "Trans-AW ($n_k=300$)", "Target-only LASSO")
  labels <- labeller(m = function(x) paste0("$m=", x, "$"),
                     h = function(x) paste0("$h=", x, "$"))

  plot <- ggplot() +
    geom_rect(data = benchmark, aes(xmin = .6, xmax = 7.4, ymin = lower, ymax = upper),
              fill = "grey83") +
    geom_hline(data = benchmark, aes(yintercept = mean_error, colour = series, linetype = series),
               linewidth = .55) +
    geom_line(data = trans_aw, aes(x, mean_error, colour = series, linetype = series), linewidth = .62) +
    geom_errorbar(data = trans_aw, aes(x, ymin = lower, ymax = upper, colour = series),
                  width = .20, linewidth = .42, show.legend = FALSE) +
    geom_point(data = trans_aw, aes(x, mean_error, colour = series, shape = series), size = 1.14) +
    facet_grid(m ~ h, labeller = labels) +
    scale_x_continuous(breaks = seq_along(multipliers), labels = as.character(multipliers),
                       limits = c(.6, 7.4), expand = c(0, 0)) +
    scale_y_continuous(breaks = seq(0, 1.25, .25), limits = c(0, 1.27),
                       expand = c(0, 0)) +
    scale_colour_manual(NULL, limits = series, values = c("magenta", "deepskyblue3", "grey20")) +
    scale_shape_manual(NULL, limits = series, values = c(16, 17, NA)) +
    scale_linetype_manual(NULL, limits = series, values = c("solid", "solid", "dashed")) +
    labs(x = "$c_\\gamma$", y = "Mean squared coefficient error") +
    theme_bw(base_size = 11.5) +
    theme(legend.position = "bottom", panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(), panel.grid.major.y = element_line(linewidth = .22, colour = "grey92"),
          axis.text.x = element_text(size = 9), strip.background = element_rect(fill = "grey96"),
          panel.spacing = grid::unit(.65, "lines"), legend.key.width = grid::unit(1.8, "lines"))

  packages <- c(getOption("tikzLatexPackages"), "\\usepackage{amsmath,mathpazo}")
  tikzDevice::tikz(path, width = 9, height = 9.35, pointsize = 11, standAlone = TRUE,
                   timestamp = FALSE, sanitize = FALSE, packages = packages)
  print(plot)
  dev.off()
  compile_plot(path)
}
