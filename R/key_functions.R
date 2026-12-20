# chlorpromazineR package
# See README.md

#' Check whether a conversion key is the expected format
#' 
#' chlorpromazineR uses conversion factors stored in a named list of 3 named
#' lists. This verifies that the key is in a usable format, which can be helpful
#' when creating custom keys or modifying included keys.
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
  
  oral_add <- added$oral[!(names(added$oral) %in% names(base$oral))]
  sai_add <- added$sai[!(names(added$sai) %in% names(base$sai))]
  lai_add <- added$lai[!(names(added$lai) %in% names(base$lai))]

  merged$oral <- c(base$oral, oral_add)
  merged$sai <- c(base$sai, sai_add)
  merged$lai <- c(base$lai, lai_add)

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
    message(paste0(length(oral_add), " (ORAL) were added to the base key (",
                   paste(names(oral_add), collapse=", "), ") \n\n",
                   length(sai_add), " (SAI) were added to the base key (",
                   paste(names(sai_add), collapse=", "), ") \n\n",
                   length(lai_add), " (LAI) were added to the base key (",
                   paste(names(lai_add), collapse=", "), ") \n\n" ))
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
