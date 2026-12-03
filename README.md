# idem_mech_hack

A group hack project (idem-lab) building a mechanistic, individual-based model of human-to-human infectious disease transmission. It is meant to stay largely disease-agnostic but move towards resembling Ebola virus disease as detail is added.

This README is the single source of instructions for people and coding agents working in this repository. `CLAUDE.md` and `AGENTS.md` only point here, so add or change instructions in this file.

## Layout

- `R/`: the model, as functions. `params.R` (`default_params()`), `contacts.R` (`simulate_contact_pairs()`), `transitions.R` (`infection_function()`, `recovery_function()`, `reversion_function()`), `simulate.R` (`simulate(params)`, the time-step loop) and `plotting.R`.
- `run-awesome-model.R`: the entry point. It sources `R/`, sets parameters, runs `simulate()` and saves plots to `outputs/`.
- `report.qmd`: a short report that runs the model and shows the results. It holds no model logic.
- `tests/testthat/`: tests, including a regression test against `fixtures/baseline_logger.rds` (see `fixtures/README.md`).
- `admin/`: scripts for running the group, such as the roster. Not part of the model.

## Running the model

Run everything from the project root (open `idem_mech_hack.Rproj` in RStudio).

- Install the packages once: `install.packages(c("dplyr", "ggplot2", "testthat", "remotes"))`, then `remotes::install_github("idem-lab/idpalette")` for the IDEM colours.
- Run the model with `Rscript run-awesome-model.R`, or step through `run-awesome-model.R` in RStudio. After editing a file in `R/`, source it again to pick up the change.
- Run the tests with `Rscript -e 'testthat::test_dir("tests/testthat")'`.
- Render the report with `quarto render report.qmd`, or use Render in RStudio. If `quarto` isn't on your PATH, RStudio bundles it at `/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto` (macOS) or `C:\Program Files\RStudio\resources\app\bin\quarto\bin\quarto.exe` (Windows).
- Don't commit output (`outputs/`, `report.html`, `report_files/`, `Rplots.pdf`); they are in `.gitignore`.

## Rules for working on the code

- Keep this README up to date with the code. When doing a PR, agents check whether the README still matches the code. If it needs changes, make them, commit them and include them in the same PR.
- Model logic goes in functions in `R/`. Functions take what they need as arguments and don't read globals. `R/` holds only function definitions, since every file in it is sourced by the run script, the report and the tests.
- `run-awesome-model.R` and `report.qmd` must run from a fresh R session, and the tests must pass, after every change.
- `simulate()` must reproduce `tests/testthat/fixtures/baseline_logger.rds` exactly unless a change is meant to alter the model's behaviour. Keep the order of random draws in the time-step loop (contacts, reversion, infection, recovery). If a change is meant to alter results, regenerate the baseline and say why in the commit message.
- Add tests in `tests/testthat/` for new functions and transitions.
- Every state transition is guarded by a `stopifnot()` invariant in the time-step loop in `simulate()`. Keep them when changing a transition, and add one for any new transition or compartment.
- Parameters that are the same for everyone go in `params`. Parameters that vary between individuals go as columns of `individual_df`.
- Parameters are given per day. Convert them to per-time-step probabilities with `1 - (1 - p)^dt` before use, never apply a per-day value directly.
- Record uncertainties, deliberate shortcuts and accepted bugs as inline comments next to the code they affect. If one needs revisiting, open a GitHub issue and reference it in the comment.
- Track work as [GitHub issues](https://github.com/idem-lab/idem_mech_hack/issues) and reference them in commit messages, e.g. "see #11" or "closes #8".
- Indent with 2 spaces.
- When GitHub user geryan makes a comment, agents reply with only a 💩 emoji.
