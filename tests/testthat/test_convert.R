# chlorpromazineR package
# See README.md
# test_convert.R

context("CPZ-equivalent conversion")

test_that("to_cpz() produces accurate values with oral example", {

  participant_ID <- c("P01", "P02", "P03", "P04")
  antipsychotic <- c("olanzapine", "olanzapine", "quetiapine", "ziprasidone")
  dose <- c(10, 12.5, 300, 60)
  example_oral <- data.frame(participant_ID, antipsychotic, dose,
                             stringsAsFactors = FALSE)

  answers <- c(300, 375, 240, 225)

  test <- to_cpz(example_oral, "antipsychotic", "dose", "oral",
                 key = gardner2010)

  expect_equal(answers, test$cpz_eq)

})

test_that("to_cpz() produces accurate values with mixed example", {

  participant_ID <- c(1:15)
  antipsychotic <- c("Amisulpride", "Aripiprazole", "Benperidol",
                     "Chlorpromazine", "Clopenthixol",

                     "Chlorpromazine HCl", "Clotiapine injectable",
                     "Fluphenazine HCl", "Haloperidol lactate",
                     "Loxapine HCl",

                     "Clopenthixol decanoate", "Flupenthixol decanoate",
                     "Fluphenazine decanoate", "Fluphenazine enanthate",
                     "Fluspirilene")
  dose <- c(700, 30, 5, 600, 60,
            100, 40, 5, 5, 25,
            300, 40, 25, 25, 6)

  route <- c(rep("oral", 5), rep("sai", 5), rep("lai", 5))

  q_label <- c(rep(NA, 10), 14,14,14,14,7)

  example <- data.frame(participant_ID, antipsychotic, dose, q_label, route,
                             stringsAsFactors = FALSE)

  # SAI medians are equivalent to 100 mg SAI CPZ, i.e. 300 mg oral CPZ
  answers <- c(rep(600, 5), rep(300, 5), rep(600, 5))

  expect_warning(test <- to_cpz(example, "antipsychotic", "dose", "mixed",
                 route_label = "route", q_label ="q_label",
                 key = gardner2010_withsai),
               "which assumes SAI")

  expect_equal(answers, test$cpz_eq)

  # and below, errors occur with malformed data

  expect_error(to_cpz(example, "antipsychotic", "dose", route = "not_route",
               route_label = "route", q_label ="q_label",
               key = gardner2010_withsai))

  expect_error(to_cpz(example, "antipsychotic", "dose", route = "mixed",
               route_label = "route", q_label = NULL,
               key = gardner2010_withsai))

  expect_error(to_cpz(example, "antipsychotic", "dose", route = "mixed",
               route_label = NULL, q_label = "q_label",
               key = gardner2010_withsai))

  q_label <- c(rep(NA, 10), 14,"notnumber",14,14,7)
  example <- data.frame(antipsychotic, dose, q_label, route,
                        stringsAsFactors = FALSE)

  expect_error(to_cpz(example, "antipsychotic", "dose", "mixed",
                 route_label = "route", q_label ="q_label",
                 key = gardner2010_withsai),
               "q_label column must be numeric")


})

