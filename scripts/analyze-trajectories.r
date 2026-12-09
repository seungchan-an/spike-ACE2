# Calculate pooled coordinate PCA and per-trajectory RMSD.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: Rscript scripts/analyze-trajectories.r ALIGNED.rds RESULTS-DIR")
}
if (!requireNamespace("bio3d", quietly = TRUE)) {
  stop("Install the R package bio3d before analyzing trajectories.")
}

trajectories <- readRDS(args[1])
coordinates <- do.call(rbind, lapply(trajectories, function(trace) trace$xyz))
if (nrow(coordinates) < 3L) {
  stop("Pooled PCA requires at least three frames.")
}
pca <- bio3d::pca.xyz(coordinates, use.svd = TRUE)
total_variance <- sum(pca$L)
if (ncol(pca$z) < 2L || !is.finite(total_variance) || total_variance <= 0) {
  stop("PCA requires at least two score columns and positive total variance.")
}

rmsd <- do.call(rbind, lapply(names(trajectories), function(label) {
  trace <- trajectories[[label]]
  data.frame(
    trajectory = label,
    frame = trace$frame,
    `time-ps` = trace$time_ps,
    rmsd = bio3d::rmsd(trace$xyz[1, ], trace$xyz),
    check.names = FALSE
  )
}))
scores <- data.frame(trajectory = rmsd$trajectory, frame = rmsd$frame,
                     pc1 = pca$z[, 1], pc2 = pca$z[, 2])
variance <- data.frame(component = c("PC1", "PC2"),
                       percent = 100 * pca$L[1:2] / total_variance)

dir.create(args[2], recursive = TRUE, showWarnings = FALSE)
write.csv(scores, file.path(args[2], "coordinate-pca.csv"), row.names = FALSE)
write.csv(variance, file.path(args[2], "coordinate-pca-variance.csv"), row.names = FALSE)
write.csv(rmsd, file.path(args[2], "trajectory-rmsd.csv"), row.names = FALSE)
