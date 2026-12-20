# chlorpromazineR package
# See README.md

#' Calculates chlorpromazine-equivalent doses
#' 
#' Given a data.frame containing doses of antipsychotics to_cpz() converts the
#' doses into the equivalent chlorpromazine (CPZ) doses, using the conversion
#' factors specified in the key.
#'
#' The default key is gardner2010 which has data for both oral and long-acting
#' antipsychotic medications. See help(gardner2010) for the source reference.
#'
#' Antipsychotic names are matched to the key regardless of case. If a name is
#' not in the key exactly, common alternative spellings are also tried (e.g.
#' flupentixol/flupenthixol, tiotixene/thiothixene, periciazine/pericyazine).
#'
#' If the key has a "sai_warning" attribute, as gardner2010_withsai does, it is
#' given as a warning whenever SAI doses are converted.
#'
#' Oral and SAI doses are converted as they are, as daily doses, so doses of
#' drugs not taken daily must first be converted to a daily dose. For example,
#' oral penfluridol is taken once a week, so its weekly dose must be divided by
#' 7 (see help(leucht2016)).
#'
#' LAI doses are divided by the injection interval in days (from the q_label
#' column) to give a daily dose, except for key entries listed in the key's
#' "lai_divisor" attribute, whose doses are divided by the fixed number given
#' there instead, whatever the injection interval. In leucht2020, paliperidone
#' palmitate once monthly doses are divided by 12.5 (see help(leucht2020)).
#' With q_label = 1, no division is done for any LAI dose, so those doses must
#' already have been divided (by 12.5 for paliperidone palmitate once monthly
#' with leucht2020).
#'
#' Unless route is "mixed", every dose is treated as that route (by default
#' "oral"), and no route column is read. If the data includes injectable doses,
#' use route = "mixed" with route_label (or route = "sai" or "lai" if all doses
#' are of that route). With keys that use the same generic names for every
#' route, such as leucht2016, leucht2020 and keys made with trim_key(), an
#' injectable dose converted with route = "oral" is matched to the oral entry
#' and gives a wrong result without an error (e.g. risperidone LAI 25 mg every
#' 2 weeks would be converted as 25 mg/day of oral risperidone). With
#' gardner2010, whose SAI and LAI names include the formulation (e.g.
#' "haloperidol decanoate"), such doses usually give an error instead.
#'
#' Injection intervals must be positive numbers of days: other values give an
#' error. A missing interval gives an NA result with a warning, and an interval
#' under 7 days gives a warning, since it is likely to be in weeks or months
#' rather than days.
#' 
#' @export
#' @param input_data data.frame with antipsychotic name and dose data
#' @param ap_label column in x that stores antipsychotic name
#' @param dose_label column in x that stores dose (numeric; negative or
#' infinite doses give an error, and missing doses give NA results)
#' @param route options include "oral", "sai", "lai" or "mixed". All
#' doses are treated as this route unless it is "mixed", so data with
#' more than one route must use "mixed" (see Details)
#' @param key source of the conversion factors--defaults to Gardner et al. 2010
#' @param eq_label the name of the column to be created, to save the 
#' calculated CPZ-equivalent dose 
#' @param factor_label the name of the column to be created to store the
#' conversion factors
#' @param route_label if "mixed" route is specified, provide the column that
#' stores the route information
#' @param q_label if long-acting injectable doses are included, provide the 
#' column that stores the injection frequency (days), or only if the doses have
#' already been divided, set q_label = 1. See Details for LAI entries with a
#' fixed divisor.
#' @return data.frame with new variables storing conversion factor and 
#' CPZ-equivalent doses
#' @family conversion functions
#' @examples
#' participant_ID <- c("P01", "P02", "P03", "P04")
#' age <- c(42, 29, 30, 60)
#' antipsychotic <- c("olanzapine", "olanzapine", "quetiapine", "ziprasidone")
#' dose <- c(10, 12.5, 300, 60)
#' example_oral <- data.frame(participant_ID, age, antipsychotic, dose, 
#'                            stringsAsFactors = FALSE)
#' to_cpz(example_oral, ap_label = "antipsychotic", dose_label = "dose", 
#'        route = "oral")
to_cpz <- function(input_data, ap_label, dose_label, route="oral",
                   key=chlorpromazineR::gardner2010, eq_label="cpz_eq", 
                   factor_label="cpz_conv_factor", route_label=NULL,
                   q_label=NULL) {
  
  x <- as_plain_df(input_data)
  
  check_params(x, ap_label, dose_label, route, eq_label, factor_label,
               route_label, q_label)
  check_key(key)
  
  if (route == "mixed") {
    x[, route_label] <- tolower(x[, route_label])
    bad <- bad_route_rows(x[, route_label])
    if (length(bad) > 0) {
      stop("The route_label column must only contain \"oral\", \"sai\" or ",
           "\"lai\" (in any case), with no missing values. Not valid in ",
           "row(s): ", show_rows(bad))
    }
  }
  
  if (check_ap(x, key = key, ap_label = ap_label, route = route,
               route_label = route_label) != 0) {
    stop("Data contains antipsychotics not in the key")
  }
  
  check_output_labels(x, new_labels = c(factor_label, eq_label),
                      input_labels = c(ap_label, dose_label, route_label,
                                       q_label))
  x[[factor_label]] <- rep(NA_real_, nrow(x))
  x[[eq_label]] <- rep(NA_real_, nrow(x))
    
  x[,ap_label] <- tolower(x[,ap_label])
  
  if (route %in% c("oral", "sai", "lai")) {
    x[, factor_label] <- key_factors(x[, ap_label], key[[route]])
    x[, eq_label] <- apply(x[, c(dose_label, factor_label)], 1, prod)

    if (route == "lai") {
      if (is.null(q_label)) {
        stop("q_label must be given: the column with the LAI injection ",
             "frequency (days), or 1 if LAI doses are already divided by it.")
      }
      if (q_label != 1) {
        check_q_column(x, q_label)
        x[, eq_label] <- x[, eq_label] /
          lai_divisor(x[, ap_label], key, x[, q_label], seq_len(nrow(x)))
      }
    }
                                                                   
  }

  if (route == "mixed") {
        
    if (is.null(q_label)) {
      stop("q_label must be given: the column with the LAI injection ",
           "frequency (days), or 1 if LAI doses are already divided by it.")
    }
    # q_label = 1 means LAI doses are already divided by injection frequency;
    # otherwise it names the frequency column, which is only used for LAI rows
    divide_by_q <- q_label != 1
    lai <- x[, route_label] == "lai"

    if (divide_by_q) {
      check_q_column(x, q_label, numeric = any(lai))
    }

    x <- convert_by_route(x=x, key=key, ap_label=ap_label,
                          dose_label=dose_label, route_label=route_label,
                          factor_label=factor_label, eq_label=eq_label)

    if (divide_by_q && any(lai)) {
      x[lai, eq_label] <- x[lai, eq_label] /
        lai_divisor(x[lai, ap_label], key, x[lai, q_label], which(lai))
    }
  }
  
  # Keys whose SAI factors rest on an assumption (e.g. gardner2010_withsai)
  # carry a "sai_warning" attribute, shown whenever SAI doses are converted.
  has_sai <- (route == "sai" && nrow(x) > 0) ||
    (route == "mixed" && any(x[, route_label] == "sai"))
  if (has_sai && !is.null(attr(key, "sai_warning"))) {
    warning(attr(key, "sai_warning"), call. = FALSE)
  }
    
  return(restore_class(x, input_data))
}

