# Run 00_setup.R first. Results remain in exact_results.
# Inspect $full$summary / $common$summary and $detail.

exact_results <- lapply(cohorts, function(data) {
  exact_analysis(data)
})
