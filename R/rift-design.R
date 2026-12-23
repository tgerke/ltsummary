# The design vocabulary of tbl_rift(): rifttable's `type` strings, grouped by
# what they need from the data and how they are computed.
rift_families <- list(
  binary = c("outcomes", "outcomes/total", "cases/controls", "risk", "risk (ci)", "outcomes (risk)",
             "outcomes/total (risk)"),
  continuous = c("total", "sum", "range", "mean", "mean (ci)", "mean (sd)", "sd", "geomean", "median",
                 "median (iqr)"),
  event_time = c("events", "time", "events/time", "events/total", "rate", "rate (ci)",
                 "events/time (rate)", "surv", "surv (ci)", "cuminc", "cuminc (ci)", "medsurv",
                 "medsurv (ci)", "medfu", "medfu (iqr)", "maxfu"),
  survdiff = c("survdiff", "cumincdiff", "survratio", "cumincratio"),
  cox = "hr",
  binary_model = c("rr", "rd", "or"),
  continuous_model = c("diff", "irr", "irrrob", "fold", "foldlog")
)
rift_model_families <- c("survdiff", "cox", "binary_model", "continuous_model")
rift_descriptive_families <- c("binary", "continuous", "event_time")
rift_ratio_types <- c("rr", "or", "hr", "irr", "irrrob", "fold", "foldlog", "survratio", "cumincratio")
rift_survival_families <- c("event_time", "survdiff", "cox")

rift_family <- function(type) {
  vapply(type, function(t) {
    hit <- names(rift_families)[vapply(rift_families, function(f) t %in% f, logical(1))]
    if (length(hit)) hit[1] else NA_character_
  }, character(1), USE.NAMES = FALSE)
}

# Which of the table's digit arguments a type rounds with.
rift_digit_family <- function(type) {
  if (type %in% rift_ratio_types) return("ratio")
  if (type %in% c("risk", "risk (ci)", "outcomes (risk)", "outcomes/total (risk)", "surv", "surv (ci)",
                  "cuminc", "cuminc (ci)", "rd", "survdiff", "cumincdiff")) return("risk")
  if (type %in% c("rate", "rate (ci)", "events/time (rate)")) return("rate")
  if (type %in% c("time", "events/time")) return("time")
  if (type %in% c("outcomes", "outcomes/total", "cases/controls", "total", "events", "events/total")) return("count")
  "diff"
}

