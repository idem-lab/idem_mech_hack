# Run the model: set parameters, simulate, plot.
#
# Run from the project root (open idem_mech_hack.Rproj in RStudio), either line
# by line or with `Rscript run-awesome-model.R`. The model's functions live in
# R/. After editing one, source that file again to pick up the change.

# load the model's functions
for (file in list.files("R", pattern = "[.]R$", full.names = TRUE)) {
  source(file)
}

# parameters: overwrite any default here, e.g.
# params$p_recovery_per_day <- 0.2
params <- default_params()

set.seed(20260604)
out <- simulate(params)

logger <- out$logger
logger

# can print contact pairs for diagnostics
# out$contact_pairs

# save plots to the outputs folder, which is not committed
dir.create("outputs", showWarnings = FALSE)

compartments_plot <- plot_compartments(logger, params$timestep_size)
incidence_plot <- plot_incidence(logger, params$timestep_size)

ggplot2::ggsave("outputs/compartments.png", compartments_plot, width = 8, height = 4.5, dpi = 150, bg = "white")
ggplot2::ggsave("outputs/incidence.png", incidence_plot, width = 8, height = 4.5, dpi = 150, bg = "white")

# show them too when running interactively
if (interactive()) {
  print(compartments_plot)
  print(incidence_plot)
}

# Estimated lunches Gerry took while this script was being written: at least 1.
