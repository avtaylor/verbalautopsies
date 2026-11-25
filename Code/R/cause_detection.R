# EXP1 Level 2 cause detection and shared-denominator distributions.
# Missed cases are false negatives; distribution differences are net FP minus FN.

cause_detection <- function(master, baseline, maps, cohort) {
    rows <- list()
    distributions <- list()
    population <- list()
    for (panel in c("Overall", unname(VA_LABELS))) {
        p <- panel_data(master, panel)
        d <- comparison(p, "EXP1", "level2")
        base <- comparison(panel_data(baseline, panel), "EXP1", "level2")
        n <- nrow(d)
        population_n <- nrow(p)
        population[[length(population) + 1]] <- data.frame(cohort = cohort, panel = panel, 
            total_va_records = population_n, eligible_level1 = nrow(comparison(p, "EXP1", "level1")), 
            eligible_level2 = n, excluded_from_level2 = population_n - n)
        causes <- setdiff(sort(unique(c(base$reference, base$prediction))), BLANK)
        for (code in causes) {
            tp <- sum(d$reference == code & d$prediction == code)
            fn <- sum(d$reference == code & d$prediction != code)
            fp <- sum(d$reference != code & d$prediction == code)
            tn <- n - tp - fn - fp
            support <- tp + fn
            key <- data.frame(cohort = cohort, panel = panel, cause_code = code, cause_name = get_name(code, 
                "level2", maps))
            rows[[length(rows) + 1]] <- cbind(key, physician_cases = support, exp1_cases = tp + 
                fp, exact_matches = tp, missed_cases = fn, false_positives = fp, true_negatives = tn, 
                n_eligible = n, va_population = population_n, sensitivity = if (support) 
                  tp/support
                else NA_real_, specificity = if (tn + fp) 
                  tn/(tn + fp)
                else NA_real_, missed_pct_eligible = 100 * fn/n, missed_pct_va_population = 100 * 
                  fn/population_n)
            distributions[[length(distributions) + 1]] <- cbind(key, n_eligible = n, physician_count = support, 
                exp1_count = tp + fp, physician_pct = 100 * support/n, exp1_pct = 100 * (tp + 
                  fp)/n, difference_pp = 100 * (fp - fn)/n, missing_predictions = sum(d$prediction == 
                  BLANK))
        }
    }
    list(causes = bind_rows(rows), distributions = bind_rows(distributions), population = bind_rows(population))
}