# Normalize the `design` data frame: fill the columns rifttable defaults,
# lower-case and classify the types, parse the labels, and check that every
# variable a row needs exists in `data`. Returns a data frame with one row
# per design row and list columns `stratum` and `arguments`.
rift_design <- function(design, data) {
  check_data_frame(design, "design")
  design <- as.data.frame(design, stringsAsFactors = FALSE)
  n <- nrow(design)
  if (!n) {
    abort("The `design` argument must have at least one row.")
  }
  if (!"type" %in% names(design)) {
    abort("The `design` argument must have a `type` column.")
  }
  chr_column <- function(col, empty_is_na = TRUE) {
    if (!col %in% names(design)) {
      return(rep(NA_character_, n))
    }
    x <- design[[col]]
    if (is.list(x)) {
      x <- vapply(x, function(v) if (is.null(v) || !length(v) || is.na(v[1])) NA_character_ else as.character(v[1]), character(1))
    }
    x <- as.character(x)
    if (empty_is_na) x[!is.na(x) & !nzchar(trimws(x))] <- NA_character_
    x
  }
  num_column <- function(col) {
    if (!col %in% names(design)) {
      return(rep(NA_real_, n))
    }
    x <- design[[col]]
    if (is.list(x)) x <- vapply(x, function(v) if (is.null(v) || !length(v)) NA_real_ else as.numeric(v[1]), numeric(1))
    if (!is.numeric(x) && !all(is.na(x))) {
      abort("The `", col, "` column of `design` must be numeric.")
    }
    as.numeric(x)
  }

  type <- chr_column("type", empty_is_na = FALSE)
  type[is.na(type)] <- ""
  # the label defaults to the type as written
  label <- if ("label" %in% names(design)) chr_column("label", empty_is_na = FALSE) else type
  label[is.na(label)] <- ""
  type <- tolower(trimws(type))
  type[type == "blank"] <- ""
  joint <- grepl("_joint$", type)
  base_type <- sub("_joint$", "", type)
  family <- rift_family(base_type)
  unknown <- type != "" & is.na(family)
  if (any(unknown)) {
    abort(
      "Unknown `type` in `design`: ", paste0("\"", unique(type[unknown]), "\"", collapse = ", "),
      ". See `?tbl_rift_design` for the available types."
    )
  }
  bad_joint <- joint & !family %in% rift_model_families
  if (any(bad_joint)) {
    abort(
      "The \"_joint\" suffix applies to comparative types only, not to ",
      paste0("\"", unique(type[bad_joint]), "\"", collapse = ", "), "."
    )
  }
  parts <- rift_label_parts(label)

  d <- data.frame(
    row = seq_len(n), label = label, display = parts$display, indent = parts$indent,
    bold = parts$bold, italic = parts$italic, type = type, base_type = base_type, joint = joint,
    family = family, exposure = chr_column("exposure"), outcome = chr_column("outcome"),
    time = chr_column("time"), time2 = chr_column("time2"), event = chr_column("event"),
    effect_modifier = chr_column("effect_modifier"), trend = chr_column("trend"),
    weights = chr_column(if ("weights" %in% names(design)) "weights" else "weight"),
    confounders = chr_column("confounders"), type2 = chr_column("type2"), digits = num_column("digits"),
    nmin = num_column("nmin"), ci = num_column("ci"), to = chr_column("to", empty_is_na = FALSE),
    stringsAsFactors = FALSE
  )
  d$confounders[is.na(d$confounders)] <- ""
  d$na_rm <- if ("na_rm" %in% names(design)) as.logical(design$na_rm) else rep(NA, n)
  d$na_rm[is.na(d$na_rm)] <- FALSE
  d$stratum <- rift_stratum_column(design, n)
  d$arguments <- rift_arguments_column(design, n)
  # as in rifttable 0.7.3, a `timepoint` column wins over `arguments`, which
  # fills its missing values
  timepoint <- num_column("timepoint")
  for (i in which(!is.na(timepoint))) d$arguments[[i]]$timepoint <- timepoint[i]

  if (any(!is.na(d$weights))) {
    abort("The `weights` column of `design` is not supported in ltsummary 0.10.0.")
  }
  if (any(!is.na(d$type2))) {
    abort("The `type2` column of `design` is not supported in ltsummary 0.10.0.")
  }
  bad_ci <- !is.na(d$ci) & (d$ci <= 0 | d$ci >= 1)
  if (any(bad_ci)) {
    abort("The `ci` column of `design` must hold confidence levels between 0 and 1.")
  }
  bad_digits <- !is.na(d$digits) & (d$digits < 0 | d$digits != trunc(d$digits))
  if (any(bad_digits)) {
    abort("The `digits` column of `design` must hold whole numbers.")
  }
  bad_nmin <- !is.na(d$nmin) & d$nmin < 0
  if (any(bad_nmin)) {
    abort("The `nmin` column of `design` must hold non-negative numbers.")
  }
  rift_check_variables(d, data)
  d
}

# Leading spaces indent a label; a label wrapped in or containing
# `**bold**`, and one wrapped in `*italic*` or `_italic_`, is emphasised as a
# whole (lt cells are not markdown, decisions/0007).
rift_label_parts <- function(label) {
  indent <- grepl("^ {2,}", label)
  text <- trimws(label)
  bold <- grepl("\\*\\*[^*]+\\*\\*", text)
  text <- gsub("\\*\\*([^*]+)\\*\\*", "\\1", text)
  italic <- grepl("(^|[^*])\\*[^*]+\\*([^*]|$)", text) | grepl("^_[^_]+_$", text)
  text <- gsub("(^|[^*])\\*([^*]+)\\*", "\\1\\2", text)
  text <- sub("^_([^_]+)_$", "\\1", text)
  list(display = text, indent = indent, bold = bold, italic = italic)
}