#' @noRd
convert_by_route <- function(x, key, ap_label, dose_label, route_label, 
                             factor_label, eq_label) {

  for (r in c("oral", "sai", "lai")) {
    k <- key[[r]]
    x[x[, route_label] == r, ][, factor_label] <-
                           key_factors(x[x[, route_label] == r,][, ap_label], k)
    
    x[x[,route_label] == r, ][, eq_label] <-
         apply(x[x[, route_label] == r,][,c(dose_label, factor_label)], 1, prod)

  }
  
  return(x)
}


#' Checks whether antipsychotic names are in the key
#' 
#' Provided a data.frame, x, this checks that the antipsychotic names stored in
#' the x's variable ap_label are present in the key.
#' 
#' @export
#' @param input_data data.frame with antipsychotic name and dose data
#' @param key source of the conversion factors--defaults to Gardner et al. 2010
#' @param ap_label column in x that stores antipsychotic name
#' @param route options include "oral", "sai", "lai" or "mixed"
#' @param route_label if "mixed" route is specified, provide the column that
#' stores the route information
#' @return number of antipsychotic names in x[,ap_label] that don't match key
#' (with route = "mixed", including rows whose route is not "oral", "sai" or
#' "lai", which are listed in a message)
#' @family checking functions
#' @examples
#' participant_ID <- c("P01", "P02", "P03", "P04")
#' age <- c(42, 29, 30, 60) # not used in calculation, just shows other data
#'                          # can exist in the data.frame
#' antipsychotic <- c("olanzapine", "olanzapine", "quetiapine", "ziprasidone")
#' dose <- c(10, 12.5, 300, 60)
#' example_oral <- data.frame(participant_ID, age, antipsychotic, dose, 
#'                            stringsAsFactors = FALSE)
#' check_ap(example_oral, ap_label = "antipsychotic", route = "oral", 
#'          key = gardner2010)
check_ap <- function(input_data, key=chlorpromazineR::gardner2010, ap_label,
                     route, route_label) {
  
  x <- as_plain_df(input_data)
  check_key(key)
  bad_route <- integer(0)
  
  if (route %in% c("oral", "sai", "lai")) {
      notfound <- !in_key(tolower(x[, ap_label]), key[[route]])
      bad <- paste0(x[, ap_label][notfound], " (", route, ")\n")
  } else if (route == "mixed") {
      ap <- x[, ap_label]
      routes <- tolower(x[, route_label])
      
      bad <- NULL
      notfound <- NULL
      # rows with another route cannot be looked up in the key
      bad_route <- bad_route_rows(routes)
      if (length(bad_route) > 0) {
        message("The following rows have a route other than \"oral\", ",
                "\"sai\" or \"lai\": ", show_rows(bad_route))
        notfound <- rep(TRUE, length(bad_route))
      }
      for (r in c("oral", "sai", "lai")) {
        ap_r <- ap[routes %in% r]
        notfound_r <- !in_key(tolower(ap_r), key[[r]])
        notfound <- c(notfound, notfound_r)
        if (any(notfound_r)) {
          bad <- c(bad, paste0(ap_r[notfound_r], " (", r, ")\n"))
        }
      }
  } else {
    stop("route must be 1 of \"oral\", \"sai\", \"lai\", or \"mixed\"")
  }
    
  if (sum(notfound) > length(bad_route)) {
      message("The following antipsychotics were not found in the key:")
      message(bad)
  }
    
  return(sum(notfound))
}

