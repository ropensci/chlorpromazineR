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

# chlorpromazineR 0.3.0

## Breaking changes

`gardner2010_withsai` now gives SAI results in oral chlorpromazine equivalents, like the oral and LAI results and like the SAI results of `leucht2016` and `davis1974`. Previously its SAI results were in SAI chlorpromazine equivalents, so mixed-route data converted with it combined two different units in one column. Gardner et al. did not give an SAI-to-oral conversion, so SAI chlorpromazine is assumed to be 3 times as potent as oral chlorpromazine (Davis 1974): SAI results are 3 times their previous values. Oral and LAI results are unchanged, as is the default `gardner2010` key (which has no SAI data).

`to_cpz()` and `to_ap()` now warn whenever SAI doses are converted with `gardner2010_withsai` (or a key made from it with `trim_key()` or `add_key()`), pointing to `help(gardner2010_withsai)` for the SAI-to-oral assumption. The warning text is stored in the key's `"sai_warning"` attribute, so custom keys can use the same mechanism.

`leucht2020` underestimated paliperidone palmitate once monthly (LAI) doses by a factor of about 2.2 (e.g. 150 mg every 4 weeks gave 254 mg chlorpromazine equivalents instead of 569). The doses were divided by the injection interval, but Leucht et al. 2020 (Table 1, footnote b) and their dose conversion spreadsheet divide them by 12.5 whatever the interval (from Gopal et al. 2010), as their dose equivalence is based on that. The entry is renamed from "paliperidone" to "paliperidone palmitate once monthly", since it applies only to the once-monthly formulation (not to paliperidone palmitate every 3 or 6 months), so code using "paliperidone" for LAI doses with `leucht2020` now gives an error instead of a wrong result. Its doses are divided by 12.5 using a new `"lai_divisor"` key attribute, so its `q_label` value is not used (with `q_label = 1`, doses must already be divided by 12.5). `trim_key()`, `add_key()` and `check_key()` handle the attribute, and custom keys can use it. Doses are in mg of paliperidone (mg eq., e.g. 150 mg, which is 234 mg of paliperidone palmitate). See `help(leucht2020)`.

`to_ap()` no longer requires `convert_to_route = "sai"` when `route = "sai"`, since SAI results are now in oral chlorpromazine equivalents with every included key.

## Bug fixes

`to_ap()` now matches `convert_to_ap` regardless of case (e.g. "Olanzapine").

With `route = "mixed"`, `to_cpz()`, `to_ap()` and `check_ap()` now accept route values in any case (e.g. "Oral", "SAI", "LAI"). As with antipsychotic names, the route column in the returned data is lowercased.

With `route = "mixed"`, `to_cpz()` and `to_ap()` no longer fail when the route column is named something other than "route" (the LAI frequency adjustment used a hard-coded `route` column instead of `route_label`).

`add_key()` now keeps the base key's value for an antipsychotic that the base key has under another spelling (e.g. flupenthixol/flupentixol, thiothixene/tiotixene, pericyazine/periciazine). Previously the added key's spelling was added as a separate entry, so the same drug could get different conversion factors depending on how it was spelled (e.g. with `add_key(gardner2010, leucht2016, trim = TRUE)`, oral thiothixene used Gardner's factor of 20 but tiotixene Leucht's 10). The message from `add_key()` now lists such entries as not added.

`check_key()`, which `to_cpz()`, `to_ap()`, `check_ap()`, `trim_key()` and `add_key()` use, now checks that each entry of a key is a single positive number named after its antipsychotic, and that a name repeated in a list (e.g. after `trim_key()`) has the same factor each time. Previously a custom key with an entry of more than one value was accepted and shifted the conversion factors of the entries after it, giving wrong results without an error; missing, zero, negative or infinite factors, unnamed entries and conflicting duplicates were also accepted.

`to_cpz()` and `to_ap()` now check the LAI injection intervals (`q_label` column) that doses are divided by. Zero, negative or infinite intervals now give an error (previously they gave infinite or negative results), a missing interval gives a warning naming the rows (their results are NA, as before), and intervals under 7 days give a warning, since they are likely to be in weeks or months rather than days (e.g. 4 for every 4 weeks would give results 7 times too high).

With `route = "mixed"`, `check_ap()` now counts and lists the rows whose route is not "oral", "sai" or "lai" (including missing or blank routes). Previously it ignored them and could report that nothing was missing, although `to_cpz()` would then stop. `to_cpz()` and `to_ap()` now name these rows in their error, and check routes before looking up antipsychotics in the key.

`to_cpz()` and `to_ap()` now stop with an error naming the rows when a dose is negative or infinite. Previously these gave negative or infinite equivalent doses. Missing doses still give NA results, and zero doses give zero.

