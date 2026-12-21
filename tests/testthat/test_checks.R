# chlorpromazineR package
# See README.md
# test_checks.R

context("checking functions behave")

test_that("check_ap() works with all matching example", {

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

  q <- c(14,14,14,14,7)

  example <- data.frame(antipsychotic, dose, q, route,
                        stringsAsFactors = FALSE)

  result <- check_ap(example, gardner2010_withsai, "antipsychotic", "mixed",
                     "route")

  expect_equal(0, result)

})

test_that("check_ap() works with single route example, sai", {

  antipsychotic <- c("Chlorpromazine HCl", "Clotiapine injectable", 
                     "Fluphenazine HCl", "Haloperidol lactate",
                     "Loxapine HCl")

  dose <- c(100, 40, 5, 5, 25)

  example <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)

  result <- check_ap(example, gardner2010_withsai, "antipsychotic", "sai")

  expect_equal(0, result)

  antipsychotic[2] <- "not real"
  example <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)
  result <- check_ap(example, gardner2010_withsai, "antipsychotic", "sai")
  expect_equal(1, result)


})

test_that("check_ap() works with single route example, oral", {
    
    antipsychotic <- c("Amisulpride", "Aripiprazole", "Benperidol",
                       "Chlorpromazine", "Clopenthixol")
    
    dose <- c(700, 30, 5, 600, 60)
    
    example <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)
    
    result <- check_ap(example, gardner2010, "antipsychotic", "oral")
    
    expect_equal(0, result)
    
    antipsychotic[2] <- "not real"
    example <- data.frame(antipsychotic, dose, stringsAsFactors = FALSE)
    result <- check_ap(example, gardner2010, "antipsychotic", "oral")
    expect_equal(1, result)
    
    
})

test_that("check_ap() works with mismatches in each route", {

  antipsychotic <- c("Amisulpride", "Aripiprazole", "Benperidol", 
                     "Chlorpromazine HCl", "Clopenthixol",

                     "Chlorpromazine HCl", "Clotiapine injectable", 
                     "Fluphenazine HCl", "Haloperidol",
                     "Loxapine HCl",

                     "Clopenthixol decanoate", "Flupenthixol", 
                     "Fluphenazine decanoate", "Fluphenazine enanthate", 
                     "Fluspirilene")

  dose <- c(700, 30, 5, 600, 60,
            100, 40, 5, 5, 25,
            300, 40, 25, 25, 6)

  route <- c(rep("oral", 5), rep("sai", 5), rep("lai", 5))

  q <- c(14,14,14,14,7)

  example <- data.frame(antipsychotic, dose, q, route,
                        stringsAsFactors = FALSE)

  result <- check_ap(example, gardner2010_withsai, "antipsychotic", "mixed",
                     "route")

  expect_equal(3, result)

})

test_that("included keys validate with check_key()", {

  expect_equal(TRUE, check_key(gardner2010))
  expect_equal(TRUE, check_key(leucht2016))

})

test_that("bad keys don't validate with check_key()", {

  expect_equal(TRUE, check_key(gardner2010))
  expect_equal(TRUE, check_key(leucht2016))

  gbad <- gardner2010
  names(gbad) <- c("oral", "sai", "depot")
  expect_error(check_key(gbad))

  expect_error(check_key(list(oral=1, sai=2)))

  expect_error(check_key(4))
  expect_error(check_key(c(4,4,4)))

  close <- list(oral=1,sai=2,lai=3)
  expect_error(check_key(close))

  closer <- list(oral=list(a="hi"),sai=list(a="hi"),lai=list(a="hi"))
  expect_error(check_key(closer))
})

test_that("trim_key() doesn't try to work on bad key", {

  expect_error(trim_key(3))

})

test_that("add_key() doesn't try to work on bad key", {

  expect_error(add_key(gardner2010, 3, trim = T))
  expect_error(add_key(3, gardner2010, trim = T))

})


test_that("check_key() accepts empty keys and rejects unnamed ones", {

  empty <- list(oral = list(), sai = list(), lai = list())
  expect_true(check_key(empty))

  # keys with only some empty routes, like woods2003
  expect_true(check_key(woods2003))

  # the route lists must be named oral, sai and lai
  expect_error(check_key(list(list(), list(), list())),
               "names should be oral, sai and lai")
  expect_error(check_key(list(list(a = 1), list(b = 2), list(c = 3))),
               "names should be oral, sai and lai")

  # an empty key can be used with the other key functions
  expect_equal(suppressMessages(trim_key(empty)), empty,
               check.attributes = FALSE)
  expect_warning(merged <- suppressMessages(add_key(empty, gardner2010,
                                                    trim = FALSE)), NA)
  expect_equal(merged, gardner2010)
  expect_equal(suppressMessages(check_ap(data.frame(ap = "olanzapine"),
                                         key = empty, ap_label = "ap",
                                         route = "oral")), 1)
})

