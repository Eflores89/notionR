#!/usr/bin/env bash
# Extra cloud-session setup, run by cloud-setup.sh.
# The cloud image has no R. Prefer installing it in the cloud environment's setup script (cached);
# this is the fallback. CRAN (cloud.r-project.org) must be in the environment's allowed domains.
if ! command -v Rscript >/dev/null 2>&1; then
  echo "[cloud-setup] installing r-base"
  SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
  $SUDO apt-get update -qq && $SUDO apt-get install -y -qq r-base r-base-dev || echo "[cloud-setup] R install failed"
fi
command -v Rscript >/dev/null 2>&1 && Rscript -e 'options(repos = "https://cloud.r-project.org"); if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes"); remotes::install_deps(dependencies = TRUE, upgrade = "never")' || true
