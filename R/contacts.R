# Create the contact events for one time step.
#
# Returns a data frame where each row is a contact event between two
# individuals. The two columns identify the individuals in the event as "first"
# and "second" contact, though this order is arbitrary and should not be
# influential.
#
# *Acceptable bugs that may be reconsidered in future*:
# - if an individual is sampled as first and second contact, that event is
#   simply removed
# - >1 contact events between the same individuals can occur in the same time
#   step

simulate_contact_pairs <- function(
    individual_index,
    n_contact_events_per_day) {

  n_individuals <- length(individual_index)
  sample_size_contact_events <- n_contact_events_per_day * n_individuals

  first_contact <- sample(x = individual_index, size = sample_size_contact_events, replace = TRUE)
  second_contact <- sample(x = individual_index, size = sample_size_contact_events, replace = TRUE)

  keep <- first_contact != second_contact

  # at the moment this allows for multiple contact events between the same pair
  # in the same time step
  contact_pairs <- data.frame(
    first_contact = first_contact[keep],
    second_contact = second_contact[keep]
  )

  contact_pairs
}
