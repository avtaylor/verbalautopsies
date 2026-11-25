# Running the analysis

From the project folder, start with `source("R/00_setup.R")`. From the `R` folder, use `source("00_setup.R")`. Edit the input directory, bootstrap count,
and seed there. Then run any of components 01â€“06 independently, either by sourcing
the file or selecting its expressions in RStudio. Run 01â€“04 before component 07.

| File | Analysis / result object |
| --- | --- |
| 01_exact_analysis.R | Exact agreement, kappa, F1: `exact_results` |
| 02_ccc_analysis.R | Chance-corrected concordance: `ccc_results` |
| 03_csmf_analysis.R | Cause-specific mortality fractions: `csmf_results` |
| 04_detection_analysis.R | Sensitivity, specificity, missed cases: `detection_results` |
| 05_flexible_analysis.R | Set overlap, Jaccard, exact sets, bootstrap CIs: `flexible_results` |
| 06_confusion_matrices.R | Full count matrices: `confusion_results` |
| 07_cohort_comparisons.R | Common minus full cohort: `cohort_comparisons` |

For example, inspect `exact_results$common$summary` or
`detection_results$full$causes`. Function definitions are split into named files
and loaded by `metrics.R`. `common.R` contains input validation and eligibility.

To run all components: `source("R/run_analysis.R")` interactively, or
`Rscript R/run_analysis.R` from the project folder. The previous reporting CLI
options have been removed; settings are in `00_setup.R`.

