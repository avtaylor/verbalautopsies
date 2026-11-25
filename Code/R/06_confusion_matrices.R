# Run 00_setup.R first. Rows are physician codes, columns experiment codes.
# Retain every observed label, including BLANK; no display grouping is applied.

confusion_results <- lapply(cohorts, function(data) {
  matrices <- list()

  for (panel in c("Overall", unname(VA_LABELS))) {
    for (level in LEVELS) {
      for (experiment in EXPERIMENTS) {
        compared <- comparison(panel_data(data, panel), experiment, level)
        labels <- sort(unique(c(compared$reference, compared$prediction)))
        counts <- table(
          reference = factor(compared$reference, levels = labels),
          prediction = factor(compared$prediction, levels = labels)
        )

        key <- paste(panel, level, experiment, sep = " / ")
        matrices[[key]] <- counts
      }
    }
  }

  matrices
})
