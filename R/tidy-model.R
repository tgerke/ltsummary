# Base-R tidier for tbl_regression(): the columns of broom::tidy(conf.int =
# TRUE) plus the variable, level, reference-row and header-row metadata that
# broom.helpers::tidy_plus_plus() adds in gtsummary (decisions/0010).

# broom::tidy() shape: term, estimate, std.error, statistic, p.value,
# conf.low, conf.high. Built-in tidiers for lm, glm and coxph; other classes
# go through `tidy_fun` or broom::tidy().
tidy_model <- function(x, conf.int = TRUE, conf.level = 0.95, exponentiate = FALSE, tidy_fun = NULL) {
  out <- if (!is.null(tidy_fun)) {
    tidy_fun(x, conf.int = conf.int, conf.level = conf.level, exponentiate = exponentiate)
  } else if (inherits(x, "coxph")) {
    tidy_coxph(x, conf.int, conf.level, exponentiate)
  } else if (inherits(x, c("glm", "lm"))) {
    tidy_lm(x, conf.int, conf.level, exponentiate)
  } else if (requireNamespace("broom", quietly = TRUE)) {
    # tidiers without an `exponentiate` argument warn when it is passed
    args <- c(list(x, conf.int = conf.int, conf.level = conf.level), if (exponentiate) list(exponentiate = TRUE))
    do.call(broom::tidy, args)
  } else {
    abort(
      "There is no built-in tidier for a model of class ", class_label(x), "; install broom, ",
      "or pass a function to the `tidy_fun` argument."
    )
  }
  out <- as.data.frame(out, stringsAsFactors = FALSE)
  if (!all(c("term", "estimate") %in% names(out))) {
    abort("The `tidy_fun` function must return a data frame with `term` and `estimate` columns.")
  }
  if (!conf.int) {
    out$conf.low <- out$conf.high <- NULL
  }
  out$term <- as.character(out$term)
  rownames(out) <- NULL
  out
}

# lm and glm: summary() for the coefficient table (aliased coefficients keep a
# row, as in broom) and confint() for the interval, which is t-based for lm and
# profile likelihood for glm (stats::confint.glm from R 4.4, MASS before that).
tidy_lm <- function(x, conf.int, conf.level, exponentiate) {
  coefs <- stats::coef(x)
  out <- data.frame(
    term = names(coefs), estimate = unname(coefs), std.error = NA_real_, statistic = NA_real_,
    p.value = NA_real_, stringsAsFactors = FALSE
  )
  s <- stats::coef(summary(x))
  idx <- match(rownames(s), out$term)
  out$std.error[idx] <- s[, 2]
  out$statistic[idx] <- s[, 3]
  out$p.value[idx] <- s[, 4]
  if (conf.int) {
    ci <- suppressMessages(stats::confint(x, level = conf.level))
    idx <- match(rownames(ci), out$term)
    out$conf.low <- NA_real_
    out$conf.high <- NA_real_
    out$conf.low[idx] <- ci[, 1]
    out$conf.high[idx] <- ci[, 2]
  }
  exponentiate_tidy(out, exponentiate)
}

# coxph: summary() coefficients and Wald limits from vcov(), which is what
# broom returns because survival has no confint() method for coxph.
tidy_coxph <- function(x, conf.int, conf.level, exponentiate) {
  s <- stats::coef(summary(x))
  out <- data.frame(
    term = rownames(s), estimate = unname(s[, "coef"]), std.error = unname(s[, "se(coef)"]),
    statistic = unname(s[, "z"]), p.value = unname(s[, "Pr(>|z|)"]), stringsAsFactors = FALSE
  )
  if (conf.int) {
    se <- sqrt(diag(stats::vcov(x)))[out$term]
    z <- stats::qnorm((1 + conf.level) / 2)
    out$conf.low <- out$estimate - z * se
    out$conf.high <- out$estimate + z * se
  }
  exponentiate_tidy(out, exponentiate)
}

