# Shared data loading, eligibility rules, and code hierarchy.
# 00-00-00 contributes at Level 1 only; blank predictions use BLANK.

EXPERIMENTS <- paste0("EXP", 1:5)

LEVELS <- c("level1", "level2", "level3")

VA_LABELS <- c(`1` = "Adult", `2` = "Child", `3` = "Neonate/stillbirth")

BLANK <- "BLANK"

LEVEL1_ONLY <- "00-00-00"

read_input <- function(path) {
    if (!file.exists(path)) 
        stop("Missing input: ", path)
    read.csv(path, colClasses = "character", check.names = FALSE, na.strings = NULL, stringsAsFactors = FALSE, 
        fileEncoding = "UTF-8-BOM")
}

check_ids <- function(d, name) {
    if (!"ident" %in% names(d) || anyNA(d$ident) || any(!nzchar(trimws(d$ident))) || anyDuplicated(d$ident)) 
        stop(name, ": empty or duplicate identifiers")
}

clean_code <- function(x) {
    x <- trimws(as.character(x))
    x[is.na(x) | tolower(x) %in% c("", "nan", "none", "null", "na", "n/a")] <- ""
    x
}

at_level <- function(x, level) {
    x <- clean_code(x)
    n <- switch(level, level1 = 2L, level2 = 5L, level3 = 8L, stop("Unknown level"))
    substr(x, 1L, n)
}

load_data <- function(data_dir) {
    master <- NULL
    for (name in c("PHY", EXPERIMENTS)) {
        d <- read_input(file.path(data_dir, paste0(name, ".csv")))
        check_ids(d, name)
        expected <- if (name == "PHY") 
            c("ident", "PHY_direct", "PHY_underlying", "PHY_contrib", "vatype")
        else c("ident", paste0(name, c("_direct", "_underlying", "_contrib_set")))
        if (!identical(names(d), expected)) 
            stop("Unexpected schema: ", name)
        if (is.null(master)) 
            master <- d
        else master <- merge(master, d, by = "ident", all = TRUE, sort = FALSE)
    }
    va <- read_input(file.path(data_dir, "va_type.csv"))
    check_ids(va, "va_type")
    v <- va$vatype[match(master$ident, va$ident)]
    if (anyNA(v) || any(!v %in% names(VA_LABELS))) 
        stop("Missing/invalid VA type")
    known <- !is.na(master$vatype) & nzchar(master$vatype)
    if (any(master$vatype[known] != v[known])) 
        stop("PHY and va_type disagree")
    master$vatype <- v
    demographics <- read_input(file.path(data_dir, "age_sex.csv"))
    check_ids(demographics, "age_sex")
    for (column in c("Age", "Sex")) master[[column]] <- demographics[[column]][match(master$ident, 
        demographics$ident)]
    flags <- read_input(file.path(data_dir, "narrative_availability.csv"))
    check_ids(flags, "narrative_availability")
    f <- tolower(flags$has_original_narrative[match(master$ident, flags$ident)])
    if (anyNA(f) || any(!f %in% c("true", "false", "1", "0"))) 
        stop("Missing/invalid narrative flag")
    master$has_original_narrative <- f %in% c("true", "1")
    master <- master[order(master$ident), , drop = FALSE]
    rownames(master) <- NULL
    master
}

