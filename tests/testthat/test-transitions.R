# Person 1 is infectious, 2 susceptible, 3 recovered, 4 susceptible.
compartment <- c("I", "S", "R", "S")
# person 2 contacts the infectious person 1; person 4 contacts only person 3
contacts <- data.frame(first_contact = c(1, 4), second_contact = c(2, 3))

infect <- function(index, prob) {
  infection_function(index, prob_infection = prob, contact_pairs = contacts, compartment = compartment)
}

test_that("infection only moves susceptible people with an infectious contact", {
  expect_equal(infect(2, prob = 1), "I")
  expect_equal(infect(2, prob = 0), "S")
  # contact with a recovered person can't infect
  expect_equal(infect(4, prob = 1), "S")
  # infectious and recovered people don't change
  expect_equal(infect(1, prob = 1), "I")
  expect_equal(infect(3, prob = 1), "R")
})

test_that("recovery only moves infectious people to recovered", {
  everyone_recovers <- rep(1, 4)
  expect_equal(recovery_function(1, prob_recovery = everyone_recovers, compartment = compartment), "R")
  expect_equal(recovery_function(1, prob_recovery = rep(0, 4), compartment = compartment), "I")
  expect_equal(recovery_function(2, prob_recovery = everyone_recovers, compartment = compartment), "S")
  expect_equal(recovery_function(3, prob_recovery = everyone_recovers, compartment = compartment), "R")
})

test_that("recovery uses each person's own probability", {
  all_infected <- rep("I", 4)
  probs <- c(1, 0, 1, 0)
  states <- vapply(1:4, recovery_function, character(1), prob_recovery = probs, compartment = all_infected)
  expect_equal(states, c("R", "I", "R", "I"))
})

test_that("reversion only moves recovered people to susceptible", {
  expect_equal(reversion_function(3, prob_reversion = 1, compartment = compartment), "S")
  expect_equal(reversion_function(3, prob_reversion = 0, compartment = compartment), "R")
  expect_equal(reversion_function(1, prob_reversion = 1, compartment = compartment), "I")
  expect_equal(reversion_function(2, prob_reversion = 1, compartment = compartment), "S")
})
