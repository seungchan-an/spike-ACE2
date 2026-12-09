# Render both trajectory analysis panels with base R graphics.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: Rscript scripts/plot-trajectory-analysis.r RESULTS-DIR FIGURE-DIR")
}

scores <- read.csv(file.path(args[1], "coordinate-pca.csv"))
variance <- read.csv(file.path(args[1], "coordinate-pca-variance.csv"))
rmsd <- read.csv(file.path(args[1], "trajectory-rmsd.csv"), check.names = FALSE)
dir.create(args[2], recursive = TRUE, showWarnings = FALSE)

render_traces <- function(data, x, y, x_label, y_label, filename, width, height) {
  groups <- unique(data$trajectory)
  colors <- grDevices::hcl.colors(length(groups), "Dark 3")
  grDevices::pdf(file.path(args[2], filename), width = width, height = height)
  on.exit(grDevices::dev.off())
  plot(data[[x]], data[[y]], type = "n", xlab = x_label, ylab = y_label)
  for (i in seq_along(groups)) {
    rows <- data[data$trajectory == groups[i], ]
    rows <- rows[order(rows$frame), ]
    lines(rows[[x]], rows[[y]], col = colors[i])
    points(rows[[x]][1], rows[[y]][1], pch = 16, cex = 0.65, col = colors[i])
  }
  legend("topright", legend = groups, col = colors, lty = 1, cex = 0.65, bty = "n")
}

axis_labels <- sprintf("%s (%.1f%%)", variance$component, variance$percent)
render_traces(scores, "pc1", "pc2", axis_labels[1], axis_labels[2],
              "figure-3a-coordinate-pca.pdf", 5, 5)
render_traces(rmsd, "time-ps", "rmsd", "Simulation time (ps)", "RMSD (angstrom)",
              "trajectory-rmsd.pdf", 6, 3.5)