exponentiate_tidy <- function(out, exponentiate) {
  if (exponentiate) {
    for (col in intersect(c("estimate", "conf.low", "conf.high"), names(out))) {
      out[[col]] <- exp(out[[col]])
    }
  }
  out
}

# The design of a fitted model: one row per model-matrix column with the term
# it belongs to, plus the model frame, levels and contrasts.
model_design <- function(x) {
  mm <- tryCatch(stats::model.matrix(x), error = function(e) NULL)
  if (is.null(mm)) {
    return(NULL)
  }
  assign <- attr(mm, "assign")
  if (is.null(assign) && is.list(x$assign)) {
    assign <- integer(ncol(mm))
    for (i in seq_along(x$assign)) assign[x$assign[[i]]] <- i
  }
  # term labels carry backticks around non-syntactic names; variables are
  # named without them, as in the model frame
  term_labels_raw <- attr(stats::terms(x), "term.labels")
  term_labels <- clean_backticks(term_labels_raw)
  mf <- stats::model.frame(x)
  list(
    columns = colnames(mm),
    assign = assign,
    term_labels = term_labels,
    term_labels_raw = term_labels_raw,
    frame = mf,
    labels = frame_labels(x, mf),
    matrix = mm,
    xlevels = model_xlevels(x, mf),
    contrasts = x$contrasts %||% attr(mm, "contrasts"),
    weights = stats::weights(x) %||% rep(1, nrow(mf))
  )
}

# Variable labels from the model frame. Some frames (coxph) drop the label
# attribute of factors when they subset rows, so fall back to the frame
# rebuilt from the call's data.
frame_labels <- function(x, mf) {
  labels <- lapply(mf, function(v) attr(v, "label"))
  if (any(vapply(labels, is.null, logical(1)))) {
    rebuilt <- tryCatch(stats::model.frame.default(x), error = function(e) NULL)
    for (v in names(mf)) {
      if (is.null(labels[[v]]) && !is.null(rebuilt)) labels[v] <- list(attr(rebuilt[[v]], "label"))
    }
  }
  labels
}

# "`my var`" -> "my var", also inside interactions and calls
clean_backticks <- function(x) {
  gsub("`([^`]*)`", "\\1", x)
}

model_xlevels <- function(x, mf) {
  xlevels <- x$xlevels %||% list()
  for (v in names(mf)) {
    if (is.logical(mf[[v]]) && is.null(xlevels[[v]])) xlevels[[v]] <- c("FALSE", "TRUE")
    if (is.character(mf[[v]]) && is.null(xlevels[[v]])) xlevels[[v]] <- sort(unique(mf[[v]]))
  }
  xlevels
}

# Classify one contrast specification as broom.helpers does: the coding name
# and the position of the reference level, NA when there is none.
contrast_info <- function(contrast, n_levels) {
  if (is.character(contrast)) {
    type <- switch(contrast,
      contr.treatment = , contr.SAS = "treatment", contr.sum = "sum",
      contr.helmert = "helmert", contr.poly = "poly", contr.sdif = "sdif", "other"
    )
    ref <- switch(contrast, contr.treatment = 1L, contr.SAS = , contr.sum = n_levels, NA_integer_)
    return(list(contrasts = contrast, contrasts_type = type, reference = ref))
  }
  same <- function(fn, ...) {
    ref <- tryCatch(fn(n_levels, ...), error = function(e) NULL)
    !is.null(ref) && all(dim(ref) == dim(contrast)) && isTRUE(all.equal(unname(contrast), unname(ref)))
  }
  if (same(stats::contr.treatment)) return(list(contrasts = "contr.treatment", contrasts_type = "treatment", reference = 1L))
  if (same(stats::contr.sum)) return(list(contrasts = "contr.sum", contrasts_type = "sum", reference = n_levels))
  if (same(stats::contr.helmert)) return(list(contrasts = "contr.helmert", contrasts_type = "helmert", reference = NA_integer_))
  if (same(stats::contr.poly)) return(list(contrasts = "contr.poly", contrasts_type = "poly", reference = NA_integer_))
  if (same(stats::contr.SAS)) return(list(contrasts = "contr.SAS", contrasts_type = "treatment", reference = n_levels))
  for (j in seq_len(n_levels)[-1]) {
    if (same(stats::contr.treatment, base = j)) {
      return(list(contrasts = paste0("contr.treatment(base=", j, ")"), contrasts_type = "treatment", reference = j))
    }
  }
  list(contrasts = "custom", contrasts_type = "other", reference = NA_integer_)
}

