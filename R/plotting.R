# Plots of model output, coloured with the IDEM palette from idpalette
# (install with remotes::install_github("idem-lab/idpalette")).

# One colour per compartment, picked from the 7-colour IDEM palette so the
# three are easy to tell apart: light for S, dark navy for I, teal for R.
compartment_colours <- function() {
  pal <- idpalette::idem()
  c(S = pal[[6]], I = pal[[1]], R = pal[[4]])
}

compartment_labels <- c(S = "Susceptible", I = "Infectious", R = "Recovered")

# The shared look for all model plots.
theme_awesome_model <- function() {
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = "top",
      plot.title = ggplot2::element_text(face = "bold", colour = idpalette::idem()[[1]]),
      plot.title.position = "plot"
    )
}

# Days since the start of the simulation, for each row of the logger.
logger_days <- function(logger, timestep_size = 1) {
  (seq_len(nrow(logger)) - 1) * timestep_size
}

# Proportion of the population in each compartment over time, stacked. The
# stack should fill to 1 at every time step (this is also checked in
# tests/testthat/test-simulate.R).
plot_compartments <- function(logger, timestep_size = 1) {
  df <- data.frame(
    day = rep(logger_days(logger, timestep_size), times = 3),
    compartment = factor(
      rep(c("S", "I", "R"), each = nrow(logger)),
      levels = c("S", "I", "R")
    ),
    proportion = c(logger$susceptible, logger$inf_prev, logger$recovered)
  )

  ggplot2::ggplot(df, ggplot2::aes(x = day, y = proportion, fill = compartment)) +
    ggplot2::geom_area(position = "stack") +
    ggplot2::scale_fill_manual(
      values = compartment_colours(),
      labels = compartment_labels,
      name = NULL
    ) +
    ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::scale_y_continuous(expand = c(0, 0), labels = function(x) paste0(x * 100, "%")) +
    ggplot2::labs(x = "Day", y = "Population", title = "Population by compartment") +
    theme_awesome_model()
}

# Number of new infections in each time step.
plot_incidence <- function(logger, timestep_size = 1) {
  df <- data.frame(
    day = logger_days(logger, timestep_size),
    new_infections = logger$inf_inc
  )

  ggplot2::ggplot(df, ggplot2::aes(x = day, y = new_infections)) +
    ggplot2::geom_col(fill = compartment_colours()[["I"]], width = timestep_size) +
    ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(x = "Day", y = "New infections", title = "Incidence") +
    theme_awesome_model()
}