#' Calculates equivalent doses
#'
#' As in to_cpz(), to_ap() converts doses of antipsychotics into equivalent
#' doses to a reference antipsychotic. Whereas in to_cpz() the reference
#' antipsychotic is chlorpromazine (CPZ), to_ap() converts to equivalents of an
#' arbitrary antipsychotic specified as a string to convert_to_ap. Conversion
#' factors are specified in the key.
#'
#' As in to_cpz(), every dose is treated as the given route unless route is
#' "mixed", so data that includes injectable doses must use route = "mixed"
#' (see Details of to_cpz()).
#'
#' When the reference antipsychotic is a long-acting injectable
#' (convert_to_route = "lai"), the equivalent doses are in mg per day of the
#' LAI, like the LAI doses that to_cpz() converts after dividing them by the
#' injection interval. To get the equivalent dose per injection, multiply by
#' the injection interval in days, or by the reference entry's fixed divisor if
#' the key has one (12.5 for paliperidone palmitate once monthly in
#' leucht2020; see to_cpz()). For example, 20 mg/day of oral olanzapine
#' converts to 5.36 mg/day of haloperidol decanoate with gardner2010, which is
#' 150 mg every 28 days.
#'
#' @export
#' @param input_data data.frame with antipsychotic name and dose data
#' @param convert_to_ap name of desired reference antipsychotic
#' @param convert_to_route the route of the desired reference antipsychotic
#' ("oral", "sai" or "lai"; for "lai" the result is in mg per day, see Details)
#' @param ap_label column in x that stores antipsychotic name
#' @param dose_label column in x that stores dose (numeric; negative or
#' infinite doses give an error, and missing doses give NA results)
#' @param route options include "oral", "sai", "lai" or "mixed". All
#' doses are treated as this route unless it is "mixed", so data with
#' more than one route must use "mixed" (see Details)
#' @param key source of the conversion factors--defaults to Gardner et al. 2010
#' @param cpz_eq_label the name of the column to be created, to save the
#' calculated CPZ-equivalent dose
#' @param ref_eq_label the name of the column to be created to save the doses in
#' terms of the specified reference antipsychotic (in convert_to_ap)
#' @param factor_label the name of the column to be created to store the
#' conversion factors
#' @param route_label if "mixed" route is specified, provide the column that
#' stores the route information
#' @param q_label if long-acting injectable doses are included, provide the
#' column that stores the injection frequency (days), or only if the doses have
#' already been divided, set q_label = 1. As in to_cpz(), LAI entries with a
#' fixed divisor (see Details of to_cpz()) are divided by it instead.
#' @return data.frame with new variables storing conversion factor and
#' CPZ-equivalent doses
#' @family conversion functions
#' @examples
#' participant_ID <- c("P01", "P02", "P03", "P04")
#' age <- c(42, 29, 30, 60) # not used in calculation, just shows other data
#'                          # can exist in the data.frame
#' antipsychotic <- c("olanzapine", "olanzapine", "quetiapine", "ziprasidone")
#' dose <- c(10, 12.5, 300, 60)
#' example_oral <- data.frame(participant_ID, age, antipsychotic, dose,
#'                            stringsAsFactors = FALSE)
#' to_ap(example_oral, convert_to_ap="olanzapine", convert_to_route="oral",
#'       ap_label = "antipsychotic", dose_label = "dose", route = "oral")
to_ap <- function(input_data, convert_to_ap="olanzapine",
                  convert_to_route="oral", ap_label, dose_label, route="oral",
                  key=chlorpromazineR::gardner2010, cpz_eq_label="cpz_eq",
                  ref_eq_label="ap_eq", factor_label="cpz_conv_factor",
                  route_label=NULL, q_label=NULL) {
  
  x <- as_plain_df(input_data)
  
  check_params(x, ap_label, dose_label, route, eq_label=cpz_eq_label,
               factor_label, route_label, q_label)
  check_key(key)
  check_output_labels(x, new_labels = ref_eq_label,
                      input_labels = c(ap_label, dose_label, route_label,
                                       q_label, cpz_eq_label, factor_label))
  
  convert_to_ap <- tolower(convert_to_ap)
  
  if (!in_key(convert_to_ap, key[[convert_to_route]])) {
    stop("The specified convert_to antipsychotic/route is not in the key")
  }

  out <- to_cpz(input_data = x, ap_label = ap_label,
                dose_label = dose_label, route = route, key = key,
                eq_label = cpz_eq_label, factor_label = factor_label,
                route_label = route_label, q_label = q_label)
                
  out[, ref_eq_label] <- out[, cpz_eq_label] /
                              key_factors(convert_to_ap, key[[convert_to_route]])
  
  return(restore_class(out, input_data))
}