test_that("to_cpz() produces accurate values with mixed example with
           pre-adjusted depot frequencies", {

  participant_ID <- c(1:15)
  antipsychotic <- c("Amisulpride", "Aripiprazole", "Benperidol",
                     "Chlorpromazine", "Clopenthixol",

                     "Chlorpromazine HCl", "Clotiapine injectable",
                     "Fluphenazine HCl", "Haloperidol lactate",
                     "Loxapine HCl",

                     "Clopenthixol decanoate", "Flupenthixol decanoate",
                     "Fluphenazine decanoate", "Fluphenazine enanthate",
                     "Fluspirilene")

  original_dose <- c(700, 30, 5, 600, 60,
            100, 40, 5, 5, 25,
            300, 40, 25, 25, 6)

  route <- c(rep("oral", 5), rep("sai", 5), rep("lai", 5))

  q_label <- c(14,14,14,14,7)

  dose <- original_dose
  dose[11:15] <- dose[11:15]/q_label

  example <- data.frame(participant_ID, antipsychotic, dose, route,
                             stringsAsFactors = FALSE)

  # SAI medians are equivalent to 100 mg SAI CPZ, i.e. 300 mg oral CPZ
  answers <- c(rep(600, 5), rep(300, 5), rep(600, 5))

  expect_warning(test <- to_cpz(example, "antipsychotic", "dose", "mixed",
                 route_label = "route", q_label =1, key = gardner2010_withsai),
               "which assumes SAI")

  expect_equal(answers, test$cpz_eq)

  example_lai <- data.frame(ID = participant_ID[11:15],
                            ap = antipsychotic[11:15],
                            dose = original_dose[11:15], route = route[11:15],
                            q = q_label, stringsAsFactors = FALSE)

  test_lai <- to_cpz(example_lai, ap_label="ap", dose_label="dose",
                     route="lai", q_label = "q", key = gardner2010_withsai)

  expect_equal(answers[11:15], test_lai$cpz_eq)

  faster_q <- q_label / 2

  strong_lai <- data.frame(ID = participant_ID[11:15],
                            ap = antipsychotic[11:15],
                            dose = original_dose[11:15], route = route[11:15],
                            q = faster_q, stringsAsFactors = FALSE)

  # (fluspirilene's halved interval of 3.5 days is flagged as possibly not in
  # days)
  expect_warning(
    test_strong_lai <- to_cpz(strong_lai, ap_label="ap", dose_label="dose",
                              route="lai", q_label = "q",
                              key = gardner2010_withsai),
    "under 7 days in row\\(s\\) 5")

  expect_equal(answers[11:15] * 2, test_strong_lai$cpz_eq)

  example_lai2 <- data.frame(ID = c(1,2,3,4),
                             ap = c("aripiprazole lauroxil",
                                    "paliperidone palmitate once monthly",
                                    "risperidone", "olanzapine"),
                             dose = c(441, 25, 2, 210),
                             route = c("lai", "lai", "lai", "lai"),
                             q = c(28, 28, 14, 14), stringsAsFactors = FALSE)

  test_lai_2 <- to_cpz(example_lai2, ap_label="ap", dose_label="dose",
                       route="lai", q_label = "q", key = leucht2020)
})

test_that("to_ap() rejects invalid reference antipsychotics and works", {

  participant_ID <- c("P01", "P02", "P03", "P04")
  antipsychotic <- c("olanzapine", "olanzapine", "quetiapine", "ziprasidone")
  dose <- c(10, 12.5, 300, 60)
  example_oral <- data.frame(participant_ID, antipsychotic, dose,
                             stringsAsFactors = FALSE)

  olanz_answers <- c(10, 12.5, 8, 7.5)

  expect_error(to_ap(example_oral, convert_to_ap = "olANZ",
                     convert_to_route = "oral", ap_label = "antipsychotic",
                     dose_label = "dose", route = "oral",
                     key = chlorpromazineR::gardner2010),
                "convert_to antipsychotic/route is not in the key")

  expect_error(to_ap(example_oral, convert_to_ap = "olanzapine",
                     convert_to_route = "nai", ap_label = "antipsychotic",
                     dose_label = "dose", route = "oral",
                     key = chlorpromazineR::gardner2010),
                "convert_to antipsychotic/route is not in the key")

  test_olanz <- to_ap(example_oral, convert_to_ap = "olanzapine",
                   convert_to_route = "oral", ap_label = "antipsychotic",
                   dose_label = "dose", route = "oral",
                   key = chlorpromazineR::gardner2010)

  expect_equal(test_olanz$ap_eq, olanz_answers)

  test_olanz_caps <- to_ap(example_oral, convert_to_ap = "Olanzapine",
                   convert_to_route = "oral", ap_label = "antipsychotic",
                   dose_label = "dose", route = "oral",
                   key = chlorpromazineR::gardner2010)

  expect_equal(test_olanz_caps$ap_eq, olanz_answers)
})