# For every factor-like variable in the model: its levels, the coefficient
# name of each level and which level is the reference. Coefficient names use
# R's `variablelevel` convention, or `variable<position>` for sum and custom
# contrasts.
model_term_levels <- function(design) {
  out <- list()
  for (v in names(design$xlevels)) {
    levels <- design$xlevels[[v]]
    if (!v %in% design$term_labels) next
    n <- length(levels)
    if (n == length(design$columns[design$assign == match(v, design$term_labels)])) {
      info <- list(contrasts = "no.contrast", contrasts_type = "no.contrast", reference = NA_integer_)
    } else {
      info <- contrast_info(design$contrasts[[v]] %||% "contr.treatment", n)
    }
    raw <- design$term_labels_raw[match(v, design$term_labels)]
    by_level <- paste0(raw, levels)
    by_position <- paste0(raw, seq_len(n))
    observed <- design$columns[design$assign == match(v, design$term_labels)]
    names <- if (all(observed %in% by_level)) by_level else by_position
    out[[v]] <- data.frame(
      variable = v, term = names, level = levels, level_rank = seq_len(n),
      reference = seq_len(n) == (info$reference %||% NA_integer_), contrasts = info$contrasts,
      contrasts_type = info$contrasts_type,
      # only these codings have one coefficient per level, so only they get
      # level labels and a reference row (broom.helpers does the same)
      has_levels = info$contrasts_type %in% c("treatment", "sum", "no.contrast", "sdif"),
      stringsAsFactors = FALSE
    )
    out[[v]]$reference[is.na(out[[v]]$reference)] <- FALSE
  }
  out
}

frame_class <- function(v) {
  if (is.factor(v)) "factor" else if (is.character(v)) "character" else if (is.logical(v)) "logical" else class(v)[1]
}

# Number of observations (and events) contributing to each model-matrix
# column and to each reference level: broom.helpers' terms-contribution
# matrix, a model matrix built after shifting numeric variables above zero so
# that a nonzero entry means "this observation is in this term".
term_n_obs <- function(design, term_levels, status = NULL) {
  mf <- design$frame
  positive <- mf
  for (v in names(positive)) {
    if (is.numeric(positive[[v]]) && (!is.matrix(positive[[v]]) || inherits(positive[[v]], "poly"))) {
      positive[[v]] <- abs(positive[[v]]) + 1
    }
  }
  tcm <- tryCatch(
    stats::model.matrix(
      stats::terms(design$frame), data = positive,
      contrasts.arg = if (length(design$contrasts)) design$contrasts else NULL
    ),
    error = function(e) NULL
  )
  if (is.null(tcm)) {
    return(NULL)
  }
  tcm <- tcm[, colnames(tcm) %in% design$columns, drop = FALSE]
  # a positive entry means the observation is in the term; the -1 entries of
  # sum and Helmert codings do not count (as in broom.helpers)
  contrib <- (tcm > 0) * 1
  w <- design$weights
  in_ref <- lapply(term_levels, function(tl) {
    r <- tl$reference & tl$has_levels
    if (any(r)) as.character(mf[[tl$variable[1]]]) == tl$level[r] else rep(FALSE, nrow(mf))
  })
  out <- list(
    n_obs = colSums(contrib * w),
    n_ref = vapply(in_ref, function(i) if (any(i)) sum(w[i]) else NA_real_, numeric(1))
  )
  if (!is.null(status)) {
    out$n_event <- colSums(contrib * status * w)
    out$n_ref_event <- vapply(in_ref, function(i) if (any(i)) sum((status * w)[i]) else NA_real_, numeric(1))
  }
  out
}