test_that("check_key() validates the lai_divisor attribute", {
  expect_true(check_key(leucht2020))
  k <- leucht2020
  attr(k, "lai_divisor") <- list("not a drug" = 12.5)
  expect_error(check_key(k), "lai_divisor")
  attr(k, "lai_divisor") <- list("paliperidone palmitate once monthly" = 0)
  expect_error(check_key(k), "lai_divisor")
  attr(k, "lai_divisor") <- list("paliperidone palmitate once monthly" = "12.5")
  expect_error(check_key(k), "lai_divisor")
})

test_that("check_key() rejects entries that would give wrong factors", {

  k <- function(oral) list(oral = oral, sai = list(), lai = list())

  # an entry with 2 values would shift the factors of the entries after it
  bad <- k(list(a = 1, b = c(2, 3), c = 10))
  expect_error(check_key(bad), "single positive number.*: b")
  expect_error(to_cpz(data.frame(ap = "c", dose = 1), "ap", "dose", key = bad),
               "single positive number")

  expect_error(check_key(k(list(a = 1, b = numeric(0)))), ": b")
  expect_error(check_key(k(list(a = NA_real_))), ": a")
  expect_error(check_key(k(list(a = 0, b = -1, c = Inf))), ": a, b, c")
  expect_error(check_key(k(list(a = list(1)))), "numeric|single")

  expect_error(check_key(k(list(5, 6))), "named")
  expect_error(check_key(k(setNames(list(5, 6), c("a", "")))), "named")

  # duplicate names are allowed only with the same factor
  expect_true(check_key(k(list(a = 2, a = 2, b = 1))))
  expect_error(check_key(k(list(a = 2, a = 3))),
               "different conversion factors for the same name: a")

  # trim_key() makes duplicates with the same factor, which are accepted
  trimmed <- suppressMessages(trim_key(gardner2010))
  expect_equal(sum(names(trimmed$lai) == "fluphenazine"), 2)
  expect_true(check_key(trimmed))

  for (key in list(gardner2010, gardner2010_withsai, leucht2016, leucht2020,
                   davis1974, woods2003, yu2023, mcadam2023)) {
    expect_true(check_key(key))
  }
})

test_that("rows with an unrecognised route are named", {

  d <- data.frame(ap = c("olanzapine", "quetiapine", "haloperidol",
                         "risperidone", "not a drug"),
                  dose = c(10, 300, 5, 4, 1),
                  route = c("Oral", "po", NA, "", "oral"), q = NA,
                  stringsAsFactors = FALSE)

  # check_ap() counts and lists them (previously it ignored them and could
  # return 0)
  expect_message(n <- check_ap(d[1:4, ], ap_label = "ap", route = "mixed",
                               route_label = "route"),
                 "route other than .*: 2, 3, 4")
  expect_equal(n, 3)
  expect_message(n <- check_ap(d, ap_label = "ap", route = "mixed",
                               route_label = "route"), "not a drug \\(oral\\)")
  expect_equal(n, 4)

  # to_cpz() and to_ap() stop, naming them, before looking up the key
  expect_error(to_cpz(d, "ap", "dose", "mixed", route_label = "route",
                      q_label = "q"), "Not valid in row\\(s\\): 2, 3, 4$")
  expect_error(to_ap(d, ap_label = "ap", dose_label = "dose",
                     route = "mixed", route_label = "route", q_label = "q"),
               "row\\(s\\): 2, 3, 4$")

  # recognised routes in any case are fine
  expect_equal(check_ap(d[1, ], ap_label = "ap", route = "mixed",
                        route_label = "route"), 0)
})

test_that("negative or infinite doses give an error", {

  d <- data.frame(ap = "olanzapine", dose = c(10, -10, NA, 0, Inf),
                  stringsAsFactors = FALSE)
  expect_error(to_cpz(d, "ap", "dose"), "negative or infinite.*row\\(s\\): 2, 5")
  expect_error(to_ap(d, ap_label = "ap", dose_label = "dose"),
               "row\\(s\\): 2, 5")

  # missing and zero doses are allowed
  expect_equal(to_cpz(d[c(1, 3, 4), ], "ap", "dose")$cpz_eq, c(300, NA, 0))
})
