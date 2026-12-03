# State transitions for one individual over one time step.
#
# Each function takes the index of one individual and the compartment of
# everyone at the start of the time step, and returns that individual's
# compartment ("S", "I" or "R") after the transition. Only individuals in the
# transition's source compartment can change.
#
# Unit tests for these are in tests/testthat/test-transitions.R.

# S -> I: a susceptible individual becomes infected through contact with
# infectious individuals.
infection_function <- function(
    index,
    prob_infection,
    contact_pairs,
    compartment
  ) {
  state <- compartment[index]

  if (state == "I") {
    return("I")
  } else if (state == "R") {
    return("R")
  } else {
    contacts_1 <- contact_pairs$second_contact[contact_pairs$first_contact == index]
    contacts_2 <- contact_pairs$first_contact[contact_pairs$second_contact == index]
    contacts <- c(contacts_1, contacts_2)

    # exclude multiple contact events between the same pair within the same
    # time step --- note we intend to look over this decision in the future
    contacted <- seq_along(compartment) %in% contacts
    infectious_contacts <- (compartment == "I") & contacted

    possible_infections <- prob_infection * infectious_contacts

    outcome <- rbinom(
      n = length(possible_infections),
      size = 1,
      prob = possible_infections
    )

    if (max(outcome) == 1) {
      state <- "I"
    }

    return(state)
  }
}

# I -> R: an infected individual recovers with their own per-time-step
# probability. `prob_recovery` is a vector with one value per individual.
#
# Options for later: a dynamic process governing infection level, or recovery
# that depends on time since infection (see #11).
recovery_function <- function(
    index,
    prob_recovery,
    compartment
  ) {

  state <- compartment[index]

  # if they are infected, make them recovered with some probability
  if (state == "I") {
    this_one_is_recovered <- runif(1, min = 0, max = 1) < prob_recovery[index]

    if (this_one_is_recovered) {
      state <- "R"
    }
  }

  # return the new compartment
  state
}

# R -> S: a recovered individual loses immunity and becomes susceptible again.
# `prob_reversion` is a single per-time-step probability, the same for everyone.
reversion_function <- function(
    index,
    prob_reversion,
    compartment
  ) {

  state <- compartment[index]

  # if they are recovered, make them susceptible with some probability
  if (state == "R") {
    this_one_is_reverted <- runif(1, min = 0, max = 1) < prob_reversion

    if (this_one_is_reverted) {
      state <- "S"
    }
  }

  # return the new compartment
  state
}
