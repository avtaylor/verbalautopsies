# Run 00_setup.R first. Results remain in csmf_results.
# Inspect $full$summary / $common$summary and $detail.

csmf_results <- lapply(cohorts, function(data) {
  csmf_analysis(data)
})
