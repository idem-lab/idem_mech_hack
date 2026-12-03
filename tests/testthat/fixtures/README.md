# Test fixtures

`baseline_logger.rds` is the `logger` data frame from `workflow_outline.qmd` at
commit 068ce8f, before the restructure out of the notebook (see #13). It was
made by running the notebook from a fresh R session (R 4.6.2) with its fixed
seed, `set.seed(20260604)`:

```sh
Rscript -e 'source(knitr::purl("workflow_outline.qmd", output = tempfile(fileext = ".R"), quiet = TRUE)); saveRDS(logger, "baseline_logger.rds")'
```

Two runs gave identical output. The restructure must reproduce it exactly with
`identical()`, which needs the random draws in the same order every time step:
contacts, then reversion, then infection, then recovery.

Regenerate it only for a deliberate change to the model's behaviour, and say
why in the commit message.
