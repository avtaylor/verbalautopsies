# Run components 01 to 04 first. Change = common minus full.

compare_cohorts <- function(full, common, keys, values) {
  result <- merge(full[c(keys, values)], common[c(keys, values)],
                  by = keys, all = TRUE, suffixes = c("_full", "_common"))

  for (value in values) {
    result[[paste0(value, "_change")]] <-
      result[[paste0(value, "_common")]] - result[[paste0(value, "_full")]]
  }

  result
}

cohort_comparisons <- list(
  exact = compare_cohorts(exact_results$full$summary, exact_results$common$summary,
    c("experiment", "code_type", "level"),
    c("n_compared", "n_exact_agreement", "accuracy", "cohen_kappa", "f1_macro", "f1_weighted", "n_labels")),
  ccc = compare_cohorts(ccc_results$full$summary, ccc_results$common$summary,
    c("panel", "experiment", "level"),
    c("n_eligible_records", "n_admissible_causes", "unweighted_mean_ccc")),
  csmf = compare_cohorts(csmf_results$full$summary, csmf_results$common$summary,
    c("panel", "experiment", "level"),
    c("n_eligible", "experiment_nonblank_records", "experiment_blank_records",
      "csmf_similarity", "csmf_accuracy_chance_corrected")),
  detection = compare_cohorts(detection_results$full$causes, detection_results$common$causes,
    c("panel", "cause_code"), c("physician_cases", "missed_cases", "sensitivity", "specificity")),
  distributions = compare_cohorts(detection_results$full$distributions, detection_results$common$distributions,
    c("panel", "cause_code"), c("n_eligible", "physician_pct", "exp1_pct", "difference_pp"))
)