# Build gtsummary's table_body columns from a tidy frame and the model.
tidy_terms <- function(x, tidy, label = NULL, include = NULL, show_single_row = NULL,
                       intercept = FALSE, add_estimate_to_reference_rows = FALSE,
                       exponentiate = FALSE) {
  design <- model_design(x)
  if (is.null(design)) {
    return(tidy_terms_unknown(tidy, label, include, intercept))
  }
  term_levels <- model_term_levels(design)
  tl <- design$term_labels
  assign <- design$assign[match(tidy$term, design$columns)]
  tidy$variable <- ifelse(!is.na(assign) & assign > 0, tl[pmax(assign, 1L)], NA_character_)

  frame <- design$frame
  var_class <- vapply(tl, function(v) if (v %in% names(frame)) frame_class(frame[[v]]) else NA_character_, character(1))
  var_nlevels <- vapply(tl, function(v) {
    if (!v %in% names(design$xlevels)) NA_integer_ else length(design$xlevels[[v]])
  }, integer(1))
  var_label <- vapply(tl, function(v) {
    lab <- design$labels[[v]]
    if (!is.null(label[[v]])) label[[v]] else if (!is.null(lab)) as.character(lab) else v
  }, character(1))
  # an interaction is labelled by its parts
  for (v in tl[grepl("(?<!:):(?!:)", tl, perl = TRUE)]) {
    if (is.null(label[[v]])) {
      parts <- strsplit(v, ":", fixed = TRUE)[[1]]
      var_label[[v]] <- paste(vapply(parts, function(p) var_label[p] %||% p, character(1)), collapse = " * ")
    }
  }

  tidy$var_class <- var_class[tidy$variable]
  tidy$var_nlevels <- var_nlevels[tidy$variable]
  tidy$var_label <- var_label[tidy$variable]
  cat_classes <- c("factor", "character", "logical")
  tidy$var_type <- vapply(seq_len(nrow(tidy)), function(i) {
    if (is.na(tidy$variable[i])) return("intercept")
    cls <- tidy$var_class[i]
    if (cls %in% cat_classes) {
      return(if (isTRUE(tidy$var_nlevels[i] <= 2L)) "dichotomous" else "categorical")
    }
    if (!is.na(cls)) return("continuous")
    if (grepl(":", tidy$variable[i], fixed = TRUE)) "interaction" else "unknown"
  }, character(1))
  contrasts <- vapply(tl, function(v) if (!is.null(term_levels[[v]])) term_levels[[v]]$contrasts[1] else NA_character_, character(1))
  contrasts_type <- vapply(tl, function(v) if (!is.null(term_levels[[v]])) term_levels[[v]]$contrasts_type[1] else NA_character_, character(1))
  tidy$contrasts <- contrasts[tidy$variable]
  tidy$contrasts_type <- contrasts_type[tidy$variable]

  # labels: the level for a factor term, the variable label for a term named
  # after its variable, the term itself otherwise; interaction parts (split on
  # ":" but not on "::") are joined with " * "
  level_of <- function(p) {
    for (tl_i in term_levels) {
      j <- match(p, tl_i$term)
      if (!is.na(j) && tl_i$has_levels[1]) return(tl_i$level[j])
    }
    p <- clean_backticks(p)
    if (p %in% names(var_label)) var_label[[p]] else p
  }
  tidy$label <- vapply(seq_len(nrow(tidy)), function(i) {
    if (is.na(tidy$variable[i])) return(tidy$term[i])
    if (tidy$var_type[i] == "interaction") {
      parts <- strsplit(tidy$term[i], "(?<!:):(?!:)", perl = TRUE)[[1]]
      return(paste(vapply(parts, level_of, character(1)), collapse = " * "))
    }
    level_of(tidy$term[i])
  }, character(1))
  with_levels <- names(term_levels)[vapply(term_levels, function(tl) tl$has_levels[1], logical(1))]
  tidy$reference_row <- ifelse(tidy$variable %in% with_levels, FALSE, NA)

  # reference rows: one per factor-like variable with a reference level
  events <- model_events(x, design)
  n_info <- term_n_obs(design, term_levels, status = events$status)
  tidy$n_obs <- if (!is.null(n_info)) unname(n_info$n_obs[tidy$term]) else NA_real_
  if (!is.null(events)) {
    tidy$n_event <- if (!is.null(n_info)) unname(n_info$n_event[tidy$term]) else NA_real_
  }
  rows <- split(seq_len(nrow(tidy)), tidy$variable)
  ref_rows <- list()
  for (v in with_levels) {
    tl_v <- term_levels[[v]]
    if (!any(tl_v$reference) || !v %in% tidy$variable) next
    r <- which(tl_v$reference)
    ref <- tidy[rows[[v]][1], , drop = FALSE]
    ref[intersect(c("estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high"), names(ref))] <- NA_real_
    ref$term <- tl_v$term[r]
    ref$label <- tl_v$level[r]
    ref$reference_row <- TRUE
    ref$n_obs <- if (!is.null(n_info)) unname(n_info$n_ref[[v]]) else NA_real_
    if (!is.null(events)) {
      ref$n_event <- if (!is.null(n_info)) unname(n_info$n_ref_event[[v]]) else NA_real_
    }
    if (add_estimate_to_reference_rows && tl_v$contrasts_type[1] == "treatment") {
      ref$estimate <- if (exponentiate) 1 else 0
    }
    # broom.helpers' ordering rule: the reference level keeps its place among
    # the levels, before the first row for the first level
    ref$.position <- rows[[v]][1] - 1.25 + r
    if (ref$.position > rows[[v]][1]) ref$.position <- ref$.position - 0.5
    ref_rows[[v]] <- ref
  }
  tidy$.position <- seq_len(nrow(tidy))
  if (length(ref_rows)) {
    tidy <- rbind(tidy, do.call(rbind, ref_rows))
  }
  tidy <- tidy[order(tidy$.position), , drop = FALSE]
  tidy$.position <- NULL

  # header rows: a variable with two or more rows, or a term named differently
  # from the variable, gets a label row; show_single_row variables do not
  tidy$header_row <- NA
  tidy <- add_header_rows(tidy, show_single_row)
  tidy$row_type <- ifelse(tidy$header_row | is.na(tidy$header_row), "label", "level")

  # gtsummary names the intercept after its term
  is_int <- tidy$var_type == "intercept"
  tidy$variable[is_int] <- tidy$term[is_int]
  tidy$var_label[is_int] <- tidy$term[is_int]
  if (!intercept) {
    tidy <- tidy[!is_int, , drop = FALSE]
  }
  if (!is.null(include)) {
    tidy <- tidy[tidy$var_type == "intercept" | tidy$variable %in% include, , drop = FALSE]
    ord <- order(tidy$var_type != "intercept", match(tidy$variable, include))
    tidy <- tidy[ord, , drop = FALSE]
  }
  rownames(tidy) <- NULL
  tidy
}

