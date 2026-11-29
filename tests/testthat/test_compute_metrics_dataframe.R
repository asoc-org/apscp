test_that("coverage (relative)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  p <- simulate_project()
  s <- p$solutions[[1]]
  x <- compute_metrics_dataframe(s$metrics$coverage, s$settings, "relative")
  # run tests
  expect_s3_class(x, "data.frame")
})

test_that("coverage (absolute)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  p <- simulate_project()
  s <- p$solutions[[1]]
  x <- compute_metrics_dataframe(s$metrics$coverage, s$settings, "absolute")
  # run tests
  expect_s3_class(x, "data.frame")
})