cause_names <- function(data_dir) {
    txt <- paste(readLines(file.path(data_dir, "MEIRU_CODS_LIST.txt"), warn = FALSE, encoding = "UTF-8"), 
        collapse = "\n")
    pattern <- "\\b[0-9]{1,2}\\s*-\\s*[0-9]{1,2}\\s*-\\s*[0-9]{1,2}\\b"
    m <- gregexpr(pattern, txt, perl = TRUE)[[1]]
    lens <- attr(m, "match.length")
    if (m[1] < 0) 
        stop("No codebook codes found")
    codes <- character(length(m))
    descriptions <- codes
    for (i in seq_along(m)) {
        raw <- substr(txt, m[i], m[i] + lens[i] - 1)
        codes[i] <- paste(sprintf("%02d", as.integer(strsplit(gsub("\\s", "", raw), "-")[[1]])), 
            collapse = "-")
        end <- if (i < length(m)) 
            m[i + 1] - 1
        else nchar(txt)
        description <- substr(txt, m[i] + lens[i], end)
        description <- sub("|", "", description, fixed = TRUE)
        descriptions[i] <- trimws(gsub("\\s+", " ", description))
    }
    keep <- !duplicated(codes)
    codes <- codes[keep]
    descriptions <- descriptions[keep]
    if (!LEVEL1_ONLY %in% codes) {
        codes <- c(codes, LEVEL1_ONLY)
        descriptions <- c(descriptions, "Unspecifiable: Level 1 only")
    }
    maps <- list(level3 = setNames(descriptions, codes))
    for (level in c("level1", "level2")) {
        groups <- split(descriptions, at_level(codes, level))
        maps[[level]] <- vapply(groups, function(values) {
            parts <- lapply(strsplit(values, ":", fixed = TRUE), trimws)
            common <- character()
            for (j in seq_len(min(lengths(parts)))) {
                pieces <- vapply(parts, `[`, character(1), j)
                if (length(unique(pieces)) != 1) 
                  break
                common <- c(common, pieces[1])
            }
            if (length(common)) 
                paste(common, collapse = ": ")
            else "Name unavailable"
        }, character(1))
    }
    maps$level1["00"] <- "Unspecifiable"
    maps$level2["00-00"] <- "Unspecifiable"
    maps
}

get_name <- function(codes, level, maps) {
    result <- unname(maps[[level]][codes])
    result[is.na(result)] <- "Code absent from MEIRU code list"
    result
}

comparison <- function(master, experiment, level, code_type = "underlying") {
    ref <- clean_code(master[[paste0("PHY_", code_type)]])
    keep <- nzchar(ref) & (level == "level1" | ref != LEVEL1_ONLY)
    d <- master[keep, c("ident", "vatype"), drop = FALSE]
    d$reference <- at_level(ref[keep], level)
    pred <- clean_code(master[[paste0(experiment, "_", code_type)]][keep])
    missing <- !nzchar(pred) | (level != "level1" & pred == LEVEL1_ONLY)
    pred <- at_level(pred, level)
    pred[missing] <- BLANK
    d$prediction <- pred
    d
}

panel_data <- function(master, panel) {
    if (panel == "Overall") 
        master
    else master[unname(VA_LABELS[master$vatype]) == panel, , drop = FALSE]
}

parse_set <- function(x) {
    x <- clean_code(x)
    if (!nzchar(x)) 
        return(character())
    codes <- regmatches(x, gregexpr("[0-9]{2}-[0-9]{2}-[0-9]{2}", x, perl = TRUE))[[1]]
    sort(unique(codes))
}

pooled_sets <- function(master, name, variant = "all_causes") {
    lapply(seq_len(nrow(master)), function(i) {
        if (variant == "underlying") {
            x <- clean_code(master[[paste0(name, "_underlying")]][i])
            return(x[nzchar(x)])
        }
        x <- clean_code(c(master[[paste0(name, "_direct")]][i], master[[paste0(name, "_underlying")]][i]))
        if (variant == "all_causes") 
            x <- c(x, if (name == "PHY") clean_code(master$PHY_contrib[i]) else parse_set(master[[paste0(name, 
                "_contrib_set")]][i]))
        sort(unique(x[nzchar(x)]))
    })
}

sets_at_level <- function(sets, level) lapply(sets, function(x) sort(unique(at_level(x[level == 
    "level1" | x != LEVEL1_ONLY], level))))

bind_rows <- function(rows) {
    if (!length(rows)) 
        return(data.frame())
    rownames_result <- do.call(rbind, rows)
    rownames(rownames_result) <- NULL
    rownames_result
}