# A model without a model matrix (e.g. nls): every term is its own variable
# of unknown type, as broom.helpers reports it.
tidy_terms_unknown <- function(tidy, label, include, intercept) {
  tidy$variable <- tidy$term
  tidy$var_class <- NA_character_
  tidy$var_nlevels <- NA_integer_
  tidy$var_label <- vapply(tidy$term, function(v) label[[v]] %||% v, character(1))
  tidy$var_type <- ifelse(tidy$term == "(Intercept)", "intercept", "unknown")
  tidy$contrasts <- NA_character_
  tidy$contrasts_type <- NA_character_
  tidy$label <- tidy$var_label
  tidy$reference_row <- NA
  tidy$n_obs <- NA_real_
  tidy$header_row <- NA
  tidy$row_type <- "label"
  if (!intercept) tidy <- tidy[tidy$var_type != "intercept", , drop = FALSE]
  if (!is.null(include)) {
    tidy <- tidy[tidy$var_type == "intercept" | tidy$variable %in% include, , drop = FALSE]
    tidy <- tidy[order(tidy$var_type != "intercept", match(tidy$variable, include)), , drop = FALSE]
  }
  rownames(tidy) <- NULL
  tidy
}

add_header_rows <- function(tidy, show_single_row) {
  vars <- unique(tidy$variable[!is.na(tidy$variable)])
  pieces <- list()
  for (v in vars) {
    idx <- which(tidy$variable %in% v)
    rows <- tidy[idx, , drop = FALSE]
    if (v %in% show_single_row) {
      non_ref <- rows[!rows$reference_row %in% TRUE, , drop = FALSE]
      if (nrow(non_ref) != 1L) {
        abort(
          "Variable \"", v, "\" was incorrectly requested to be printed on a single row ",
          "with `show_single_row`; it has ", nrow(non_ref), " coefficients."
        )
      }
      non_ref$label <- non_ref$var_label
      non_ref$header_row <- NA
      pieces[[v]] <- non_ref
      next
    }
    needs_header <- nrow(rows) >= 2L || any(clean_backticks(rows$term) != v)
    if (needs_header) {
      header <- rows[1, , drop = FALSE]
      numeric_cols <- intersect(c("estimate", "std.error", "statistic", "p.value", "conf.low", "conf.high", "n_obs", "n_event"), names(header))
      header[numeric_cols] <- NA_real_
      header$term <- NA_character_
      header$label <- header$var_label
      header$reference_row <- NA
      header$header_row <- TRUE
      rows$header_row <- FALSE
      pieces[[v]] <- rbind(header, rows)
    } else {
      pieces[[v]] <- rows
    }
  }
  intercepts <- tidy[is.na(tidy$variable), , drop = FALSE]
  out <- do.call(rbind, c(list(intercepts), unname(pieces)))
  rownames(out) <- NULL
  out
}

