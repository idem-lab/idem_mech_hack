# Default parameters for the model.
#
# Parameters that are the same for everyone go here. Parameters that vary
# between individuals go as columns of `individual_df` (see simulate()).
# Probabilities are per day: simulate() converts them to per-time-step
# probabilities with 1 - (1 - p)^dt.
#
# To change a parameter, get the defaults and overwrite it:
#   params <- default_params()
#   params$p_recovery_per_day <- 0.2

default_params <- function() {
  list(

    # simulation setup
    timestep_size = 1, # in days
    individual_index = 1:100,
    init_compartment = c("I", rep("S", 99)),
    n_time_steps = 365,

    # epi params
    n_contact_events_per_day = 2,
    p_infection_per_contact_event = 0.2,
    p_recovery_per_day = 0.1, # default for everyone, copied into individual_df
    p_reversion_per_day = 0.05
  )
}
