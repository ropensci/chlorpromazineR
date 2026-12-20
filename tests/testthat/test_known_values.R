# chlorpromazineR package
# See README.md
# test_known_values.R

context("Comparing result to Leucht spreadsheet")

#http://www.cfdm.de/media/doc/Antipsychotic%20dose%20conversion%20calculator.xls

test_that("oral dose conversion is accurate with Gardner 2010", {

  antipsychotic <- c("Amisulpride", "Aripiprazole", "Benperidol",
                     "Chlorpromazine", "Chlorprothixene", "Clopenthixol",
                     "Clotiapine", "Clozapine", "Droperidol",
                     "Flupenthixol", "Fluphenazine",
                     "Haloperidol", "Levomepromazine", "Loxapine",
                      "Mesoridazine","Molindone",  "Olanzapine",
                #     "Oxypertine",
                     "Paliperidone", "Pericyazine", "Perphenazine", "Pimozide",
                     "Prochlorperazine",  "Quetiapine", "Remoxipride",
                     "Risperidone", "Sertindole", "Sulpiride",  "Thioridazine",
                     "Thiothixene", "Trifluoperazine", "Trifluperidol",
                     "Triflupromazine", "Ziprasidone", "Zotepine",
                     "Zuclopenthixol")
  dose <- c(10)
  oral <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  answers <- c(0.29, 6.71, 40, 0.33, 0.4, 3.3, 2, 0.5, 20, 20,
               16.67, 20, 0.5, 3.3, 0.67, 2, 10,
               #8.33,
               22.2, 4, 6.71, 25, 2.3,
               0.27, 0.94, 33.33, 10, 0.25, 0.4, 6.7, 10, 100, 2, 1.25, 0.67,
               4)

  # excluding oxypertine as there appears to be an error in the spreadsheet
  # vs. the Gardner paper

  test <- to_ap(oral, ap_label = "antipsychotic", dose_label = "dose",
                route = "oral", key = gardner2010, convert_to_ap="olanzapine")

  expect_equal(answers, test$ap_eq, tolerance = 0.01)

})

test_that("LAI dose conversion is accurate with Gardner 2010", {

  antipsychotic <- c("risperidone microspheres")
  dose <- c(50)
  q <- c(14)
  lai <- data.frame(antipsychotic, dose, q, stringsAsFactors = FALSE)

  answers <- 19.84

  test <- to_ap(lai, convert_to_route = "oral", q_label = "q",
                ap_label = "antipsychotic", dose_label = "dose",
                route = "lai", key = gardner2010, convert_to_ap="olanzapine")

  expect_equal(answers, test$ap_eq, tolerance = .01)

})

test_that("oral dose conversion is accurate with Leucht 2020", {

  antipsychotic <- c("Aripiprazole", "Asenapine", "Brexpiprazole",
                     "Cariprazine",
                     "Haloperidol", "Iloperidone",  "Lurasidone",
                     "Olanzapine", "Paliperidone", "Quetiapine",
                     "Risperidone", "Sertindole", "Ziprasidone")
  dose <- c(10)
  oral <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  answers <- c(13.19, 10.13, 45.1, 19.88, 23.97, 7.54, 1.03, 10, 11.36,
               0.31, 24.23, 6.73, 0.81)

  test <- to_ap(oral, ap_label = "antipsychotic", dose_label = "dose",
                route = "oral", key = leucht2020, convert_to_ap="olanzapine")

  expect_equal(answers, test$ap_eq, tolerance = .01)

  answers_risp <- c(5.44, 4.18, 18.61, 8.20, 9.89, 3.11, 0.43,
                    4.13, 4.69, 0.13, 10.00, 2.78, 0.34)

  test_risp <- to_ap(oral, ap_label = "antipsychotic", dose_label = "dose",
                route = "oral", key = leucht2020, convert_to_ap="risperidone")

  expect_equal(answers_risp, test_risp$ap_eq, tolerance = .01)

})

