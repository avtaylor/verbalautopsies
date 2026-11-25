# Run 00_setup.R first. Results remain in detection_results.
# Inspect $full$causes / $common$causes and $distributions.

detection_results <- lapply(names(cohorts), function(cohort) {
  cause_detection(cohorts[[cohort]], master, maps, cohort)
})
names(detection_results) <- names(cohorts)
