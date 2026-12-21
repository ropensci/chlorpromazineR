# key_data.R

# KEYS

#' Chlorpromazine equivalent key from Gardner et al. 2010 data
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "gardner2010.csv", package="chlorpromazineR").
#'
#' The SAI data is not included in this key, because the original study gave
#' SAI doses equivalent to SAI chlorpromazine, and did not specify a conversion
#' factor from SAI to oral chlorpromazine. The alternative key
#' gardner2010_withsai includes the SAI data, converted to oral chlorpromazine
#' equivalents using the ratio from Davis 1974 (see help(gardner2010_withsai)).
#'
#' Levomepromazine and methotrimeprazine are two names for the same drug, but
#' Gardner et al. listed them separately and reported different oral medians:
#' 400 mg for levomepromazine (22 respondents) and 300 mg for methotrimeprazine
#' (6 respondents). Both entries are kept as published, so the result depends on
#' which name the data uses: 300 mg/day converts to 450 mg chlorpromazine as
#' levomepromazine and to 600 mg as methotrimeprazine. Use the same name for
#' every dose of this drug, and report which one was used.
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Gardner, D. M., Murphy, A. L., O’Donnell, H., Centorrino, F., &
#' Baldessarini, R. J. (2010). International consensus study of antipsychotic
#' dosing. The American Journal of Psychiatry, 167(6), 686–693.
#' <https://doi.org/10.1176/appi.ajp.2009.09060802>
"gardner2010"

#' Chlorpromazine equivalent key from Gardner et al. 2010 data
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "gardner2010.csv", package="chlorpromazineR").
#'
#' This key is the same as gardner2010 with the addition of SAI data. Gardner et
#' al. gave SAI doses equivalent to 100 mg SAI chlorpromazine, but no conversion
#' from SAI to oral chlorpromazine. So that the SAI results are in the same units
#' as the oral and LAI results (oral chlorpromazine equivalents), SAI
#' chlorpromazine is assumed to be 3 times as potent as oral chlorpromazine, per
#' Davis 1974 <https://doi.org/10.1016/0022-3956(74)90071-5>, as in the
#' davis1974 key: the SAI conversion factor is 300 divided by Gardner's median
#' dose (e.g. 100 mg SAI chlorpromazine is 300 mg oral chlorpromazine). This
#' ratio is an assumption that was not part of the Gardner et al. study, so
#' to_cpz() and to_ap() give a warning pointing to this page whenever SAI doses
#' are converted with this key (or a key made from it with trim_key() or
#' add_key()). The warning text is stored in the key's "sai_warning" attribute.
#'
#' As in gardner2010, levomepromazine and methotrimeprazine (two names for the
#' same drug) have different oral conversion factors, as published (see
#' help(gardner2010)).
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Gardner, D. M., Murphy, A. L., O’Donnell, H., Centorrino, F., &
#' Baldessarini, R. J. (2010). International consensus study of antipsychotic
#' dosing. The American Journal of Psychiatry, 167(6), 686–693.
#' <https://doi.org/10.1176/appi.ajp.2009.09060802>
"gardner2010_withsai"

#' Chlorpromazine equivalent key from Leucht et al. 2016 data
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "leucht2016.csv", package="chlorpromazineR").
#'
#' The conversion factors are calculated from the World Health Organization
#' defined daily doses (DDD column of the file) as 300 / DDD, since the oral
#' chlorpromazine DDD is 300 mg. The CPZ100MGEQ column (dose equivalent to 100
#' mg chlorpromazine, i.e. DDD / 3) is as published in the paper, rounded to 2
#' decimal places, and is not used for the calculation.
#'
#' DDDs are daily doses, so all the factors are for doses per day. Oral
#' penfluridol is taken once a week, but its DDD (6 mg) is per day, and to_cpz()
#' treats every oral dose as a daily dose. Weekly penfluridol doses must
#' therefore be divided by 7 before conversion: 20 mg once a week is 20 / 7 =
#' 2.86 mg/day, or 143 mg/day of chlorpromazine. Entered as 20, it would give
#' 1000 mg/day, 7 times too high.
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Leucht, S., Samara, M., Heres, S., & Davis, J. M. (2016). Dose
#' Equivalents for Antipsychotic Drugs: The DDD Method. Schizophrenia Bulletin,
#' 42(suppl_1), S90–S94. <https://doi.org/10.1093/schbul/sbv167>
"leucht2016"

