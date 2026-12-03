small_params <- function() {
  params <- default_params()
  params$individual_index <- 1:30
  params$init_compartment <- c("I", "I", rep("S", 28))
  params$n_time_steps <- 60
  params
}

test_that("compartment proportions sum to 1 at every time step", {
  set.seed(2)
  logger <- simulate(small_params())$logger

  totals <- logger$inf_prev + logger$recovered + logger$susceptible
  expect_equal(totals, rep(1, nrow(logger)))
})

test_that("logger and final state have the expected shape", {
  params <- small_params()
  set.seed(3)
  out <- simulate(params)

  expect_equal(nrow(out$logger), params$n_time_steps)
  expect_false(anyNA(out$logger))
  expect_length(out$contact_pairs, params$n_time_steps - 1)
  expect_equal(mean(out$individual_df$compartment == "I"), tail(out$logger$inf_prev, 1))
})

test_that("incidence counts new infections", {
  # with no recovery or reversion (an SI model), every change in the number
  # infectious is a new infection
  params <- small_params()
  params$p_recovery_per_day <- 0
  params$p_reversion_per_day <- 0
  n <- length(params$individual_index)

  set.seed(4)
  logger <- simulate(params)$logger

  # the first value counts everyone seeded as infectious (see the caveat in
  # simulate() about #11)
  expect_equal(logger$inf_inc[1], 2)
  expect_equal(logger$inf_inc[-1], round(diff(logger$inf_prev) * n))
})

test_that("nobody gets infected without contacts", {
  params <- small_params()
  params$n_contact_events_per_day <- 0

  set.seed(5)
  logger <- simulate(params)$logger

  expect_equal(sum(logger$inf_inc[-1]), 0)
})

test_that("mismatched initial compartments are refused", {
  params <- small_params()
  params$init_compartment <- params$init_compartment[-1]
  expect_error(simulate(params))
})