# gtsummary's coefficients_type / coefficients_label for the model families
# ltsummary knows; anything else is a plain "Beta".
coefficients_type <- function(x) {
  if (inherits(x, "coxph")) {
    return("prop_hazard")
  }
  if (inherits(x, "glm")) {
    fam <- x$family$family
    link <- x$family$link
    if (fam %in% c("binomial", "quasibinomial") && link == "logit") return("logistic")
    if (fam %in% c("binomial", "quasibinomial") && link == "log") return("relative_risk")
    if (fam %in% c("binomial", "quasibinomial") && link == "cloglog") return("prop_hazard")
    if (fam %in% c("poisson", "quasipoisson") && link == "log") return("poisson")
  }
  "generic"
}

coefficients_label <- function(type, exponentiate) {
  base <- switch(type, logistic = "OR", poisson = "IRR", relative_risk = "RR", prop_hazard = "HR", "Beta")
  if (base == "Beta") {
    return(if (exponentiate) "exp(Beta)" else "Beta")
  }
  if (exponentiate) base else paste0("log(", base, ")")
}

# Events for binomial/poisson glm and coxph models; NULL otherwise.
model_events <- function(x, design) {
  y <- stats::model.response(design$frame)
  w <- design$weights
  if (inherits(x, "coxph")) {
    status <- y[, ncol(y)]
    return(list(N_event = sum(status * w), status = status))
  }
  if (inherits(x, "glm") && coefficients_type(x) %in% c("logistic", "poisson")) {
    if (is.factor(y)) y <- as.integer(y != levels(y)[1])
    if (is.matrix(y)) y <- y[, 1]
    return(list(N_event = sum(y * w), status = y))
  }
  NULL
}