test_that("to_cpz() and check_ap() accept route values in any case", {

  example <- data.frame(antipsychotic = c("olanzapine", "Haloperidol lactate",
                                          "haloperidol decanoate"),
                        dose = c(10, 5, 100),
                        route = c("Oral", "SAI", "LAI"),
                        q = c(NA, NA, 28),
                        stringsAsFactors = FALSE)

  expect_equal(check_ap(example, key = gardner2010_withsai,
                        ap_label = "antipsychotic", route = "mixed",
                        route_label = "route"), 0)

  expect_warning(test <- to_cpz(example, "antipsychotic", "dose", "mixed",
                 route_label = "route", q_label = "q",
                 key = gardner2010_withsai),
               "which assumes SAI")

  expect_equal(test$cpz_eq, c(300, 300, 400))
})

test_that("to_cpz() mixed route works when route column is not named route", {

  example <- data.frame(antipsychotic = c("olanzapine", "haloperidol lactate",
                                          "haloperidol decanoate"),
                        dose = c(10, 5, 100),
                        admin = c("oral", "sai", "lai"),
                        q = c(NA, NA, 28),
                        stringsAsFactors = FALSE)

  expect_warning(test <- to_cpz(example, "antipsychotic", "dose", "mixed",
                 route_label = "admin", q_label = "q",
                 key = gardner2010_withsai),
               "which assumes SAI")

  expect_equal(test$cpz_eq, c(300, 300, 400))
})

test_that("to_ap() works with sai", {

  antipsychotic <- c("chlorpromazine HCl", "olanzapine tartrate",
                     "haloperidol lactate", "perphenazine USP")
  dose <- c(50, 5, 2.5, 5)
  example_sai <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  sai_answers <- c(2.5, 2.5, 2.5, 2.5)

  expect_warning(test_sai <- to_ap(example_sai, convert_to_ap = "haloperidol lactate",
                   convert_to_route = "sai", ap_label = "antipsychotic",
                   dose_label = "dose", route = "sai",
                   key = chlorpromazineR::gardner2010_withsai),
               "which assumes SAI")

  expect_equal(test_sai$ap_eq, sai_answers)

  # SAI doses can also be converted to an oral reference antipsychotic:
  # each is equivalent to 50 mg SAI CPZ = 150 mg oral CPZ = 5 mg oral olanzapine
  expect_warning(test_sai_oral <- to_ap(example_sai, convert_to_ap = "olanzapine",
                         convert_to_route = "oral",
                         ap_label = "antipsychotic", dose_label = "dose",
                         route = "sai",
                         key = chlorpromazineR::gardner2010_withsai),
               "which assumes SAI")

  expect_equal(test_sai_oral$cpz_eq, rep(150, 4))
  expect_equal(test_sai_oral$ap_eq, rep(5, 4))

})

test_that("alternative spellings of antipsychotic names are matched", {

  standard <- data.frame(ap = c("chlorprothixene", "flupenthixol",
                                "thiothixene", "pericyazine",
                                "zuclopenthixol", "clopenthixol"),
                         dose = 10, stringsAsFactors = FALSE)
  variant <- standard
  variant$ap <- c("Clorprothixene", "Flupentixol", "Tiotixene", "Periciazine",
                  "Zuclopentixol", "Clopentixol")

  expect_equal(check_ap(variant, key = gardner2010, ap_label = "ap",
                        route = "oral"), 0)
  expect_equal(to_cpz(variant, "ap", "dose", key = gardner2010)$cpz_eq,
               to_cpz(standard, "ap", "dose", key = gardner2010)$cpz_eq)

  # and the other way round, with keys that use the other spellings
  expect_equal(to_cpz(standard[2:4, ], "ap", "dose", key = leucht2016)$cpz_eq,
               to_cpz(variant[2:4, ], "ap", "dose", key = leucht2016)$cpz_eq)

  # multi-word LAI names and the reference antipsychotic in to_ap()
  lai <- data.frame(ap = "Flupentixol decanoate", dose = 40, q = 14,
                    stringsAsFactors = FALSE)
  expect_equal(to_cpz(lai, "ap", "dose", "lai", q_label = "q",
                      key = gardner2010)$cpz_eq, 600)
  expect_equal(to_ap(standard[2, ], convert_to_ap = "flupentixol",
                     ap_label = "ap", dose_label = "dose",
                     key = gardner2010)$ap_eq, 10)

  # an exact match takes precedence over an alternative spelling
  key <- list(oral = list(flupenthixol = 1, flupentixol = 2),
              sai = list(), lai = list())
  expect_equal(to_cpz(variant[2, ], "ap", "dose", key = key)$cpz_eq, 20)
  expect_equal(to_cpz(standard[2, ], "ap", "dose", key = key)$cpz_eq, 10)

  # names that are not spelling variants are still not found
  expect_equal(suppressMessages(check_ap(data.frame(ap = "flupent"),
                                         key = gardner2010, ap_label = "ap",
                                         route = "oral")), 1)
})