test_that("LAI dose conversion is accurate with Leucht 2020", {

  antipsychotic <- c("aripiprazole lauroxil", "olanzapine",
                     "paliperidone palmitate once monthly", "risperidone")
  dose <- c(50)
  q <- c(14)

  # in spreadsheet, entered dose is 50/14, so 3.571429, except for paliperidone
  # palmitate once monthly, for which it is 50/12.5 = 4 whatever the interval
  # (spreadsheet cell comment; Table 1 footnote b of the paper)

  lai <- data.frame(antipsychotic, dose, q, stringsAsFactors = FALSE)

  answers <- c(3.28, 2.74, 6.32, 20.75)

  test <- to_ap(lai, convert_to_route = "oral", q_label = "q",
                ap_label = "antipsychotic", dose_label = "dose",
                route = "lai", key = leucht2020, convert_to_ap="olanzapine")

  expect_equal(answers, test$ap_eq, tolerance = .01)

  answers_risp <- c(1.35, 1.13, 2.61, 8.56)
  test_risp <- to_ap(lai, convert_to_route = "oral", q_label = "q",
                     ap_label = "antipsychotic", dose_label = "dose",
                     route = "lai", key = leucht2020,
                     convert_to_ap="risperidone")
  expect_equal(answers_risp, test_risp$ap_eq, tolerance = .01)

})


test_that("oral dose conversion is accurate with Davis 1974", {

  antipsychotic <- c("Acetophenazine", "Butaperazine", "Chlorprothixene",
                     "Fluphenazine", "Haloperidol", "Mesoridazine",
                     "Perphenazine", "Prochlorperazine", "Thioridazine",
                     "Thiothixene", "Trifluoperazine", "Triflupromazine")
  dose <- c(10)
  oral <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  answers <- c(42.55, 112.36, 22.78, 833.33, 625, 18.08, 112.36, 69.93, 10.49,
               192.31, 357.14, 35.21)

  test <- to_cpz(oral, ap_label = "antipsychotic", dose_label = "dose",
                route = "oral", key = davis1974)

  expect_equal(answers, test$cpz_eq, tolerance = 0.001)

})

test_that("oral dose conversion is accurate with Woods 2003", {

  antipsychotic <- c("Chlorpromazine", "Haloperidol", "Risperidone",
                     "Olanzapine", "Quetiapine", "Ziprasidone", "Aripiprazole")
  dose <- c(100, 2, 2, 5, 75, 60, 7.5)
  oral <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  test <- to_cpz(oral, ap_label = "antipsychotic", dose_label = "dose",
                 route = "oral", key = woods2003)

  expect_equal(test$cpz_eq, rep(100, 7))

})

test_that("SAI results are in oral chlorpromazine units for every key", {

  # 100 mg SAI chlorpromazine is 300 mg oral chlorpromazine (Davis 1974)
  expect_warning(gardner <- to_cpz(data.frame(ap = "chlorpromazine hcl",
                                              dose = 100), "ap", "dose", "sai",
                                   key = gardner2010_withsai),
                 "which assumes SAI")
  expect_equal(gardner$cpz_eq, 300)
  expect_equal(to_cpz(data.frame(ap = "chlorpromazine", dose = 100), "ap",
                      "dose", "sai", key = leucht2016)$cpz_eq, 300)
  expect_equal(to_cpz(data.frame(ap = "chlorpromazine", dose = 100), "ap",
                      "dose", "sai", key = davis1974)$cpz_eq, 300)
})

test_that("Leucht keys use the exact values in their CSV files", {

  # leucht2016: 300 / DDD (oral chlorpromazine DDD is 300 mg)
  l <- read.csv(system.file("extdata", "leucht2016.csv",
                            package = "chlorpromazineR"),
                stringsAsFactors = FALSE)
  for (r in c("oral", "SAI", "LAI")) {
    expect_equal(unname(unlist(leucht2016[[tolower(r)]])),
                 300 / l$DDD[l$route == r])
  }
  expect_equal(leucht2016$oral$olanzapine, 30)
  expect_equal(leucht2016$lai$haloperidol, 300 / 3.3)

  # leucht2020: 30 / dose equivalent to 1 mg olanzapine, unrounded
  expect_equal(leucht2020$oral$risperidone, 30 / 0.412656558998022)
  expect_equal(leucht2020$lai$risperidone, 30 / 0.172144269705245)
})