# `stratum`: NULL or "" is no subsetting, NA the rows with a missing effect
# modifier, anything else the levels to keep (several allowed). rifttable 0.7.3
# also reads `strata`, when there is no `stratum`.
rift_stratum_column <- function(design, n) {
  col <- intersect(c("stratum", "strata"), names(design))
  if (!length(col)) {
    return(rep(list(NULL), n))
  }
  x <- design[[col[1]]]
  if (!is.list(x)) x <- as.list(x)
  lapply(x, function(s) {
    if (is.null(s)) return(NULL)
    if (is.character(s)) s <- s[is.na(s) | s != ""]
    if (!length(s)) return(NULL)
    s
  })
}

# `arguments`: a list column of named lists (or NULL / NA for none).
rift_arguments_column <- function(design, n) {
  if (!"arguments" %in% names(design)) {
    return(rep(list(list()), n))
  }
  x <- design$arguments
  if (!is.list(x)) {
    if (all(is.na(x))) return(rep(list(list()), n))
    abort("The `arguments` column of `design` must be a list column of named lists.")
  }
  lapply(x, function(a) {
    if (is.null(a) || (is.atomic(a) && length(a) == 1L && is.na(a))) return(list())
    if (!is.list(a) || (length(a) && (is.null(names(a)) || !all(nzchar(names(a)))))) {
      abort("Each element of the `arguments` column of `design` must be a named list, e.g. `list(timepoint = 1)`.")
    }
    a
  })
}

# One argument of a design row's `arguments` list.
rift_argument <- function(arguments, name, default = NULL, numeric = FALSE, logical = FALSE,
                          choices = NULL) {
  value <- arguments[[name]]
  if (is.null(value)) {
    return(default)
  }
  if (numeric && (!is.numeric(value) || length(value) != 1L || is.na(value))) {
    abort("The `", name, "` element of `arguments` in `design` must be a single number.")
  }
  if (logical && (!is.logical(value) || length(value) != 1L || is.na(value))) {
    abort("The `", name, "` element of `arguments` in `design` must be `TRUE` or `FALSE`.")
  }
  if (!is.null(choices)) {
    value <- arg_match(value, choices, arg = paste0("arguments$", name))
  }
  value
}

# "variable@level" for competing events.
rift_parse_at <- function(x) {
  if (is.na(x) || !grepl("@", x, fixed = TRUE)) {
    return(list(variable = x, level = NULL))
  }
  parts <- strsplit(x, "@", fixed = TRUE)[[1]]
  list(variable = parts[1], level = paste(parts[-1], collapse = "@"))
}

