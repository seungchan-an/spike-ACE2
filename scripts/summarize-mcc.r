# Aggregate existing per-run performance values for one manuscript heatmap.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  stop("Usage: Rscript scripts/summarize-mcc.r PERF-RUNS.csv PANEL.csv")
}

runs <- read.csv(args[1], check.names = FALSE, na.strings = c("", "NA"))
required <- c("window", "augmentation", "mcc")
if (!all(required %in% names(runs)) || !nrow(runs)) {
  stop("Expected at least one row and columns: ", paste(required, collapse = ", "))
}
for (column in required[1:2]) {
  values <- runs[[column]]
  if (!is.numeric(values) || any(!is.finite(values) | values < 1 | values != trunc(values))) {
    stop(column, " must contain positive integers.")
  }
}
if (!is.numeric(runs$mcc) && !all(is.na(runs$mcc))) {
  stop("MCC values must be numeric.")
}
available <- runs[!is.na(runs$mcc), required]
if (any(!is.finite(available$mcc) | abs(available$mcc) > 1)) {
  stop("MCC must fall between -1 and 1.")
}
if (!nrow(available)) {
  stop("No finite MCC values to summarize.")
}

panel <- aggregate(mcc ~ window + augmentation, data = available, FUN = mean)
panel <- panel[order(panel$augmentation, panel$window), required]
dir.create(dirname(args[2]), recursive = TRUE, showWarnings = FALSE)
write.csv(panel, args[2], row.names = FALSE)