#' Antipsychotic equivalent key from Leucht et al. 2020 data
#'
#' A list of antipsychotics and their olanzapine-equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "leucht2020.csv", package="chlorpromazineR").
#'
#' This reference does not include chlorpromazine, so the conversion from
#' leucht2016 is implied (i.e. chlorpromazine = olanzapine * 30).
#'
#' The doses equivalent to 1 mg olanzapine (OLZ1mgeq column of the file) are
#' the unrounded values from the antipsychotic dose conversion calculator
#' spreadsheet by Leucht et al. (dose-response meta-analysis column, version of
#' January 2021), available from
#' <https://psychiatrie.mri.tum.de/en/Research-and-teaching/ebmpp/Tools>,
#' except amisulpride, which is not in that column and is calculated from the
#' 95% effective doses in Table 1 of the paper (536.94 / 15.17). They agree
#' with the values in Table 1. The amisulpride and olanzapine values are those
#' for patients with predominant positive symptoms; the paper's separate values
#' for predominant negative symptoms are not included.
#'
#' Long-acting injectable (LAI) doses are divided by the injection interval in
#' days, as in the paper, except for paliperidone palmitate once monthly
#' (Invega Sustenna, Xeplion), for which the paper and the spreadsheet divide
#' the dose by 12.5, whatever the injection interval, following Gopal et al.
#' (2010) <https://doi.org/10.1185/03007990903482772>. to_cpz() and to_ap() do
#' this using the key's "lai_divisor" attribute (so the q_label column is not
#' used for these doses). This entry applies only to the once-monthly
#' formulation, whose doses should be given in mg of paliperidone (mg eq., e.g.
#' 150 mg, which is 234 mg of paliperidone palmitate), as in the trials the
#' paper used. Paliperidone palmitate every 3 or 6 months is not in the key.
#'
#' The other LAI entries are aripiprazole lauroxil (every 4 weeks, dose in mg
#' of aripiprazole lauroxil), olanzapine pamoate (every 2 weeks) and
#' risperidone microspheres (Risperdal Consta, every 2 weeks), as in the
#' trials the paper used.
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Leucht, S., Crippa, A., Siafis, S., Patel, M., Orsini, N. & Davis,
#' J. M. (2020). Dose-Response Meta-Analysis of Antipsychotic Drugs for Acute
#' Schizophrenia. American Journal of Psychiatry, 177(4).
#' <https://doi.org/10.1176/appi.ajp.2019.19010034>
"leucht2020"

#' Antipsychotic equivalent key from Yu et al. 2023 data (acute mania)
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses for acute
#' bipolar mania, generated from the following file included with the package:
#' system.file("extdata", "yu2023.csv", package="chlorpromazineR").
#'
#' The doses equivalent to 1 mg/day olanzapine (OLZ1mgeq column of the file)
#' are from Table 1 of the paper (weighted mean analyses, acute mania): the
#' sample-size weighted mean dose of each drug in blinded, flexible-dose
#' randomised trials in acute bipolar mania (mostly at week 3), divided by that
#' of olanzapine (14.90 mg/day). The paliperidone value is 0.60, as in Table 1
#' and the abstract (the text gives 0.61). Only oral doses are included.
#'
#' The paper found that these equivalents differ from those for schizophrenia,
#' so this key is meant for acute mania, and should not be used for
#' schizophrenia or for maintenance treatment.
#'
#' Other limits of the source data, from the paper:
#' \itemize{
#'   \item The trials were of antipsychotic monotherapy, so the equivalents do
#'   not apply to an antipsychotic combined with a mood stabiliser such as
#'   lithium or valproate.
#'   \item Dose-response is not linear, and the weighted mean olanzapine dose
#'   was 14.90 mg/day, so conversions are most applicable near that dose.
#'   \item The certainty of evidence was rated moderate, except for
#'   haloperidol and brexpiprazole (low). Paliperidone is from a single trial,
#'   and brexpiprazole from 2.
#'   \item Participants were adults with bipolar I disorder in an acute manic
#'   or mixed episode. Trials in children, adolescents, older adults and
#'   treatment-resistant patients were excluded.
#' }
#'
#' This reference does not include chlorpromazine, so, as for leucht2020, the
#' conversion is assumed to be chlorpromazine = olanzapine * 30 (the ratio of
#' the oral DDDs in leucht2016, 300 / 10, which is also the ratio in
#' gardner2010, 600 / 20). This ratio comes from data on schizophrenia and is
#' not part of the Yu et al. study. To avoid it, convert to olanzapine
#' equivalents with to_ap(convert_to_ap = "olanzapine"), which gives the
#' paper's values directly.
#'
#' The values are not adjusted for efficacy. The paper also gives
#' efficacy-adjusted equivalents for risperidone (0.19) and brexpiprazole
#' (0.50), whose efficacy differed from olanzapine's in its network
#' meta-analysis; these are not included.
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Yu, C.-L., Carvalho, A. F., Thompson, T., Tsai, T.-C., Tseng, P.-T.,
#' Hsu, C.-W., Hsu, T.-W., & Liang, C.-S. (2023). Comparison of antipsychotic
#' dose equivalents for acute bipolar mania and schizophrenia. BMJ Mental Health,
#' 26(1), e300546. <https://doi.org/10.1136/bmjment-2022-300546>
"yu2023"

