library(ggplot2)

plot_sensitivity <- function(records, size, path) {
  multipliers <- c(0, .0025, .005, .01, .02, .05, .1)
  fits <- records$fits
  target <- records$target
  expected <- expand.grid(n_k = size, m = c(5, 10, 15, 20), rep = 1:200)
  keys <- c("n_k", "m", "rep")
  stopifnot(nrow(fits) == 5600L, nrow(target) == 800L,
    !anyDuplicated(fits[c(keys, "multiplier")]), !anyDuplicated(target[keys]),
    nrow(merge(expected, target, by = keys)) == 800L,
    nrow(merge(merge(expected, data.frame(multiplier = multipliers)), fits,
              by = c(keys, "multiplier"))) == 5600L,
    all(is.finite(fits$error)), all(is.finite(target$error)))
  summarize <- function(x) {
    se <- sd(x$error) / sqrt(nrow(x))
    margin <- qt(.975, nrow(x) - 1) * se
    data.frame(mean = mean(x$error), MCSE = se,
      lower = mean(x$error) - margin, upper = mean(x$error) + margin)
  }
  aw <- do.call(rbind, lapply(split(fits, interaction(fits$m, fits$multiplier)), function(x) {
    cbind(x[1, c("n_k", "m", "multiplier")], summarize(x))
  }))
  reference <- do.call(rbind, lapply(split(target, target$m), function(x) {
    cbind(x[1, c("n_k", "m")], summarize(x))
  }))
  write.csv(aw, sub("[.]tex$", ".csv", path), row.names = FALSE)
  aw$x <- match(aw$multiplier, multipliers)
  aw$m <- factor(aw$m, labels = paste("m =", c(5, 10, 15, 20)))
  reference$m <- factor(reference$m, labels = paste("m =", c(5, 10, 15, 20)))
  plot <- ggplot() +
    geom_rect(data = reference, aes(xmin = .6, xmax = 7.4, ymin = lower, ymax = upper), fill = "grey90") +
    geom_hline(data = reference, aes(yintercept = mean, color = "Target-only lasso"), linewidth = .55) +
    geom_line(data = aw, aes(x, mean, color = "Trans-AW"), linewidth = .6) +
    geom_errorbar(data = aw, aes(x, ymin = lower, ymax = upper), width = .2, color = "magenta") +
    geom_point(data = aw, aes(x, mean, color = "Trans-AW"), size = 1.6) +
    facet_wrap(~ m, ncol = 2) +
    scale_x_continuous(breaks = 1:7, labels = format(multipliers, trim = TRUE, scientific = FALSE),
                       limits = c(.6, 7.4)) +
    scale_color_manual(values = c("Trans-AW" = "magenta", "Target-only lasso" = "black"), name = NULL) +
    labs(x = "Penalty multiplier", y = "Mean squared coefficient error",
         title = paste("Source sample size =", size)) +
    theme_bw(base_size = 10.5) +
    theme(legend.position = "bottom", panel.grid.minor = element_blank(),
          axis.text.x = element_text(size = 8), plot.title = element_text(hjust = .5))
  tikzDevice::tikz(path, standAlone = TRUE, width = 8, height = 5, sanitize = TRUE,
    timestamp = FALSE, packages = c(getOption("tikzLatexPackages"), "\\usepackage{mathpazo}"))
  print(plot)
  dev.off()
  compile_plot(path)
}
