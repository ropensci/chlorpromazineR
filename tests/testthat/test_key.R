# chlorpromazineR package
# See README.md
# test_key.R

context("checking key manipulation functions")

test_that("trim_key() works with gardner2010 data", {

  trimmed <- trim_key(gardner2010_withsai)

  original_sai <-  c("chlorpromazine hcl", "clotiapine injectable", 
                     "fluphenazine hcl", "haloperidol lactate", "loxapine hcl")

  expected_sai <- c("chlorpromazine", "clotiapine", "fluphenazine", 
                    "haloperidol", "loxapine")

  original_lai <- c("clopenthixol decanoate", "flupenthixol decanoate",  
                    "fluphenazine decanoate", "fluphenazine enanthate", 
                    "fluspirilene")

  expected_lai <- c("clopenthixol", "flupenthixol", "fluphenazine", 
                    "fluphenazine", "fluspirilene")

  expect_equal(names(gardner2010_withsai$sai)[1:5], original_sai)
  expect_equal(names(trimmed$sai)[1:5], expected_sai)
  expect_equal(names(gardner2010_withsai$lai)[1:5], original_lai)
  expect_equal(names(trimmed$lai)[1:5], expected_lai)
})

test_that("add_key() works with gardner2010 and leucht2016", {

  merged <- add_key(gardner2010, leucht2016, trim=TRUE)

  expect_equal(merged$oral$haloperidol, gardner2010$oral$haloperidol)
  expect_equal(merged$oral$tiapride, leucht2016$oral$tiapride)

  expect_warning(add_key(gardner2010, leucht2016, trim=FALSE))

})

test_that("add_key() keeps the base value for other spellings of a drug", {

  expect_message(merged <- add_key(gardner2010, leucht2016, trim = TRUE),
                 "flupentixol \\(as flupenthixol\\)")

  # the added key's spellings are not added as separate entries
  expect_false(any(c("flupentixol", "tiotixene", "periciazine") %in%
                     names(merged$oral)))
  expect_false("flupentixol" %in% names(merged$lai))

  # both spellings give the base (gardner2010) value
  oral <- data.frame(ap = c("flupenthixol", "flupentixol", "thiothixene",
                            "tiotixene", "pericyazine", "periciazine"),
                     dose = 1, stringsAsFactors = FALSE)
  expect_equal(to_cpz(oral, "ap", "dose", key = merged)$cpz_eq,
               rep(c(gardner2010$oral$flupenthixol,
                     gardner2010$oral$thiothixene,
                     gardner2010$oral$pericyazine), each = 2))

  lai <- data.frame(ap = c("flupenthixol", "flupentixol"), dose = 40,
                    q = 14, stringsAsFactors = FALSE)
  expect_equal(to_cpz(lai, "ap", "dose", "lai", key = merged,
                      q_label = "q")$cpz_eq, c(600, 600))

  # drugs only in the added key are still added
  expect_equal(merged$oral$tiapride, leucht2016$oral$tiapride)
})

test_that("has_long_name() does as it says", {

  expect_equal(has_long_name(gardner2010), TRUE)
  expect_equal(has_long_name(gardner2010_withsai), TRUE)
  expect_equal(has_long_name(leucht2016), FALSE)
    
})

test_that("included keys are valid format", {
  expect_equal(check_key(gardner2010), TRUE)
  expect_equal(check_key(gardner2010_withsai), TRUE)
  expect_equal(check_key(leucht2016), TRUE)
  expect_equal(check_key(davis1974), TRUE)
  expect_equal(check_key(woods2003), TRUE)
  expect_equal(check_key(yu2023), TRUE)
})

test_that("yu2023 reproduces Table 1 of Yu et al. 2023 (acute mania)", {
  # doses equivalent to 1 mg/day olanzapine, weighted mean analyses
  olz_eq <- c(haloperidol = 0.68, risperidone = 0.32, paliperidone = 0.60,
              ziprasidone = 8.00, quetiapine = 41.46, aripiprazole = 1.65,
              asenapine = 1.23, cariprazine = 0.53, brexpiprazole = 0.22)
  expect_setequal(names(yu2023$oral), c("olanzapine", names(olz_eq)))
  expect_equal(yu2023$oral$olanzapine, 30)
  d <- data.frame(ap = names(olz_eq), dose = unname(olz_eq),
                  stringsAsFactors = FALSE)
  out <- to_ap(d, convert_to_ap = "olanzapine", ap_label = "ap",
               dose_label = "dose", key = yu2023)
  expect_equal(out$ap_eq, rep(1, length(olz_eq)))
  expect_equal(out$cpz_eq, rep(30, length(olz_eq)))
  expect_length(yu2023$sai, 0)
  expect_length(yu2023$lai, 0)
})
