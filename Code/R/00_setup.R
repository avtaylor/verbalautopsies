# Run from the project folder or its R subfolder. Edit settings below.
# This file loads functions and prepares data; it does not run the analyses.

Sys.setenv(
  VA_DATA_DIR = "C:/Users/Lenovo/Documents/GitHub/verbalautopsies/Data"
)

data_dir <- Sys.getenv("VA_DATA_DIR")
bootstrap_replicates <- 1000L
analysis_seed <- 20261120L

# Source paths are relative to the working directory shown by getwd().
# Accept either the project folder or its R subfolder without changing it.
analysis_code_dir <- if (file.exists("common.R")) {
  "."
} else if (file.exists(file.path("R", "common.R"))) {
  "R"
} else {
  stop("Set the working directory to the project folder or its R subfolder.")
}

source(file.path(analysis_code_dir, "common.R"))
source(file.path(analysis_code_dir, "metrics.R"))

master <- load_data(data_dir)
maps <- cause_names(data_dir)

# Full includes all records. Common includes original narratives only.
cohorts <- list(
  full = master,
  common = master[master$has_original_narrative, , drop = FALSE]
)