The `woods2003` key misspelled chlorpromazine as "chlopromazine", so chlorpromazine doses could not be converted with it. The name is now "chlorpromazine".

The `gardner2010` and `gardner2010_withsai` keys misspelled chlorprothixene as "clorprothixene". The name is now "chlorprothixene"; the old spelling is still accepted (see below).

With `route = "mixed"`, `q_label = 1` (doses already divided by injection frequency) no longer fails with "q_label column must be numeric" when the first column of the data is not numeric; the first column was being checked instead. A frequency column that is all `NA` is also accepted when there are no LAI rows.

Running `to_cpz()` or `to_ap()` on data that already has the output columns (e.g. data that was already converted) no longer adds duplicate `cpz_eq`/`cpz_conv_factor` columns, one set of which was left as `NA`. The existing columns are now replaced, with a warning. Output column names that match an input column (e.g. `eq_label = "dose"`) are now an error.

Clearer error messages: a missing or invalid `route_label` for `route = "mixed"`, `ap_label` or `dose_label` that is not a column name, a non-numeric dose column, and a missing or invalid `q_label` for LAIs now each give an error that says what is needed, instead of an internal R error. Messages no longer contain stray line breaks and indentation.

`check_key()` now accepts a key whose route lists are all empty (previously "Each key list should have numeric data"), and rejects a key whose route lists are not named `oral`, `sai` and `lai` (an unnamed list of 3 lists was previously accepted). `add_key()` no longer warns about single-word names when one of the keys is empty.

The `leucht2016` and `leucht2020` keys now use exact values instead of values rounded to 2 decimal places, which changed results by up to about 1.5% (e.g. fluspirilene LAI with `leucht2016`, risperidone LAI with `leucht2020`). `leucht2016` factors are now calculated as 300 / DDD from a new DDD column in `leucht2016.csv`. `leucht2020` uses the unrounded values from the Leucht et al. dose conversion spreadsheet (except amisulpride, which is not in it and is calculated from the 95% effective doses in the paper). The malformed brexpiprazole row in `leucht2020.csv` is also fixed.

`to_cpz()`, `to_ap()` and `check_ap()` now work with tibbles (e.g. data read with `readr` or `readxl`), and return a tibble when given one. Previously they failed with misleading errors (e.g. "The dose_label column must be numeric"), because selecting a column of a tibble with `x[, col]` returns a tibble rather than a vector.

## Documentation

`help(gardner2010)` and `help(gardner2010_withsai)` now note that levomepromazine and methotrimeprazine, two names for the same drug, have different conversion factors (oral medians of 400 and 300 mg), as Gardner et al. reported them separately. The values are unchanged, but results depend on which name the data uses.

`help(leucht2016)` and `help(to_cpz)` now note that oral and SAI doses are converted as daily doses, so weekly oral penfluridol doses must be divided by 7 first (its `leucht2016` factor is from a daily DDD of 6 mg). Entered as weekly doses, they gave results 7 times too high.

## New features

New key `mcadam2023`: dose equivalents from the Second International Consensus Study of Antipsychotic Dosing (ICSAD-2), McAdam et al. 2023 (<https://doi.org/10.1177/02698811231205688>), the update of Gardner et al. 2010. It has 15 oral drugs (including asenapine, brexpiprazole, cariprazine, iloperidone, lumateperone, lurasidone and pimavanserin) and 8 long-acting injectable formulations (including aripiprazole lauroxil and monohydrate, olanzapine pamoate, and paliperidone palmitate once monthly and every 3 months), converted to chlorpromazine equivalents with 20 mg olanzapine = 600 mg chlorpromazine, as in the paper. Combine it with `gardner2010` using `add_key(base = mcadam2023, added = gardner2010, trim = FALSE)`. See `help(mcadam2023)`.

New key `yu2023`: oral antipsychotic dose equivalents for acute bipolar mania from Yu et al. 2023 (<https://doi.org/10.1136/bmjment-2022-300546>), Table 1 (weighted mean analyses), converted to chlorpromazine equivalents assuming chlorpromazine = olanzapine * 30, as for `leucht2020`. See `help(yu2023)`.

Antipsychotic names that are not in the key exactly are now also matched using common alternative spellings: chlorprothixene/clorprothixene, clopenthixol/clopentixol, flupenthixol/flupentixol, zuclopenthixol/zuclopentixol, thiothixene/tiotixene, pericyazine/periciazine and pipotiazine/pipothiazine. This applies to `to_cpz()`, `to_ap()` and `check_ap()`, including multi-word names such as "flupentixol decanoate". Exact matches always take precedence.

# chlorpromazineR 0.3.0.9000 (development version)
