test_that("simulate() reproduces the logger from the original qmd exactly", {
  # See fixtures/README.md for where the baseline came from and when it may be
  # regenerated.
  baseline <- readRDS(test_path("fixtures", "baseline_logger.rds"))

  set.seed(20260604)
  out <- simulate(default_params())

  expect_identical(out$logger, baseline)
})
