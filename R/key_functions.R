# chlorpromazineR package
# See README.md

#' Check whether a conversion key is the expected format
#' 
#' chlorpromazineR uses conversion factors stored in a named list of 3 named
#' lists. This verifies that the key is in a usable format, which can be helpful
#' when creating custom keys or modifying included keys.
#'
#' Each entry of the 3 lists must be a single positive number, named after
#' its antipsychotic. A name may appear more than once in a list (e.g. after
#' trim_key()) only if its conversion factors are the same.
#'
#' A key may also have a "lai_divisor" attribute: a list of positive numbers
#' named after entries in its lai list, whose doses to_cpz() divides by that
#' number instead of the injection interval (see help(leucht2020)).
#' 
#' @export
#' @param key the key to check
#' @return TRUE if the key is valid, otherwise a error is thrown.
#' @family key functions
#' @examples check_key(gardner2010)
check_key <- function(key) {
 
  if (!(is.list(key))) stop("Key is not a list.")
  if (length(key) != 3) stop("Key is not 3 lists.")
  
  if (!identical(names(key), c("oral", "sai", "lai"))) {
    stop("Key list names should be oral, sai and lai")  
  } 
  
  if (!all(unlist(lapply(key, is.list)))) {
    stop("Each element of key should be a list")
  }
  
  # a key may have empty route lists (e.g. no SAI data), or even be all empty
  values <- unlist(key)
  if (!is.null(values) && !is.numeric(values)) {
    stop("Each key list should have numeric data.")
  }

  # Each entry must be one conversion factor named after its antipsychotic:
  # factors are looked up by position (see key_factors()), so an entry of
  # another length would shift the factors of the entries after it.
  for (r in names(key)) {
    k <- key[[r]]
    if (length(k) == 0) next
    n <- names(k)
    if (is.null(n) || any(is.na(n) | n == "")) {
      stop("Every entry in the ", r, " list of the key should be named ",
           "after its antipsychotic.")
    }
    ok <- vapply(k, function(v) {
      is.numeric(v) && length(v) == 1 && is.finite(v) && v > 0
    }, logical(1))
    if (!all(ok)) {
      stop("Every entry in the key should be a single positive number (the ",
           "conversion factor). Not valid in the ", r, " list: ",
           paste(n[!ok], collapse = ", "))
    }
    # a name may appear more than once (e.g. after trim_key()) only if its
    # factors agree, since only the first would be used
    dup <- unique(n[duplicated(n)])
    conflict <- dup[vapply(dup, function(d) {
      length(unique(unlist(k[n == d]))) > 1
    }, logical(1))]
    if (length(conflict) > 0) {
      stop("The ", r, " list of the key has different conversion factors ",
           "for the same name: ", paste(conflict, collapse = ", "))
    }
  }

  # optional fixed divisors for LAI doses (see to_cpz())
  divisor <- attr(key, "lai_divisor")
  if (!is.null(divisor)) {
    d <- unlist(divisor)
    if (!is.list(divisor) || length(d) != length(divisor) ||
        !is.numeric(d) || any(!is.finite(d) | d <= 0) ||
        !all(names(divisor) %in% names(key$lai))) {
      stop("The lai_divisor attribute should be a list of positive numbers ",
           "named after entries in the key's lai list.")
    }
  }
  
  return(TRUE)
}

#' Modify the names in a conversion key to only include the first word
#' 
#' For parenteral (sai) and long-acting/depot (lai) antipsychotics, the name 
#' consists of the usual generic name (such as haloperidol) and a second word
#' describing the formulation (e.g. haloperidol decanoate). Since to_cpz() and
#' add_key() require exact matches to work properly, removing the second word
#' may be required, but should be done with care as it can add ambiguity (e.g.
#' fluphenazine enanthate and decanoate).
#' 
#' @export
#' @param key the key to trim
#' @return the key that was trimmed (a named list of 3 named lists)
#' @family key functions
#' @examples trim_key(gardner2010)
trim_key <- function(key) {

  message("The trim_key() function can introduce errors if used in improper ",
          "circumstances. Ensure that the antipsychotic compounds in your data ",
          "and in the intended keys are the same compounds. The trim function ",
          "is for convenience, but would introduce errors in your data if the ",
          "compounds are not equivalent.")
  
  if (!check_key(key)) stop("Input key did not validate.")  

  names(key$oral) <- sub("([A-Za-z]+).*", "\\1", names(key$oral))
  names(key$sai) <- sub("([A-Za-z]+).*", "\\1", names(key$sai))
  names(key$lai) <- sub("([A-Za-z]+).*", "\\1", names(key$lai))
  if (!is.null(attr(key, "lai_divisor"))) {
    names(attr(key, "lai_divisor")) <- sub("([A-Za-z]+).*", "\\1",
                                           names(attr(key, "lai_divisor")))
  }
  
  if (!check_key(key)) stop("Output key did not validate.")

  return(key) 
}