#' @noRd
check_params <- function(x, ap_label, dose_label, route, eq_label,
                         factor_label, route_label, q_label) {
  if (!(is.data.frame(x))) stop("x must be a data.frame.")
  
  if (!is_column(ap_label, x)) {
    stop("ap_label must be the name of the column in x with the antipsychotic ",
         "names.")
  }
  
  if (!is_column(dose_label, x)) {
    stop("dose_label must be the name of the column in x with the doses.")
  }
  
  if (!is.numeric(x[, dose_label])) {
    stop("The dose_label column must be numeric.")
  }

  # missing doses are allowed (their results are NA)
  dose <- x[, dose_label]
  bad_dose <- which(!is.na(dose) & (dose < 0 | !is.finite(dose)))
  if (length(bad_dose) > 0) {
    stop("Doses must not be negative or infinite. Not valid in row(s): ",
         show_rows(bad_dose))
  }
  
  if ((length(route) != 1) | !(route %in% c("oral", "sai", "lai", "mixed"))) {
    stop("route must be 1 of \"oral\", \"sai\", \"lai\", or \"mixed\"")
  }
  
  if (route == "mixed") {
    if (!is_column(route_label, x)) {
      stop("For route = \"mixed\", route_label must be the name of the ",
           "column in x with each dose's route (oral, sai or lai).")
    }
  } else {
    if (!(is.null(route_label))) {
      stop("route_label should be null if route is not mixed.")
    }
  }

  if (!(is.character(eq_label))) {
    stop("eq_label/cpz_eq_label must be a character string.")
  }
  
  if (!(is.character(factor_label))) {
    stop("factor_label must be a character string.")
  }
}