# Every variable a row refers to must exist in `data`, and the variables a
# type needs must be given.
rift_check_variables <- function(d, data) {
  columns <- names(data)
  for (i in seq_len(nrow(d))) {
    if (d$type[i] == "") next
    family <- d$family[i]
    needed <- switch(family,
      binary = , binary_model = , continuous_model = "outcome",
      continuous = if (d$base_type[i] == "total") character() else "outcome",
      event_time = , cox = , survdiff = c("time", "event")
    )
    for (col in needed) {
      if (is.na(d[[col]][i])) {
        abort(
          "Row ", i, " of `design` (type \"", d$type[i], "\") needs the `", col, "` column."
        )
      }
    }
    for (col in c("exposure", "outcome", "time", "time2", "event", "effect_modifier", "trend")) {
      value <- d[[col]][i]
      if (is.na(value)) next
      variable <- if (col == "event") rift_parse_at(value)$variable else value
      if (!variable %in% columns) {
        abort(
          "Row ", i, " of `design` (type \"", d$type[i], "\"): the `", col, "` variable \"", variable,
          "\" is not a column of `data`."
        )
      }
    }
    if (!is.na(d$trend[i]) && !is.numeric(data[[d$trend[i]]])) {
      abort("The `trend` variable \"", d$trend[i], "\" must be numeric.")
    }
    if (d$joint[i] && (is.na(d$effect_modifier[i]) || is.null(d$stratum[[i]]))) {
      abort(
        "Row ", i, " of `design` (type \"", d$type[i], "\"): a joint model needs the ",
        "`effect_modifier` and `stratum` columns."
      )
    }
    if (family == "survdiff" && is.null(d$arguments[[i]]$timepoint)) {
      abort(
        "Row ", i, " of `design` (type \"", d$type[i], "\") needs a time point in the `timepoint` ",
        "column, e.g. `timepoint = 12`."
      )
    }
    if (!is.na(d$time2[i]) && !is.null(rift_parse_at(d$event[i])$level)) {
      abort(
        "Row ", i, " of `design`: competing events with a `time2` variable need clustered ",
        "observations (`id`), which ltsummary 0.10.0 does not support."
      )
    }
  }
  invisible(d)
}

# The fields of one design row as a list (list columns give their element).
rift_row <- function(d, i) {
  lapply(d, function(col) col[[i]])
}

# The analysis data of one design row: rows restricted to the effect-modifier
# stratum (or the joint exposure-by-modifier factor built for a "_joint"
# type), the standard columns `.outcome`, `.time`, `.event` and
# `.event_compete` (the factor status of competing events), `.time2` and
# `.time_orig` with late entry, and `na_rm` applied. With `is_trend` the
# numeric trend variable replaces `.exposure`. Returns the data with
# attributes `joint` (the joint levels of the stratum, or NULL), `reference`
# (the level of `.exposure` that is the reference) and `event_type`.
rift_prepare <- function(data, row, is_trend = FALSE) {
  df <- data
  joint <- NULL
  if (row$joint && !is_trend) {
    em <- df[[row$effect_modifier]]
    stratum <- row$stratum
    if (length(stratum) != 1L || is.na(stratum)) {
      abort("A joint model needs a single, non-missing `stratum` in `design` (row ", row$row, ").")
    }
    df <- subset_rows(df, !is.na(em))
    em <- factor(em[!is.na(em)])
    if (!as.character(stratum) %in% levels(em)) {
      abort(
        "The `stratum` \"", stratum, "\" is not a level of the effect modifier \"",
        row$effect_modifier, "\" (row ", row$row, " of `design`)."
      )
    }
    x_levels <- levels(df$.exposure)
    joint_levels <- as.vector(t(outer(levels(em), x_levels, paste, sep = "\r")))
    joint_value <- ifelse(is.na(df$.exposure), NA_character_, paste(em, df$.exposure, sep = "\r"))
    df$.exposure <- factor(joint_value, levels = joint_levels)
    joint <- paste(stratum, x_levels, sep = "\r")
  } else if (!is.na(row$effect_modifier) && !is.null(row$stratum)) {
    em <- df[[row$effect_modifier]]
    stratum <- row$stratum
    keep <- as.character(em) %in% as.character(stratum[!is.na(stratum)])
    if (anyNA(stratum)) keep <- keep | is.na(em)
    df <- subset_rows(df, keep)
    if (!nrow(df)) {
      warning(
        "Effect modifier \"", row$effect_modifier, "\": stratum \"",
        paste(stratum, collapse = ", "), "\" is empty (0 observations).",
        call. = FALSE
      )
    }
  }
  if (is_trend) {
    df$.exposure <- df[[row$trend]]
  }

  event_type <- NULL
  if (!is.na(row$outcome)) {
    df$.outcome <- rift_outcome_values(df[[row$outcome]], row)
  }
  if (!is.na(row$time) && !is.na(row$event)) {
    ev <- rift_parse_at(row$event)
    e <- df[[ev$variable]]
    if (!is.null(ev$level)) {
      if (!is.factor(e)) {
        abort(
          "The event variable \"", ev$variable, "\" with competing events (`event = \"",
          row$event, "\"`) must be a factor whose first level is the censoring code."
        )
      }
      if (!ev$level %in% levels(e)) {
        abort(
          "The event type \"", ev$level, "\" is not a level of \"", ev$variable, "\". Available: ",
          paste0("\"", levels(e), "\"", collapse = ", "), "."
        )
      }
      # survival takes the first level of a factor status as the censoring code
      if (ev$level == levels(e)[1]) {
        abort(
          "The event type \"", ev$level, "\" is the first level of \"", ev$variable, "\", which ",
          "survival takes as the censoring code. Put the censoring level first, e.g. ",
          "`factor(x, levels = c(\"censor\", ...))`."
        )
      }
      event_type <- ev$level
      df$.event_compete <- e
      df$.event <- ifelse(is.na(e), NA_real_, as.numeric(e == ev$level))
    } else {
      if (is.factor(e) || is.character(e)) {
        abort(
          "The event variable \"", ev$variable, "\" must be coded 0/1 or FALSE/TRUE; competing ",
          "events are requested as `event = \"", ev$variable, "@level\"`."
        )
      }
      if (!all(stats::na.omit(e) %in% c(0, 1))) {
        abort("The event variable \"", ev$variable, "\" must be coded 0/1 or FALSE/TRUE.")
      }
      df$.event <- as.numeric(e)
      df$.event_compete <- df$.event
    }
    t <- df[[row$time]]
    if (!is.numeric(t)) {
      abort("The time variable \"", row$time, "\" must be numeric, not ", class_label(t), ".")
    }
    if (!is.na(row$time2)) {
      t2 <- df[[row$time2]]
      if (!is.numeric(t2)) {
        abort("The `time2` variable \"", row$time2, "\" must be numeric, not ", class_label(t2), ".")
      }
      df$.time_orig <- t
      df$.time2 <- t2
      df$.time <- t2 - t
    } else {
      df$.time <- t
    }
  }
  if (row$na_rm) {
    keep <- rep(TRUE, nrow(df))
    if (!is.null(df$.outcome)) keep <- keep & !is.na(df$.outcome)
    for (col in intersect(c(".time", ".event", ".time2"), names(df))) keep <- keep & !is.na(df[[col]])
    df <- subset_rows(df, keep)
  }
  structure(df, joint = joint, event_type = event_type, time2 = !is.na(row$time2))
}

