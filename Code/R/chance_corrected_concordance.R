# CCC uses physician-observed cause lists within each cohort/panel/level.
# At least two physician causes are required.

ccc_analysis <- function(master, maps) {
    summaries <- list()
    details <- list()
    lists <- list()
    for (panel in c("Overall", unname(VA_LABELS))) for (level in LEVELS) {
        p <- panel_data(master, panel)
        ref <- comparison(p, "EXP1", level)$reference
        causes <- sort(unique(ref))
        k <- length(causes)
        if (k < 2) 
            stop("CCC requires at least two physician causes: ", panel, " ", level)
        for (code in causes) lists[[length(lists) + 1]] <- data.frame(panel = panel, level = level, 
            cause_code = code, cause_name = get_name(code, level, maps), physician_support = sum(ref == 
                code), n_admissible_causes = k)
        for (exp in EXPERIMENTS) {
            d <- comparison(p, exp, level)
            scores <- numeric()
            for (code in causes) {
                support <- sum(d$reference == code)
                tp <- sum(d$reference == code & d$prediction == code)
                sensitivity <- tp/support
                score <- (sensitivity - 1/k)/(1 - 1/k)
                scores <- c(scores, score)
                details[[length(details) + 1]] <- data.frame(panel = panel, experiment = exp, 
                  code_type = "underlying", level = level, cause_code = code, cause_name = get_name(code, 
                    level, maps), physician_support = support, true_positive = tp, false_negative = support - 
                    tp, cause_concordance_sensitivity = sensitivity, n_admissible_causes = k, 
                  chance_concordance = 1/k, cause_specific_ccc = score)
            }
            summaries[[length(summaries) + 1]] <- data.frame(panel = panel, experiment = exp, 
                code_type = "underlying", level = level, n_eligible_records = nrow(d), n_admissible_causes = k, 
                chance_concordance = 1/k, unweighted_mean_ccc = mean(scores))
        }
    }
    list(summary = bind_rows(summaries), detail = bind_rows(details), cause_lists = bind_rows(lists))
}

