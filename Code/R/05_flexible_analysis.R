# Run 00_setup.R first. Resampling is reproducible when run independently.
# Full uses narrative availability for EXP3 only; common uses the same records
# for all experiments and includes pairwise experiment comparisons.

set.seed(analysis_seed)

flexible_results <- list(
  full = flexible_analysis(cohorts$full, bootstrap_replicates, "full"),
  common = flexible_analysis(
    cohorts$common, bootstrap_replicates, "common", pairwise = TRUE
  )
)