# The outcome of a row: binary families need 0/1 or logical values,
# continuous families a numeric variable.
rift_outcome_values <- function(x, row) {
  if (row$family %in% c("binary", "binary_model")) {
    if (is.logical(x)) {
      return(as.numeric(x))
    }
    if (!is.numeric(x) || !all(stats::na.omit(x) %in% c(0, 1))) {
      abort(
        "type \"", row$type, "\": the outcome variable \"", row$outcome, "\" must be coded 0/1 or ",
        "FALSE/TRUE."
      )
    }
    return(as.numeric(x))
  }
  if (!is.numeric(x)) {
    abort(
      "type \"", row$type, "\": the outcome variable \"", row$outcome, "\" must be numeric, not ",
      class_label(x), "."
    )
  }
  x
}

# The count `nmin` compares with, per level of `.exposure`: observations,
# observations with the outcome, or events.
rift_counts <- function(df, suppress) {
  x <- df$.exposure
  keep <- switch(suppress,
    total = rep(TRUE, nrow(df)),
    binary = !is.na(df$.outcome) & df$.outcome == 1,
    event = !is.na(df$.event) & df$.event == 1
  )
  counts <- table(x[keep])
  stats::setNames(as.integer(counts), names(counts))
}

rift_suppress_family <- function(family, base_type) {
  switch(family,
    binary = , binary_model = "binary",
    event_time = , cox = , survdiff = "event",
    "total"
  )
}
