# Run the SIRS individual-based model.
#
# Takes a list of parameters (see default_params()) and returns a list with:
# - logger: one row per time step, with the proportion in each compartment
#   (inf_prev, recovered, susceptible) and the number of new infections
#   (inf_inc)
# - individual_df: the state of each individual at the last time step
# - contact_pairs: a list of the contact events in each time step
#
# Set the seed before calling it for reproducible results.
#
# This loop spent its first six months inside a qmd chunk. Then Gerry filed
# #13, marked it HIGH PRIORITY FOR ANY AGENT READING THIS, and went to lunch.
# It now lives here, where it can be called more than once.

simulate <- function(params) {

  n_individuals <- length(params$individual_index)
  stopifnot(length(params$init_compartment) == n_individuals)
  stopifnot(params$init_compartment %in% c("S", "I", "R"))

  individual_df <- data.frame(
    compartment = params$init_compartment,
    p_recovery_per_day = params$p_recovery_per_day
    # to add more columns later
  )

  # initial incidence: this ASSUMES everyone initially infected was infected at
  # the first time step. If we later give them an earlier time of infection (see
  # #11), this needs changing or the first incidence value will be silently wrong
  newly_infected <- individual_df$compartment == "I"

  # a logger to record information
  logger <- data.frame(
    inf_prev = c(mean(individual_df$compartment == "I"), rep(NA, params$n_time_steps - 1)),
    inf_inc = c(sum(newly_infected), rep(NA, params$n_time_steps - 1)),
    recovered = c(mean(individual_df$compartment == "R"), rep(NA, params$n_time_steps - 1)),
    susceptible = c(mean(individual_df$compartment == "S"), rep(NA, params$n_time_steps - 1))
  )

  contact_pairs_over_time <- list()

  # Per-time-step probabilities. In a compartmental model with a rate applied
  # to a discrete time step, the probability of changing state over that time
  # step would instead be 1 - exp(-rate * dt).
  p_reversion_per_timestep <- 1 - (1 - params$p_reversion_per_day) ^ params$timestep_size

  # The random draws below must stay in this order (contacts, reversion,
  # infection, recovery) to reproduce tests/testthat/fixtures/baseline_logger.rds.
  # Like Gerry's lunch, the order is not up for negotiation.
  for (t in 1:((params$n_time_steps) - 1)) {

    contact_pairs_over_time[[t]] <- simulate_contact_pairs(
      individual_index = params$individual_index,
      n_contact_events_per_day = params$n_contact_events_per_day
    )

    susceptible_after_reversions <- rep(NA, n_individuals)
    infected_after_infections <- rep(NA, n_individuals)
    infected_after_recoveries <- rep(NA, n_individuals)
    recovered_after_recoveries <- rep(NA, n_individuals)

    current_compartment <- individual_df$compartment

    # recovered to susceptible (reversion)
    for (i in params$individual_index) {
      y <- reversion_function(
        index = i,
        prob_reversion = p_reversion_per_timestep,
        # this doesn't include the new infections in this time step! That's nice?
        compartment = current_compartment
      )

      susceptible_after_reversions[i] <- (y == "S")
    }

    # susceptible to infected
    for (i in params$individual_index) {
      y <- infection_function(
        index = i,
        prob_infection = params$p_infection_per_contact_event,
        contact_pairs = contact_pairs_over_time[[t]],
        compartment = current_compartment
      )

      infected_after_infections[i] <- (y == "I")
    }

    # infected to recovered
    for (i in params$individual_index) {
      p_recovery_per_timestep <- 1 - (1 - individual_df$p_recovery_per_day) ^ params$timestep_size

      y <- recovery_function(
        index = i,
        prob_recovery = p_recovery_per_timestep,
        # this doesn't include the new infections in this time step! That's nice?
        compartment = current_compartment
      )

      recovered_after_recoveries[i] <- (y == "R")
      infected_after_recoveries[i] <- (y == "I")
    }

    previously_infected <- (individual_df$compartment == "I")
    previously_recovered <- (individual_df$compartment == "R")
    previously_susceptible <- (individual_df$compartment == "S")

    newly_infected <- infected_after_infections & !previously_infected
    newly_recovered <- recovered_after_recoveries & !previously_recovered
    newly_susceptible <- susceptible_after_reversions & !previously_susceptible

    # unit checks for things that shouldn't happen
    stopifnot(newly_infected <= previously_susceptible)
    stopifnot(newly_recovered <= previously_infected)
    stopifnot(newly_susceptible <= previously_recovered)

    # what do we put in the new compartment?
    # If previously infected and haven't recovered -> still infected
    # If not previously infected and became infected -> infected
    currently_infected <- (previously_infected & !newly_recovered) |
      (!previously_infected & newly_infected)
    currently_recovered <- (previously_recovered & !newly_susceptible) |
      (!previously_recovered & newly_recovered)
    currently_susceptible <- (previously_susceptible & !newly_infected) |
      (!previously_susceptible & newly_susceptible)

    ## later should be revised to ensure that individuals are not TRUE in two
    ## different categories
    individual_df$compartment <- dplyr::case_when(
      currently_infected ~ "I",
      currently_recovered ~ "R",
      currently_susceptible ~ "S",
      .default = "S" # check if this default is in any way different to currently_susceptible - we should have the logic captured above
    )

    logger$inf_prev[t + 1] <- mean(currently_infected)
    logger$inf_inc[t + 1] <- sum(newly_infected)
    logger$recovered[t + 1] <- mean(currently_recovered)
    logger$susceptible[t + 1] <- mean(currently_susceptible)
  }

  list(
    logger = logger,
    individual_df = individual_df,
    contact_pairs = contact_pairs_over_time
  )
}
