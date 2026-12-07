# fix Shiny autoload issue
## Note that we can't actually use `golem::disable_autoload()` to achieve
## this because it creates a  "_disable_autoload.R" file which results
## violates R package conventions and means that the application cannot
## be successfully installed as an R package.
options(shiny.autoload.r = FALSE)

# ensure that renv displays installation logs
options(renv.config.install.verbose = TRUE)

# if continuous integration environment, set package compilation
if (nzchar("CI")) {
  options(install.packages.compile.from.source = "never")
}

# active renv package management
source("renv/activate.R")

# load default packages when R is run interactively
if (interactive()) {
  if (requireNamespace("devtools", quietly = TRUE)) {
    library(devtools)
  }
  if (requireNamespace("testthat", quietly = TRUE)) {
    library(testthat)
  }
}

# set default browser as google-chrome if possible
if (file.exists("/usr/bin/google-chrome")) {
  options(browser = "/usr/bin/google-chrome")
}

# define function to install Gurobi
install_gurobi <- function() {
  renv::install(
    dir(
      paste0(Sys.getenv("GUROBI_HOME"), "/R"), "^.*\\.tar\\.gz",
      full.names = TRUE
    )
  )
}
