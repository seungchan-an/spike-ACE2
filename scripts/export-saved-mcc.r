# Extract plotting inputs from historical RDS tables of saved evaluation metrics.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop("Usage: Rscript scripts/export-saved-mcc.r OUTPUT-DIR PERF.rds [PERF.rds ...]")
}

required <- c("compar", "windows", "iters", "intras", "MCC")
read_performance <- function(path) {
  perf <- readRDS(path)
  if (!is.data.frame(perf) || !all(required %in% names(perf))) {
    stop(path, ": expected a saved evaluation table with ", paste(required, collapse = ", "))
  }
  if (!is.logical(perf$intras) || anyNA(perf$intras) || !is.numeric(perf$MCC)) {
    stop(path, ": expected logical intras and numeric MCC columns.")
  }
  perf[required]
}

files <- normalizePath(args[-1], mustWork = TRUE)
if (anyDuplicated(files)) {
  stop("Pass each RDS file only once.")
}
perf <- do.call(rbind, lapply(files, read_performance))
comparisons <- c(
  "figure-4f" = "S_single-S_multiple",
  "figure-4g" = "S_single-S_multiple-test-Delta",
  "figure-5c" = "S_single-S_multiple-Delta-test-Omicron"
)
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)

for (panel in names(comparisons)) {
  for (interchain in c(FALSE, TRUE)) {
    condition <- if (interchain) "with-interchain" else "interface"
    label <- paste(panel, condition, sep = "-")
    selected <- which(perf$compar == comparisons[[panel]] & perf$intras == interchain)
    if (!length(selected)) {
      stop("No matching saved results for ", label)
    }
    rows <- perf[selected, ]
    write.csv(data.frame(window = rows$windows, augmentation = rows$iters, mcc = rows$MCC),
              file.path(args[1], paste0(label, ".csv")), row.names = FALSE)
  }
}
