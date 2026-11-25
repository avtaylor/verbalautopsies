# Paired whole-record bootstrap with percentile 95% intervals.
# Two empty sets score zero: they provide no agreement evidence.
# In the full cohort only EXP3 is restricted to original narratives.

bootstrap_columns <- function(values, reps, indices = NULL) {
    n <- nrow(values)
    estimates <- matrix(NA_real_, nrow = reps, ncol = ncol(values))
    if (!n) 
        stop("Empty bootstrap cohort")
    if (!is.null(indices)) {
        if (nrow(indices) != reps || ncol(indices) != n || any(indices < 1 | indices > n)) 
            stop("Invalid bootstrap indices")
    }
    for (i in seq_len(reps)) {
        draw <- if (is.null(indices)) 
            sample.int(n, n, replace = TRUE)
        else indices[i, ]
        estimates[i, ] <- colMeans(values[draw, , drop = FALSE])
    }
    list(point = colMeans(values), low = apply(estimates, 2, quantile, probs = 0.025, type = 7), 
        high = apply(estimates, 2, quantile, probs = 0.975, type = 7), draws = estimates)
}

set_scores <- function(left, right) {
    intersection <- length(intersect(left, right))
    union <- length(union(left, right))
    c(any_code_overlap = as.numeric(intersection > 0), mean_jaccard = if (union) intersection/union else 0, 
        exact_set_agreement = as.numeric(union > 0 && identical(sort(left), sort(right))))
}

flexible_analysis <- function(master, reps, cohort, variants = c("all_causes", "underlying_direct", 
    "underlying"), pairwise = FALSE) {
    summaries <- list()
    record_rows <- list()
    for (variant in variants) {
        all_sets <- lapply(c("PHY", EXPERIMENTS), function(name) pooled_sets(master, name, 
            variant))
        names(all_sets) <- c("PHY", EXPERIMENTS)
        for (level in LEVELS) {
            level_sets <- lapply(all_sets, sets_at_level, level = level)
            eligible <- which(lengths(level_sets$PHY) > 0)
            if (cohort == "common") {
                pairs <- lapply(EXPERIMENTS, function(exp) c("PHY", exp))
                if (pairwise) 
                  pairs <- c(pairs, combn(EXPERIMENTS, 2, simplify = FALSE))
                values <- matrix(0, nrow = length(eligible), ncol = length(pairs) * 3)
                for (j in seq_along(pairs)) {
                  pair <- pairs[[j]]
                  scores <- t(vapply(eligible, function(i) set_scores(level_sets[[pair[1]]][[i]], 
                    level_sets[[pair[2]]][[i]]), numeric(3)))
                  values[, (3 * j - 2):(3 * j)] <- scores
                  record_rows[[length(record_rows) + 1]] <- data.frame(cohort = cohort, variant = variant, 
                    level = level, experiment_a = pair[1], experiment_b = pair[2], ident = master$ident[eligible], 
                    any_code_overlap = scores[, 1], mean_jaccard = scores[, 2], exact_set_agreement = scores[, 
                      3])
                }
                boot <- bootstrap_columns(values, reps)
                for (j in seq_along(pairs)) for (k in 1:3) {
                  col <- 3 * j - 3 + k
                  pair <- pairs[[j]]
                  summaries[[length(summaries) + 1]] <- data.frame(cohort = cohort, variant = variant, 
                    level = level, experiment_a = pair[1], experiment_b = pair[2], measure = c("any_code_overlap", 
                      "mean_jaccard", "exact_set_agreement")[k], n_records = length(eligible), 
                    point_estimate = boot$point[col], ci_95_low = boot$low[col], ci_95_high = boot$high[col])
                }
            }
            else {
                for (exp in EXPERIMENTS) {
                  ids <- eligible[exp != "EXP3" | master$has_original_narrative[eligible]]
                  scores <- t(vapply(ids, function(i) set_scores(level_sets$PHY[[i]], level_sets[[exp]][[i]]), 
                    numeric(3)))
                  boot <- bootstrap_columns(scores, reps)
                  for (k in 1:3) summaries[[length(summaries) + 1]] <- data.frame(cohort = "exp3_narrative", 
                    variant = variant, level = level, experiment_a = "PHY", experiment_b = exp, 
                    measure = c("any_code_overlap", "mean_jaccard", "exact_set_agreement")[k], 
                    n_records = length(ids), point_estimate = boot$point[k], ci_95_low = boot$low[k], 
                    ci_95_high = boot$high[k])
                }
            }
        }
    }
    list(summary = bind_rows(summaries), records = bind_rows(record_rows))
}