#' Chlorpromazine equivalent key from McAdam et al. 2023 data (ICSAD-2)
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "mcadam2023.csv", package="chlorpromazineR").
#'
#' McAdam et al. 2023 is the Second International Consensus Study of
#' Antipsychotic Dosing (ICSAD-2), a Delphi survey of 72 experts that updates
#' the consensus study of Gardner et al. 2010 (the gardner2010 key). It covers
#' newer drugs and formulations, and some older ones that had low consensus or
#' other dosing problems in the 2010 study. It does not repeat the drugs that
#' are only in the 2010 study: to use both, combine the keys with
#' add_key(base = mcadam2023, added = gardner2010, trim = FALSE), so that the
#' 2023 values take precedence.
#'
#' The median column of the file is the median dose clinically equivalent to
#' 20 mg/day of oral olanzapine (Table 1 of the paper for oral drugs, Table 3
#' for LAIs, whose days column is the median dosing interval). As in the paper,
#' 20 mg/day of olanzapine is taken to be equivalent to 600 mg/day of
#' chlorpromazine (from Gardner et al. 2010), so the oral conversion factors are
#' 600 / median, which are the paper's equivalency ratios versus chlorpromazine.
#' Chlorpromazine was not part of the 2023 survey, but is included with a
#' factor of 1 so that results can be converted to it with to_ap(). The LAI
#' conversion factors are 600 / (median / days), as to_cpz() divides LAI doses
#' by their injection interval in days.
#'
#' The SAI data (Table 2 of the paper) are in the file but not in the key:
#' they are doses equivalent to 5 mg of intramuscular haloperidol, with no
#' conversion to oral doses, and consensus on them was low for every drug.
#'
#' The LAI entries are named after their formulation, as the experts gave
#' different equivalent doses for each:
#' \itemize{
#'   \item aripiprazole lauroxil (Aristada) and aripiprazole monohydrate
#'   (Abilify Maintena), every 28 days.
#'   \item olanzapine pamoate: the experts gave equivalent doses for two
#'   intervals, which are not proportional to each other (300 mg every 2 weeks
#'   and 405 mg every 4 weeks, i.e. 21.4 and 14.5 mg/day), so there is an entry
#'   for each ("olanzapine pamoate every 2 weeks" and "olanzapine pamoate every
#'   4 weeks"). Use the one matching the dosing interval.
#'   \item paliperidone palmitate once monthly (Invega Sustenna, Xeplion;
#'   interval 28 days) and every 3 months (Invega Trinza, Trevicta; interval 90
#'   days). Doses are in mg of paliperidone (mg eq.), as in the product
#'   information of most countries (e.g. 150 mg once monthly). Doses in mg of
#'   paliperidone palmitate, as in the United States (e.g. 234 mg), must first be
#'   divided by 1.56 (664.89 / 426.5, the ratio of their molecular weights).
#'   Unlike in leucht2020, these doses are divided by the injection interval.
#'   Paliperidone palmitate every 6 months is not in the key.
#'   \item risperidone subcutaneous: the monthly subcutaneous formulation in a
#'   biodegradable polymer (Perseris, RBP-7000; 90 or 120 mg every 28 days).
#'   Other subcutaneous risperidone formulations are not in the key.
#'   \item risperidone microspheres (Risperdal Consta), every 2 weeks, with the
#'   same value as in gardner2010.
#' }
#'
#' As several of these entries are formulations of the same drug with different
#' factors (e.g. aripiprazole lauroxil and monohydrate), trim_key() cannot be
#' used with this key (nor add_key() with trim = TRUE): it gives an error
#' rather than choosing one of the factors.
#'
#' The paper and its supplement give more data that are not in the key,
#' including recommended starting, target and maximum doses, and the
#' confidence of the experts in each estimate (low for iloperidone,
#' lumateperone and pimavanserin). The supplement also combines the 2010 and
#' 2023 results into one list (Supplemental Tables 10S to 13S).
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source McAdam, M. K. T., Baldessarini, R. J., Murphy, A. L., & Gardner,
#' D. M. (2023). Second International Consensus Study of Antipsychotic Dosing
#' (ICSAD-2). Journal of Psychopharmacology, 37(10), 982–991.
#' <https://doi.org/10.1177/02698811231205688>
"mcadam2023"