test_that("mixed route q_label works whatever the data's first column is", {

  # haloperidol decanoate 150 mg every 28 days is 600 mg CPZ per day
  example <- data.frame(id = c("P1", "P2", "P3"),
                        ap = c("olanzapine", "haloperidol lactate",
                               "haloperidol decanoate"),
                        dose = c(20, 5, 150 / 28),
                        route = c("oral", "sai", "lai"),
                        stringsAsFactors = FALSE)

  # q_label = 1: doses already divided, first column is not numeric
  expect_warning(test <- to_cpz(example, "ap", "dose", "mixed", route_label = "route",
                 q_label = 1, key = gardner2010_withsai),
               "which assumes SAI")
  expect_equal(test$cpz_eq, c(600, 300, 600))

  expect_warning(test_ap <- to_ap(example, convert_to_ap = "olanzapine", ap_label = "ap",
                   dose_label = "dose", route = "mixed", route_label = "route",
                   q_label = 1, key = gardner2010_withsai),
               "which assumes SAI")
  expect_equal(test_ap$ap_eq, c(20, 10, 20))

  # no LAI rows: an all-NA frequency column is not used, so is accepted
  no_lai <- example[1:2, ]
  no_lai$q <- NA
  expect_warning(test_no_lai <- to_cpz(no_lai, "ap", "dose", "mixed", route_label = "route",
                        q_label = "q", key = gardner2010_withsai),
               "which assumes SAI")
  expect_equal(test_no_lai$cpz_eq, c(600, 300))

  # a q_label that is not a column is still an error
  expect_error(to_cpz(example, "ap", "dose", "mixed", route_label = "route",
                      q_label = "freq", key = gardner2010_withsai),
               "q_label must be the name of the column")
})

test_that("converting already-converted data replaces the output columns", {

  example <- data.frame(ap = c("olanzapine", "quetiapine"), dose = c(10, 300),
                        stringsAsFactors = FALSE)

  once <- to_cpz(example, "ap", "dose", key = gardner2010)
  expect_warning(twice <- to_cpz(once, "ap", "dose", key = gardner2010),
                 "Overwriting existing column")
  expect_equal(names(twice), names(once))
  expect_equal(twice$cpz_eq, c(300, 240))

  ap_once <- to_ap(example, ap_label = "ap", dose_label = "dose",
                   key = gardner2010)
  expect_warning(ap_twice <- to_ap(ap_once, ap_label = "ap",
                                   dose_label = "dose", key = gardner2010),
                 "Overwriting existing column")
  expect_equal(names(ap_twice), names(ap_once))
  expect_equal(ap_twice$ap_eq, c(10, 8))

  # output columns must not replace the input columns
  expect_error(to_cpz(example, "ap", "dose", eq_label = "dose",
                      key = gardner2010), "must differ")
  expect_error(to_cpz(example, "ap", "dose", eq_label = "x", factor_label = "x",
                      key = gardner2010), "must differ")
  expect_error(to_ap(example, ap_label = "ap", dose_label = "dose",
                     ref_eq_label = "cpz_eq", key = gardner2010), "must differ")
})

