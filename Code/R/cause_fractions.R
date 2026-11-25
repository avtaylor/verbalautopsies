# CSMFs normalize physician and experiment nonblank assignments separately.

csmf_metrics <- function(reference, prediction) {
    ref <- reference[reference != BLANK]
    pred <- prediction[prediction != BLANK]
    labels <- sort(unique(c(ref, pred)))
    rc <- as.numeric(table(factor(ref, levels = labels)))
    pc <- as.numeric(table(factor(pred, levels = labels)))
    rf <- if (length(ref)) 
        rc/length(ref)
    else rc * 0
    pf <- if (length(pred)) 
        pc/length(pred)
    else pc * 0
    error <- sum(abs(rf - pf))
    min_fraction <- if (length(rf)) 
        min(rf)
    else 0
    denominator <- 2 * (1 - min_fraction)
    list(summary = data.frame(physician_nonblank_records = length(ref), experiment_nonblank_records = length(pred), 
        experiment_blank_records = sum(prediction == BLANK), n_causes_union = length(labels), 
        sum_absolute_csmf_error = error, csmf_similarity = 1 - 0.5 * error, csmf_accuracy_chance_corrected = if (denominator) 1 - 
            error/denominator else NA_real_), detail = data.frame(cause_code = labels, physician_count = rc, 
        experiment_count = pc, physician_csmf = rf, experiment_csmf = pf, csmf_difference = pf - 
            rf, absolute_csmf_difference = abs(pf - rf)))
}

csmf_analysis <- function(master) {
    summaries <- list()
    details <- list()
    for (panel in c("Overall", unname(VA_LABELS))) for (level in LEVELS) for (exp in EXPERIMENTS) {
        d <- comparison(panel_data(master, panel), exp, level)
        result <- csmf_metrics(d$reference, d$prediction)
        key <- data.frame(panel = panel, experiment = exp, level = level)
        summaries[[length(summaries) + 1]] <- cbind(key, n_eligible = nrow(d), result$summary)
        details[[length(details) + 1]] <- cbind(key, result$detail)
    }
    list(summary = bind_rows(summaries), detail = bind_rows(details))
}

