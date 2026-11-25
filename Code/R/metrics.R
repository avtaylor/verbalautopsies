# Load all agreement metric functions from the project folder or R subfolder.

# Source paths are relative to the working directory shown by getwd().
# Accept either the project folder or its R subfolder without changing it.
metrics_code_dir <- if (file.exists("exact_agreement.R")) {
  "."
} else if (file.exists(file.path("R", "exact_agreement.R"))) {
  "R"
} else {
  stop("Set the working directory to the project folder or its R subfolder.")
}

source(file.path(metrics_code_dir, "exact_agreement.R"))
source(file.path(metrics_code_dir, "chance_corrected_concordance.R"))
source(file.path(metrics_code_dir, "cause_fractions.R"))
source(file.path(metrics_code_dir, "cause_detection.R"))
source(file.path(metrics_code_dir, "flexible_agreement.R"))
