# Run from the project root with Rscript R/run_analysis.R.
# For interactive work, source 00_setup.R then selected numbered components.

# Source paths are relative to the working directory shown by getwd().
# Accept either the project folder or its R subfolder without changing it.
runner_code_dir <- if (file.exists("00_setup.R")) {
  "."
} else if (file.exists(file.path("R", "00_setup.R"))) {
  "R"
} else {
  stop("Set the working directory to the project folder or its R subfolder.")
}

source(file.path(runner_code_dir, "00_setup.R"))
source(file.path(runner_code_dir, "01_exact_analysis.R"))
source(file.path(runner_code_dir, "02_ccc_analysis.R"))
source(file.path(runner_code_dir, "03_csmf_analysis.R"))
source(file.path(runner_code_dir, "04_detection_analysis.R"))
source(file.path(runner_code_dir, "05_flexible_analysis.R"))
source(file.path(runner_code_dir, "06_confusion_matrices.R"))
source(file.path(runner_code_dir, "07_cohort_comparisons.R"))
