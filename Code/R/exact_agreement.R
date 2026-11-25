# Exact agreement, Cohen's kappa, and macro / support-weighted F1.
# Labels include the union of reference and prediction, including BLANK.

exact_metrics <- function(reference, prediction) {
    n <- length(reference)
    labels <- sort(unique(c(reference, prediction)))
    cm <- table(factor(reference, levels = labels), factor(prediction, levels = labels))
    support <- rowSums(cm)
    predicted <- colSums(cm)
    tp <- diag(cm)
    fp <- predicted - tp
    fn <- support - tp
    precision <- ifelse(tp + fp > 0, tp/(tp + fp), 0)
    recall <- ifelse(tp + fn > 0, tp/(tp + fn), 0)
    f1 <- ifelse(precision + recall > 0, 2 * precision * recall/(precision + recall), 0)
    observed <- if (n) 
        sum(tp)/n
    else NA_real_
    chance <- if (n) 
        sum((support/n) * (predicted/n))
    else NA_real_
    kappa <- if (is.finite(chance) && chance < 1) 
        (observed - chance)/(1 - chance)
    else NA_real_
    list(summary = data.frame(n_compared = n, n_exact_agreement = sum(tp), accuracy = observed, 
        cohen_kappa = kappa, f1_macro = if (length(f1)) mean(f1) else NA_real_, f1_weighted = if (n) sum(f1 * 
            support)/n else NA_real_, n_labels = length(labels)), detail = data.frame(label = labels, 
        support = as.numeric(support), true_positive = as.numeric(tp), false_positive = as.numeric(fp), 
        false_negative = as.numeric(fn), precision = as.numeric(precision), recall = as.numeric(recall), 
        f1 = as.numeric(f1)))
}

exact_analysis <- function(master) {
    summaries <- list()
    details <- list()
    for (exp in EXPERIMENTS) for (type in c("direct", "underlying")) for (level in LEVELS) {
        d <- comparison(master, exp, level, type)
        result <- exact_metrics(d$reference, d$prediction)
        key <- data.frame(experiment = exp, code_type = type, level = level)
        summaries[[length(summaries) + 1]] <- cbind(key, physician_reference_records = nrow(d), 
            experiment_blank_predictions = sum(d$prediction == BLANK), result$summary)
        details[[length(details) + 1]] <- cbind(key, result$detail)
    }
    list(summary = bind_rows(summaries), detail = bind_rows(details))
}

