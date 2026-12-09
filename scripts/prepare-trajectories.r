# Read trajectory coordinates, match C-alpha atoms and align to the first PDB.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: Rscript scripts/prepare-trajectories.r MANIFEST.csv ALIGNED.rds")
}
if (!requireNamespace("bio3d", quietly = TRUE)) {
  stop("Install the R package bio3d before preparing trajectories.")
}

manifest_path <- normalizePath(args[1], mustWork = TRUE)
manifest <- read.csv(
  manifest_path, check.names = FALSE, colClasses = "character"
)
required <- c("trajectory", "pdb", "dcd", "frame-step-ps")
if (!all(required %in% names(manifest)) || !nrow(manifest)) {
  stop("Manifest must have at least one row and columns: ", paste(required, collapse = ", "))
}
if (anyNA(manifest[required]) || any(!nzchar(as.matrix(manifest[required]))) ||
    anyDuplicated(manifest$trajectory)) {
  stop("Supply nonempty values and unique trajectory names.")
}
step <- as.numeric(manifest[["frame-step-ps"]])
if (any(!is.finite(step) | step <= 0)) {
  stop("Every frame-step-ps must be positive and finite.")
}

resolve_path <- function(path) {
  path <- path.expand(path)
  if (!startsWith(path, "/")) {
    path <- file.path(dirname(manifest_path), path)
  }
  normalizePath(path, mustWork = TRUE)
}

select_atoms <- function(pdb) {
  indices <- bio3d::atom.select(pdb, elety = "CA", resno = 40:1100,
                                chain = c("A", "B", "C"), verbose = FALSE)$atom
  atoms <- pdb$atom[indices, ]
  keys <- with(atoms, paste(chain, resno, insert, sep = ":"))
  if (length(keys) < 3L || anyDuplicated(keys)) {
    stop("Expected at least three uniquely identified C-alpha atoms.")
  }
  list(indices = indices, keys = keys)
}

xyz_indices <- function(atoms) {
  as.vector(rbind(3L * atoms - 2L, 3L * atoms - 1L, 3L * atoms))
}

structures <- lapply(manifest$pdb, function(path) {
  bio3d::read.pdb(resolve_path(path), rm.alt = FALSE, rm.insert = FALSE, verbose = FALSE)
})
selections <- lapply(structures, select_atoms)
reference <- selections[[1]]
reference_xyz <- structures[[1]]$xyz[xyz_indices(reference$indices)]

trajectories <- lapply(seq_len(nrow(manifest)), function(i) {
  selected <- selections[[i]]
  order <- match(reference$keys, selected$keys)
  if (anyNA(order) || length(order) != length(selected$keys)) {
    stop(manifest$trajectory[i], ": selected C-alpha atoms differ from the reference.")
  }
  dcd <- bio3d::read.dcd(resolve_path(manifest$dcd[i]), verbose = FALSE)
  if (nrow(dcd) < 1L || ncol(dcd) != 3L * nrow(structures[[i]]$atom)) {
    stop(manifest$trajectory[i], ": PDB and DCD dimensions do not match.")
  }
  xyz <- dcd[, xyz_indices(selected$indices[order]), drop = FALSE]
  if (any(!is.finite(xyz))) {
    stop(manifest$trajectory[i], ": nonfinite coordinates.")
  }
  frames <- seq_len(nrow(xyz))
  indices <- seq_along(reference_xyz)
  aligned <- bio3d::fit.xyz(fixed = reference_xyz, mobile = xyz,
                            fixed.inds = indices, mobile.inds = indices)
  list(
    xyz = matrix(aligned, nrow = nrow(xyz), ncol = ncol(xyz)),
    frame = frames,
    time_ps = (frames - 1L) * step[i]
  )
})
names(trajectories) <- manifest$trajectory
dir.create(dirname(args[2]), recursive = TRUE, showWarnings = FALSE)
saveRDS(trajectories, args[2])