test_that("Leucht 2020 95% effective doses all convert to the olanzapine ED95", {

  # Table 1 of Leucht et al. 2020: ED95 in mg/day, or mg per injection for LAI,
  # converted to a daily dose by dividing by the injection interval, except
  # paliperidone LAI (divided by 12.5, footnote b). Each should be equivalent to
  # the olanzapine ED95 of 15.17 mg/day.
  t1 <- data.frame(
    route = c("oral", "oral", "lai", "oral", "oral", "oral", "oral", "oral",
              "oral", "oral", "lai", "oral", "lai", "oral", "oral", "lai",
              "oral", "oral"),
    ap = c("amisulpride", "aripiprazole", "aripiprazole lauroxil", "asenapine",
           "brexpiprazole", "cariprazine", "haloperidol", "iloperidone",
           "lurasidone", "olanzapine", "olanzapine", "paliperidone",
           "paliperidone palmitate once monthly", "quetiapine", "risperidone",
           "risperidone", "sertindole", "ziprasidone"),
    ed95 = c(536.94, 11.50, 462.63, 14.97, 3.36, 7.63, 6.33, 20.13, 147.03,
             15.17, 277.18, 13.35, 119.97, 482.08, 6.26, 36.56, 22.53, 186.39),
    q = c(NA, NA, 28, NA, NA, NA, NA, NA, NA, NA, 14, NA, 28, NA, NA, 14, NA,
          NA),
    stringsAsFactors = FALSE)

  expect_equal(sort(paste(t1$route, t1$ap)),
               sort(c(paste("oral", names(leucht2020$oral)),
                      paste("lai", names(leucht2020$lai)))))

  out <- to_ap(t1, convert_to_ap = "olanzapine", ap_label = "ap",
               dose_label = "ed95", route = "mixed", route_label = "route",
               q_label = "q", key = leucht2020)

  # (brexpiprazole's ED95 is rounded to 2 decimal places in Table 1)
  expect_equal(out$ap_eq, rep(15.17, nrow(t1)), tolerance = 0.002)
})

test_that("paliperidone palmitate once monthly is divided by 12.5", {

  pp <- data.frame(ap = "paliperidone palmitate once monthly",
                   dose = c(150, 150, 150, 50), q = c(28, 21, NA, 28),
                   stringsAsFactors = FALSE)

  # spreadsheet: 150/12.5 = 12 entered, / 0.6326697 = olanzapine mg, x 30
  out <- to_cpz(pp, "ap", "dose", "lai", key = leucht2020, q_label = "q")
  expect_equal(out$cpz_eq, c(150, 150, 150, 50) / 12.5 / 0.6326697 * 30)

  # the injection interval column may be empty for these doses
  expect_equal(to_cpz(pp[3, ], "ap", "dose", "lai", key = leucht2020,
                      q_label = "q")$cpz_eq, 150 / 12.5 / 0.6326697 * 30)

  # other LAI doses in the same data are still divided by their interval
  mixed <- data.frame(ap = c("paliperidone palmitate once monthly",
                             "risperidone", "olanzapine"),
                      dose = c(150, 25, 10), route = c("lai", "lai", "oral"),
                      q = c(28, 14, NA), stringsAsFactors = FALSE)
  out <- to_cpz(mixed, "ap", "dose", "mixed", key = leucht2020,
                route_label = "route", q_label = "q")
  expect_equal(out$cpz_eq, c(150 / 12.5 / 0.6326697, 25 / 14 / 0.172144269705245,
                             10) * 30)

  # q_label = 1: doses already divided (by 12.5 for this entry)
  expect_equal(to_cpz(data.frame(ap = "paliperidone palmitate once monthly",
                                 dose = 12), "ap", "dose", "lai",
                      key = leucht2020, q_label = 1)$cpz_eq,
               12 / 0.6326697 * 30)

  # the generic name no longer matches, so 3- or 6-monthly doses are not
  # silently converted with the once-monthly equivalence
  expect_error(to_cpz(data.frame(ap = "paliperidone", dose = 150, q = 28),
                      "ap", "dose", "lai", key = leucht2020, q_label = "q"),
               "not in the key")

  # the divisor is kept by trim_key() and add_key()
  trimmed <- suppressMessages(trim_key(leucht2020))
  expect_equal(attr(trimmed, "lai_divisor"), list(paliperidone = 12.5))
  expect_equal(to_cpz(data.frame(ap = "paliperidone", dose = 150, q = 28),
                      "ap", "dose", "lai", key = trimmed,
                      q_label = "q")$cpz_eq, 150 / 12.5 / 0.6326697 * 30)

  merged <- suppressMessages(add_key(gardner2010, leucht2020, trim = FALSE))
  expect_equal(attr(merged, "lai_divisor"),
               list("paliperidone palmitate once monthly" = 12.5))

  # leucht2016 (WHO DDD) divides paliperidone LAI by the interval, and keeps
  # precedence as the base key
  merged <- suppressMessages(add_key(leucht2016, leucht2020, trim = TRUE))
  expect_null(attr(merged, "lai_divisor"))
  expect_equal(to_cpz(data.frame(ap = "paliperidone", dose = 150, q = 28),
                      "ap", "dose", "lai", key = merged,
                      q_label = "q")$cpz_eq, 150 / 28 * 300 / 2.5)
})