test_that("invalid arguments give clear error messages", {

  example <- data.frame(ap = c("olanzapine", "haloperidol decanoate"),
                        dose = c(10, 100), route = c("oral", "lai"),
                        q = c(NA, 28), stringsAsFactors = FALSE)

  expect_error(to_cpz(example, "ap", "dose", "mixed", q_label = "q",
                      key = gardner2010),
               "route_label must be the name of the column")
  expect_error(to_cpz(example, "ap", "dose", "mixed", route_label = "rt",
                      q_label = "q", key = gardner2010),
               "route_label must be the name of the column")
  expect_error(to_cpz(example, NULL, "dose", key = gardner2010),
               "ap_label must be the name of the column")
  expect_error(to_cpz(example, "ap", "mg", key = gardner2010),
               "dose_label must be the name of the column")

  character_dose <- example
  character_dose$dose <- c("10", "100")
  expect_error(to_cpz(character_dose[1, ], "ap", "dose", key = gardner2010),
               "dose_label column must be numeric")

  expect_error(to_cpz(example[2, ], "ap", "dose", "lai", key = gardner2010),
               "q_label must be given")
  expect_error(to_cpz(example[2, ], "ap", "dose", "lai", q_label = "freq",
                      key = gardner2010),
               "q_label must be the name of the column")

  missing_route <- example
  missing_route$route[1] <- NA
  expect_error(to_cpz(missing_route, "ap", "dose", "mixed",
                      route_label = "route", q_label = "q", key = gardner2010),
               "must only contain")

  expect_error(check_ap(example, key = gardner2010, ap_label = "ap",
                        route = "depot"), "route must be 1 of")
})

test_that("converting SAI doses with gardner2010_withsai warns of its assumption", {

  sai <- data.frame(ap = "haloperidol lactate", dose = 5,
                    stringsAsFactors = FALSE)
  oral <- data.frame(ap = "olanzapine", dose = 10, stringsAsFactors = FALSE)
  mixed <- data.frame(ap = c("olanzapine", "haloperidol lactate"),
                      dose = c(10, 5), route = c("oral", "sai"), q = NA,
                      stringsAsFactors = FALSE)

  expect_warning(to_cpz(sai, "ap", "dose", "sai", key = gardner2010_withsai),
                 "help\\(gardner2010_withsai\\)")
  expect_warning(to_cpz(mixed, "ap", "dose", "mixed", route_label = "route",
                        q_label = "q", key = gardner2010_withsai),
                 "which assumes SAI")

  # no SAI doses, or a key without the assumption: no warning
  expect_warning(to_cpz(oral, "ap", "dose", key = gardner2010_withsai), NA)
  expect_warning(to_cpz(mixed[1, ], "ap", "dose", "mixed",
                        route_label = "route", q_label = "q",
                        key = gardner2010_withsai), NA)
  expect_warning(to_cpz(data.frame(ap = "haloperidol", dose = 5), "ap", "dose",
                        "sai", key = leucht2016), NA)

  # the warning is kept in keys derived from gardner2010_withsai
  trimmed <- suppressMessages(trim_key(gardner2010_withsai))
  expect_warning(to_cpz(data.frame(ap = "haloperidol", dose = 5), "ap", "dose",
                        "sai", key = trimmed), "which assumes SAI")
  merged <- suppressMessages(add_key(gardner2010, gardner2010_withsai,
                                     trim = FALSE))
  expect_warning(to_cpz(sai, "ap", "dose", "sai", key = merged),
                 "which assumes SAI")
})