# Columns that to_cpz()/to_ap() create must not replace the input columns
# they read; other existing columns with the same names are overwritten with a
# warning (e.g. when converting data that has already been converted).
#' @noRd
check_output_labels <- function(x, new_labels, input_labels) {
  if (anyDuplicated(new_labels) || any(new_labels %in% input_labels)) {
    stop("eq_label, factor_label and ref_eq_label must differ from each other ",
         "and from ap_label, dose_label, route_label and q_label.")
  }
  existing <- new_labels[new_labels %in% names(x)]
  if (length(existing) > 0) {
    warning("Overwriting existing column(s) in x: ",
            paste(existing, collapse = ", "))
  }
}

# Work on a plain data.frame, so that x[, col] gives a vector even when the
# input is a tibble (or another data.frame subclass); anything that is not a
# data.frame is left as it is, for check_params() to reject.
#' @noRd
as_plain_df <- function(x) {
  if (is.data.frame(x)) as.data.frame(x, stringsAsFactors = FALSE) else x
}

# Return the result as a tibble if the input was one.
#' @noRd
restore_class <- function(out, input_data) {
  if (inherits(input_data, "tbl_df") && requireNamespace("tibble",
                                                         quietly = TRUE)) {
    out <- tibble::as_tibble(out)
  }
  out
}

# TRUE if label is a single string naming a column of x.
#' @noRd
is_column <- function(label, x) {
  is.character(label) && length(label) == 1 && label %in% names(x)
}

# Check the q_label column (LAI injection frequency in days).
#' @noRd
check_q_column <- function(x, q_label, numeric = TRUE) {
  if (!is_column(q_label, x)) {
    stop("q_label must be the name of the column in x with the LAI injection ",
         "frequency (days), or 1 if LAI doses are already divided by it.")
  }
  # (an all-missing column is allowed: LAI doses with a fixed divisor, see
  # lai_divisor(), need no interval)
  if (numeric && !is.numeric(x[, q_label]) && !all(is.na(x[, q_label]))) {
    stop("The q_label column must be numeric (LAI injection frequency in ",
         "days).")
  }
}

