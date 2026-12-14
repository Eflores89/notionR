# notionR

An R package that wraps the Notion API: create, modify and download Notion databases and pages
from R. Published on CRAN (version in `DESCRIPTION`, history in `NEWS.md`), with its
documentation site on GitHub Pages (from the `gh-pages` branch) at www.enelmargen.org/notionR.

How work is done here (issue → branch → merge into `main`, docs in every commit) is in
`.claude/rules/solo-workflow.md`, which loads automatically. The docs are the roxygen comments
(which generate `man/`), `README.md` and `NEWS.md`.

## Commands

| For | Run |
|---|---|
| Install dependencies | `Rscript -e 'install.packages("remotes"); remotes::install_deps(dependencies = TRUE)'` |
| Regenerate docs | `Rscript -e 'devtools::document()'` (after changing roxygen comments) |
| Check before every merge | `R CMD build . && R CMD check --no-manual notionR_*.tar.gz` (no errors or warnings) |

## Deploy

Merging into `main` releases nothing. A CRAN release is the owner's call: bump `Version`, update
`NEWS.md` and `cran-comments.md`, then submit with `devtools::release()`. The docs site is
rebuilt into `gh-pages` separately.

## Cloud sessions

R is not preinstalled in cloud sessions; the cloud environment's setup script installs it. Tests
and examples that call the Notion API need a token; skip them without one.

## Guardrails

- **Don't break the exported API.** Function names and arguments in `NAMESPACE` are used by other
  people's scripts; deprecate before removing.
- **Edit the roxygen comments, not `man/*.Rd`.** `README.md` says it is generated from
  `README.Rmd`, but that file isn't in the repo: edit `README.md` directly.
- Never commit a Notion token, including in examples or vignettes.

## Language

Everything is in English.