#' Combine 2 keys with base key taking precedence
#' 
#' Use this to combine 2 keys by using the whole "base" key, and adding any
#' antipsychotics from the "added" key that are not in the "base" key.
#' 
#' @export
#' @param base the base key
#' @param added the key from which other antipsychotics are found to add 
#' @param trim TRUE to use trim_key on both the base and added key, needed when
#' one does not use the full names (e.g. leucht2016).
#' @param verbose If TRUE, added antipsychotic names will be shown in a message
#' @return a merged key
#' @family key functions
#' @examples add_key(gardner2010, leucht2016, trim = TRUE)
add_key <- function(base, added, trim, verbose = TRUE) {
 
  if (!check_key(base)) stop("base key did not validate.")
  if (!check_key(added)) stop("added key did not validate.")      

  if (trim) {
    base <- trim_key(base)
    added <- trim_key(added)
  } else {
    # (an empty key has no names, so cannot cause duplicates)
    if (length(unlist(base)) > 0 && length(unlist(added)) > 0 &&
        has_long_name(base) != has_long_name(added)) {
      warning(paste("\nThe 2 keys differ in use of single-word names.",
                     "Consider checking compatability and using trim = TRUE.",
                     "Otherwise there may be duplicates.\n"))
    }
  }
  
  merged <- base
  new <- list()
  respelled <- list()

  for (r in c("oral", "sai", "lai")) {
    # An antipsychotic is already in the base key if the base has it under
    # any spelling (see ap_spellings, e.g. flupenthixol/flupentixol), so that
    # the base key's value is used whichever spelling the data uses.
    n <- names(added[[r]])
    i <- match_key(n, base[[r]])
    new[[r]] <- added[[r]][is.na(i)]
    other <- !is.na(i) & !(n %in% names(base[[r]]))
    respelled[[r]] <- paste0(n[other], " (as ", names(base[[r]])[i[other]],
                             ")")[any(other)]
    merged[[r]] <- c(base[[r]], new[[r]])
  }
  sai_add <- new$sai
  lai_add <- new$lai

  # keep the note about SAI assumptions (see to_cpz()) if SAI entries came from
  # the added key
  if (is.null(attr(merged, "sai_warning")) && length(sai_add) > 0) {
    attr(merged, "sai_warning") <- attr(added, "sai_warning")
  }

  # keep fixed LAI divisors (see to_cpz()) of LAI entries from the added key
  added_divisor <- attr(added, "lai_divisor")
  added_divisor <- added_divisor[names(added_divisor) %in% names(lai_add)]
  if (length(added_divisor) > 0) {
    attr(merged, "lai_divisor") <- c(attr(merged, "lai_divisor"),
                                     added_divisor)
  }
  
  if (!check_key(merged)) stop("Output key did not validate.")   

  if (verbose) {
    msg <- vapply(c("oral", "sai", "lai"), function(r) {
      out <- paste0(length(new[[r]]), " (", toupper(r),
                    ") were added to the base key (",
                    paste(names(new[[r]]), collapse = ", "), ") \n\n")
      if (length(respelled[[r]]) > 0) {
        out <- paste0(out, "Not added (", toupper(r), "), as the base key has ",
                      "them under another spelling: ",
                      paste(respelled[[r]], collapse = ", "), " \n\n")
      }
      out
    }, "")
    message(paste(msg, collapse = ""))
  }

  return(merged)
}


# Function to check whether any of the antpsychotic names in a key have a space,
# i.e. likely are 2 words and would need trimming if combined. Used in add_key()
# returns TRUE if any name has a space
#'@noRd
has_long_name <- function(key) {

  oral <- any(grepl(" ", names(key$oral)))
  sai <- any(grepl(" ", names(key$sai)))
  lai <- any(grepl(" ", names(key$lai)))

  return(any(c(oral, sai, lai)))

}