test_that("tibbles are accepted and returned as tibbles", {

  skip_if_not_installed("tibble")

  df <- data.frame(ap = c("Olanzapine", "haloperidol decanoate"),
                   dose = c(10, 150), route = c("oral", "lai"), q = c(NA, 28),
                   stringsAsFactors = FALSE)
  tb <- tibble::as_tibble(df)

  expect_equal(check_ap(tb, ap_label = "ap", route = "mixed",
                        route_label = "route"), 0)

  out_df <- to_cpz(df, "ap", "dose", "mixed", route_label = "route",
                   q_label = "q")
  out_tb <- to_cpz(tb, "ap", "dose", "mixed", route_label = "route",
                   q_label = "q")
  expect_s3_class(out_tb, "tbl_df")
  expect_equal(out_tb$cpz_eq, c(300, 600))
  expect_equal(as.data.frame(out_tb), out_df)

  ap_tb <- to_ap(tb, ap_label = "ap", dose_label = "dose", route = "mixed",
                 route_label = "route", q_label = "q")
  expect_s3_class(ap_tb, "tbl_df")
  expect_equal(ap_tb$ap_eq, c(10, 20))

  # input checks see the columns, not one-column tibbles
  expect_error(to_cpz(tibble::tibble(ap = "olanzapine", dose = "10"), "ap",
                      "dose"), "dose_label column must be numeric")

  # a plain data.frame is still returned as a plain data.frame
  expect_false(inherits(out_df, "tbl_df"))
})

test_that("LAI injection intervals are checked", {

  lai <- function(q) data.frame(ap = "haloperidol decanoate", dose = 150,
                                q = q, route = "lai",
                                stringsAsFactors = FALSE)
  conv <- function(d) to_cpz(d, "ap", "dose", "lai", q_label = "q")

  expect_equal(conv(lai(c(28, 14)))$cpz_eq, c(600, 1200))

  # not valid as intervals
  expect_error(conv(lai(c(28, 0))), "positive number of days.*row\\(s\\): 2")
  expect_error(conv(lai(c(-28, 28))), "row\\(s\\): 1")
  expect_error(conv(lai(Inf)), "positive number of days")

  # missing: NA result, with a warning
  expect_warning(out <- conv(lai(c(28, NA))), "missing in row\\(s\\) 2")
  expect_equal(out$cpz_eq, c(600, NA))

  # under 7 days: probably weeks or months
  expect_warning(out <- conv(lai(c(28, 4))), "under 7 days in row\\(s\\) 2")
  expect_equal(out$cpz_eq, c(600, 4200))
  expect_silent(conv(lai(7)))

  # mixed routes: row numbers refer to the data, and only LAI rows divided by
  # their interval are checked (not oral rows, nor fixed-divisor entries)
  mixed <- data.frame(ap = c("olanzapine", "risperidone",
                             "paliperidone palmitate once monthly",
                             "risperidone"),
                      dose = c(10, 25, 150, 25),
                      route = c("oral", "lai", "lai", "lai"),
                      q = c(NA, 14, NA, NA), stringsAsFactors = FALSE)
  expect_warning(out <- to_cpz(mixed, "ap", "dose", "mixed", key = leucht2020,
                               route_label = "route", q_label = "q"),
                 "missing in row\\(s\\) 4,")
  expect_false(is.na(out$cpz_eq[3]))
  mixed$q[2] <- 0
  expect_error(suppressWarnings(to_cpz(mixed, "ap", "dose", "mixed",
                                       key = leucht2020, route_label = "route",
                                       q_label = "q")), "row\\(s\\): 2")

  # q_label = 1: doses already divided, nothing to check
  expect_silent(to_cpz(lai(NA), "ap", "dose", "lai", q_label = 1))
})

test_that("to_ap() gives mg per day for an LAI reference antipsychotic", {

  olz <- data.frame(ap = "olanzapine", dose = 20, stringsAsFactors = FALSE)

  # 150 mg haloperidol decanoate every 28 days = 20 mg oral olanzapine
  out <- to_ap(olz, "haloperidol decanoate", "lai", "ap", "dose")
  expect_equal(out$ap_eq * 28, 150)

  # paliperidone palmitate once monthly in leucht2020: multiply by 12.5
  out <- to_ap(olz, "paliperidone palmitate once monthly", "lai", "ap",
               "dose", key = leucht2020)
  expect_equal(out$ap_eq * 12.5, 20 * 0.6326697 * 12.5)
})
