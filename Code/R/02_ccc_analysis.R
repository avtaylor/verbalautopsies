# Run 00_setup.R first. Results remain in ccc_results.
# Inspect $full$summary / $common$summary and $detail.

ccc_results <- lapply(cohorts, function(data) {
  ccc_analysis(data, maps)
})