# Divisor giving the daily dose for each LAI dose: the injection interval q,
# except for key entries with a fixed divisor in the key's "lai_divisor"
# attribute (a named list, e.g. 12.5 for paliperidone palmitate once monthly in
# leucht2020), which is used whatever the interval.
#' @noRd
# rows: the row numbers of these doses in the data, for messages.
lai_divisor <- function(ap, key, q, rows) {
  fixed <- attr(key, "lai_divisor")
  q <- as.numeric(q)
  i <- rep(NA_integer_, length(q))
  if (length(fixed) > 0 && length(ap) > 0) {
    i <- match(names(key$lai)[match_key(ap, key$lai)], names(fixed))
  }
  interval <- is.na(i)
  check_intervals(q[interval], rows[interval])
  q[!interval] <- unlist(fixed, use.names = FALSE)[i[!interval]]
  q
}

# Check the injection intervals (days) that LAI doses are divided by: an error
# for values that cannot be intervals, and warnings for missing values (whose
# results are NA, as for missing doses) and for values under 7 days, which are
# likely to be in weeks or months rather than days (the shortest interval in
# the included keys is 7 days, for fluspirilene).
#' @noRd
check_intervals <- function(q, rows) {
  bad <- !is.na(q) & (!is.finite(q) | q <= 0)
  if (any(bad)) {
    stop("The q_label column must give the LAI injection interval as a ",
         "positive number of days. Not valid in row(s): ", show_rows(rows[bad]),
         call. = FALSE)
  }
  missing <- is.na(q)
  if (any(missing)) {
    warning("The LAI injection interval (q_label column) is missing in ",
            "row(s) ", show_rows(rows[missing]), ", so their results are NA.",
            call. = FALSE)
  }
  short <- !missing & q < 7
  if (any(short)) {
    warning("LAI injection intervals under 7 days in row(s) ",
            show_rows(rows[short]), ": the q_label column should give the ",
            "interval in days (e.g. 28 for every 4 weeks), not weeks or ",
            "months.", call. = FALSE)
  }
}

# Row numbers whose route is not "oral", "sai" or "lai" (routes lowercased).
#' @noRd
bad_route_rows <- function(routes) {
  which(!(routes %in% c("oral", "sai", "lai")))
}

# Row numbers for messages: at most 10, then "...".
#' @noRd
show_rows <- function(r) {
  paste0(paste(utils::head(r, 10), collapse = ", "),
         if (length(r) > 10) ", ..." else "")
}

# Alternative spellings of antipsychotic names (lowercase). Each element is a
# group of spellings of the same compound; the first is the one used when
# comparing names. They are only used as a fallback when a name has no exact
# match in the key, so exact matches always take precedence.
#' @noRd
ap_spellings <- list(
  c("chlorprothixene", "clorprothixene"),
  c("clopenthixol", "clopentixol"),
  c("flupenthixol", "flupentixol"),
  c("zuclopenthixol", "zuclopentixol"),
  c("thiothixene", "tiotixene"),
  c("pericyazine", "periciazine"),
  c("pipotiazine", "pipothiazine")
)

# Replace each word of the names with its standard spelling from ap_spellings.
#' @noRd
standard_spelling <- function(ap) {
  variants <- unlist(ap_spellings)
  standard <- rep(vapply(ap_spellings, `[`, "", 1), lengths(ap_spellings))
  out <- vapply(strsplit(as.character(ap), " ", fixed = TRUE), function(w) {
    i <- match(w, variants)
    w[!is.na(i)] <- standard[i[!is.na(i)]]
    paste(w, collapse = " ")
  }, "")
  out[is.na(ap)] <- NA
  out
}

# Position of each antipsychotic name in the key list k (NA if not found):
# exact match first, then match allowing for alternative spellings.
#' @noRd
match_key <- function(ap, k) {
  ap <- as.character(ap)
  i <- match(ap, names(k))
  missing <- is.na(i) & !is.na(ap)
  if (any(missing) && length(k) > 0) {
    i[missing] <- match(standard_spelling(ap[missing]),
                        standard_spelling(names(k)))
  }
  i
}

#' @noRd
in_key <- function(ap, k) {
  !is.na(match_key(ap, k))
}

# Conversion factors from key list k for each antipsychotic name.
#' @noRd
key_factors <- function(ap, k) {
  as.numeric(unlist(k, use.names = FALSE))[match_key(ap, k)]
}
