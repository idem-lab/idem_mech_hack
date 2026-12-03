test_that("contact pairs are between two different individuals in the population", {
  set.seed(1)
  pairs <- simulate_contact_pairs(individual_index = 1:50, n_contact_events_per_day = 3)

  expect_named(pairs, c("first_contact", "second_contact"))
  expect_true(all(pairs$first_contact != pairs$second_contact))
  expect_true(all(c(pairs$first_contact, pairs$second_contact) %in% 1:50))
  # self-contacts are dropped, so there are at most n_contact_events_per_day * n
  expect_lte(nrow(pairs), 3 * 50)
})