#' Chlorpromazine equivalent key from Davis 1974 data
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "davis1974.csv", package="chlorpromazineR").
#'
#' The oral conversion factors are 100 divided by the dose equivalent to 100 mg
#' chlorpromazine (Table 1 of the paper). The SAI conversion factors are 3
#' times the oral ones for every drug, as in the parenteral column of Table 1,
#' which Davis derived by assuming that "intramuscular chlorpromazine is
#' three-times as potent as oral chlorpromazine" and applying that ratio to all
#' the drugs. Davis cautioned that there were no firm data on the equivalence
#' of intramuscular and oral doses, so the parenteral values are only an
#' approximation. For some drugs the ratio differs from other
#' sources: for haloperidol, for example, the World Health Organization defined
#' daily doses used in leucht2016 are the same for oral and parenteral use,
#' whereas this key makes parenteral haloperidol 3 times as potent as oral.
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source John Davis (1974). Dose equivalence of the anti-psychotic drugs.
#' Journal of Psychiatric Research, 11, 65-69.
#' <https://doi.org/10.1016/0022-3956(74)90071-5>
"davis1974"

#' Chlorpromazine equivalent key from Woods 2003 data
#'
#' A list of antipsychotics and their chlorpromazine equivalent doses, generated
#' from the following file included with the package:
#' system.file("extdata", "woods2003.csv", package="chlorpromazineR").
#'
#' @format A named list of 3 named lists (1 for each route) and each sub-list
#' contains the conversion factors for each antipsychotic. The 3 top-level lists
#' are named `oral`, `sai`, and `lai` (route), and the lists they contain have
#' names corresponding to the antipsychotic, e.g. `olanzapine`.
#' @source Scott Woods (2003). Chlorpromazine Equivalent Doses for the Newer
#' Atypical Antipsychotics. Journal of Clinical Psychiatry. 64(6). 663-667.
#' <https://doi.org/10.4088/JCP.v64n0607>
"woods2003"

# gardner2010gen <- function() {
#   g <- read.csv(system.file("extdata", "gardner2010.csv",
#                             package="chlorpromazineR"),
#                 stringsAsFactors = FALSE)
#   g_oral <- as.list(600 / g[g[,"route"]=="oral",]$median)
#   names(g_oral) <- tolower(g[g[,"route"]=="oral",]$drug)
#   # SAI: Gardner's SAI doses are equivalent to 100 mg SAI chlorpromazine,
#   # assumed equal to 300 mg oral chlorpromazine (Davis 1974)
#   g_sai <- as.list(300 / g[g[,"route"]=="SAI",]$median)
#   names(g_sai) <- tolower(g[g[,"route"]=="SAI",]$drug)
#   g_lai <- as.list((600 / ((g[g[,"route"]=="LAI",]$median) /
#                                      g[g[,"route"]=="LAI",]$days)))
#   names(g_lai) <- tolower(g[g[,"route"]=="LAI",]$drug)
#   # this is gardner2010_withsai, which also has attr(, "sai_warning") set to
#   # the warning shown by to_cpz(); gardner2010 is the same with sai = list()
#   # and no attribute
#   return(list(oral=g_oral, sai=g_sai, lai=g_lai))
# }

