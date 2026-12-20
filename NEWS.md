# chlorpromazineR 0.1.2

This is the first CRAN release of the package. The package has just passed peer-review through rOpenSci. It is published in a fully functional state.

# chlorpromazineR 0.1.3

## Major changes

Added new vignette with examples from each of the keys (references).

## Minor changes

Added additional tests and code cleanup.

# chlorpromazineR 0.2.0

## Major changes

Added new key: leucht2020 (<https://doi.org/10.1176/appi.ajp.2019.19010034>)

### Minor changes

Added additional tests to compare results to spreadsheet by Leucht et al. with similar purpose.

# chlorpromazineR 0.2.0.9000 (development version)

## Bug fixes

`to_ap()` now matches `convert_to_ap` regardless of case (e.g. "Olanzapine").

With `route = "mixed"`, `to_cpz()`, `to_ap()` and `check_ap()` now accept route values in any case (e.g. "Oral", "SAI", "LAI"). As with antipsychotic names, the route column in the returned data is lowercased.

With `route = "mixed"`, `to_cpz()` and `to_ap()` no longer fail when the route column is named something other than "route" (the LAI frequency adjustment used a hard-coded `route` column instead of `route_label`).

The `woods2003` key misspelled chlorpromazine as "chlopromazine", so chlorpromazine doses could not be converted with it. The name is now "chlorpromazine".

The `gardner2010` and `gardner2010_withsai` keys misspelled chlorprothixene as "clorprothixene". The name is now "chlorprothixene"; the old spelling is still accepted (see below).

With `route = "mixed"`, `q_label = 1` (doses already divided by injection frequency) no longer fails with "q_label column must be numeric" when the first column of the data is not numeric; the first column was being checked instead. A frequency column that is all `NA` is also accepted when there are no LAI rows.

Running `to_cpz()` or `to_ap()` on data that already has the output columns (e.g. data that was already converted) no longer adds duplicate `cpz_eq`/`cpz_conv_factor` columns, one set of which was left as `NA`. The existing columns are now replaced, with a warning. Output column names that match an input column (e.g. `eq_label = "dose"`) are now an error.

Clearer error messages: a missing or invalid `route_label` for `route = "mixed"`, `ap_label` or `dose_label` that is not a column name, a non-numeric dose column, and a missing or invalid `q_label` for LAIs now each give an error that says what is needed, instead of an internal R error. Messages no longer contain stray line breaks and indentation.

## New features

Antipsychotic names that are not in the key exactly are now also matched using common alternative spellings: chlorprothixene/clorprothixene, clopenthixol/clopentixol, flupenthixol/flupentixol, zuclopenthixol/zuclopentixol, thiothixene/tiotixene, pericyazine/periciazine and pipotiazine/pipothiazine. This applies to `to_cpz()`, `to_ap()` and `check_ap()`, including multi-word names such as "flupentixol decanoate". Exact matches always take precedence.