# leucht2016gen <- function() {
# l <- read.csv(system.file("extdata", "leucht2016.csv",
#                           package="chlorpromazineR"),
#               stringsAsFactors = FALSE)
# # factors from the WHO DDDs: chlorpromazine's oral DDD is 300 mg, so the
# # factor is 300 / DDD (exact; CPZ100MGEQ is the rounded value published in
# # the paper, equal to DDD / 3)
# l_oral <- as.list(300 / l[l[,"route"]=="oral",]$DDD)
# names(l_oral) <- tolower(l[l[,"route"]=="oral",]$drug)
# l_sai <- as.list(300 / l[l[,"route"]=="SAI",]$DDD)
# names(l_sai) <- tolower(l[l[,"route"]=="SAI",]$drug)
# l_lai <- as.list(300 / l[l[,"route"]=="LAI",]$DDD)
# names(l_lai) <- tolower(l[l[,"route"]=="LAI",]$drug)
# return(list(oral=l_oral, sai=l_sai, lai=l_lai))
#}

#davis1974gen <- function() {
#  d <- read.csv(system.file("extdata", "davis1974.csv",
#                            package="chlorpromazineR"),
#                stringsAsFactors = FALSE)
#  d_oral <- as.list(100 / d$CPZ100)
#  names(d_oral) <- tolower(d$Antipsychotic)
#  d_sai <- as.list(300 / d$CPZ100)
#  names(d_sai) <- names(d_oral)
#  d_lai <- list()
#  return(list(oral=d_oral, sai=d_sai, lai=d_lai))
#}

#woods2003gen <- function() {
#  w <- read.csv(system.file("extdata", "woods2003.csv",
#                package="chlorpromazineR"),
#                stringsAsFactors = FALSE)
#  w_oral <- as.list(100 / w$CPZ100)
#  names(w_oral) <- tolower(w$Antipsychotic)
#  w_sai <- list()
#  w_lai <- list()
#  return(list(oral=w_oral, sai=w_sai, lai=w_lai))
#}

# leucht2020gen <- function() {
#   g <- read.csv(system.file("extdata", "leucht2020.csv",
#                             package="chlorpromazineR"),
#                 sep=",", header=TRUE)
#
#   g_oral <- as.list((1 / g[g[,"route"]=="oral",]$OLZ1mgeq) * 30)
#   names(g_oral) <- tolower(g[g[,"route"]=="oral",]$drug)
#
#   g_lai <- as.list((1 / ((g[g[,"route"]=="LAI",]$OLZ1mgeq))) * 30)
#   names(g_lai) <- tolower(g[g[,"route"]=="LAI",]$drug)
#
#   key <- list(oral=g_oral, sai=list(), lai=g_lai)
#
#   # LAI doses divided by a fixed number instead of the injection interval
#   # (paliperidone palmitate once monthly: 12.5, Gopal et al. 2010)
#   d <- g[g[,"route"]=="LAI" & !is.na(g$divisor),]
#   attr(key, "lai_divisor") <- setNames(as.list(d$divisor), tolower(d$drug))
#
#   return(key)
# }

# yu2023gen <- function() {
#   y <- read.csv(system.file("extdata", "yu2023.csv",
#                             package="chlorpromazineR"),
#                 stringsAsFactors = FALSE)
#   # chlorpromazine = olanzapine * 30, as for leucht2020
#   y_oral <- as.list(30 / y[y[,"route"]=="oral",]$OLZ1mgeq)
#   names(y_oral) <- tolower(y[y[,"route"]=="oral",]$drug)
#   return(list(oral=y_oral, sai=list(), lai=list()))
# }

# mcadam2023gen <- function() {
#   m <- read.csv(system.file("extdata", "mcadam2023.csv",
#                             package="chlorpromazineR"),
#                 stringsAsFactors = FALSE)
#   # medians are doses equivalent to 20 mg/day oral olanzapine, which the
#   # paper takes as equivalent to 600 mg/day chlorpromazine (Gardner 2010)
#   oral <- m[m$route == "oral", ]
#   m_oral <- c(list(chlorpromazine = 1),
#               setNames(as.list(600 / oral$median), tolower(oral$drug)))
#   lai <- m[m$route == "LAI", ]
#   m_lai <- setNames(as.list(600 / (lai$median / lai$days)),
#                     tolower(lai$drug))
#   # SAI doses (equivalent to 5 mg IM haloperidol) are not in the key
#   return(list(oral = m_oral, sai = list(), lai = m_lai))
# }
