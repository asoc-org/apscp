#' @include internal.R
NULL

#' Simulate spatial data
#'
#' Simulate spatial data for conservation planning.
#'
#' @param seed `integer` value with seed for simulations. Defaults to 500.
#'
#' @return A [sf::st_sf()] object.
#'
#' @details
#' Note that simulation functions are intended to help facilitate
#' package testing and should not be used for any research purposes.
#'
#' @family simulation
#'
#' @examples
#' # simulate data
#' d <- simulate_spatial_data()
#'
#' # preview object
#' print(d)
#' @export
simulate_spatial_data <- function(seed = 500) {
  # assert dependencies available
  assertthat::assert_that(
    is_installed("prioritizr"),
    is_installed("terra"),
    assertthat::is.number(seed),
    assertthat::noNA(seed)
  )

  # run simulations with seed
  withr::with_seed(seed = seed, {
    # obtain planning unit data
    pu <- prioritizr::get_sim_pu_raster()
    fts <- prioritizr::get_sim_features()
    idx <- terra::cells(is.na(pu), 0)[[1]]

    # create simulated solutions with 3 zones
    solutions <- terra::rast(lapply(
      seq_len(5),
      function(i) {
        x <- pu * NA_real_
        x[idx] <- sample(seq(0, 6), size = length(idx), replace = TRUE)
        x
      }
    ))

    # create cached simulated solution with 3 zones
    cached_solution <- pu * NA_real_
    cached_solution[idx] <-
      sample(seq(0, 6), size = length(idx), replace = TRUE)

    # create binary layer
    binary <- pu * NA_real_
    binary[idx] <- sample(seq(0, 1), size = length(idx), replace = TRUE)

    # prepare spatial layers for dataset
    d <- c(
      prioritizr::get_sim_pu_raster(),
      fts,
      prioritizr::get_sim_locked_in_raster(),
      prioritizr::get_sim_locked_out_raster(),
      binary,
      solutions,
      cached_solution
    )
    names(d) <- c(
      "cost",
      paste0("feat_", seq_len(terra::nlyr(fts))),
      "aspas",
      "camps",
      "invasive_species",
      "solution",
      paste0("solution", seq(2, terra::nlyr(solutions))),
      "cache_solution"
    )
    terra::ext(d) <- c(-20, 20, -30, 30)
    terra::crs(d) <- "epsg:4326"

    # convert to as sf object
    d <- sf::st_as_sf(
      terra::as.polygons(
        d, values = TRUE, na.rm = TRUE, na.all = TRUE, dissolve = FALSE
      )
    )

    # handle missing cost values
    d <- d[!is.na(d$cost), , drop = FALSE]

    # set coordinate reference system
    suppressWarnings(
      d <- sf::st_set_crs(d, sf::st_crs(4326))
    )

    # set 0s to NA values for locked columns
    d$aspas[d$aspas < 0.99] <- NA_real_
    d$camps[d$camps < 0.99] <- NA_real_

    # add _index column
    d[["_index"]] <- seq_len(nrow(d))

    # return result
    d
  })
}

#' Simulate project
#'
#' Simulate a new project.
#'
#' @inheritParams simulate_spatial_data
#'
#' @return A [`Project`] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # create simulated project
#' x <- simulate_project()
#'
#' # preview object
#' print(x)
#'
#' @export
simulate_project <- function(seed = 500) {
  # assert valid argument
  assertthat::assert_that(
    assertthat::is.number(seed),
    assertthat::noNA(seed)
  )

  # run simulations with seed
  withr::with_seed(seed = seed, {
    # simulate spatial data
    d <- simulate_spatial_data(seed = seed)

    # create dataset
    dataset <- create_dataset_from_sf(d, cache_columns = "cache_solution")

    # create tile
    td <- tempdir()
    tile <- create_tile_from_sf(
      d,
      path = tempfile(tmpdir = td, fileext = ".pmtiles"),
      max_zoom = 8, verbose = FALSE
    )

    # create provenance
    provenance <- new_provenance(
      name = "Simulated", icon = "server", color = "#123456",
      description = "Data is simulated.",
      url = "https://google.com"
    )

    # create cost
    costs <- list(
      new_cost(
        name = "Tourism revenue",
        id = "cost-1",
        weight = sample(
          seq(
            from = get_golem_config("prioritization_cost_weights")[1],
            to = get_golem_config("prioritization_cost_weights")[2],
            by = get_golem_config("prioritization_cost_weights")[3]
          ),
          1L
        ),
        zone = "Tourism",
        layer = new_layer(
          dataset = dataset,
          tile = tile,
          column = "cost",
          visible = TRUE,
          legend = create_legend(d$cost, units = "USD"),
          provenance = provenance,
          total = unname(dataset$get_pu_column_total("cost"))
        )
      )
    )

    # create object
    lock1 <- new_lock(
      name = "Protected areas",
      id = "lock-1",
      zone = "Biodiversity",
      layer = new_layer(
        dataset = dataset,
        tile = tile,
        column = "aspas",
        visible = TRUE,
        legend = create_legend(
          d$aspas,
          palette = "Greens",
          units = "presence-only"
        ),
        provenance = provenance,
        total = unname(dataset$get_pu_column_total("aspas"))
      )
    )
    lock2 <- new_lock(
      name = "Field camps",
      id = "lock-2",
      zone = "Scientific",
      layer = new_layer(
        dataset = dataset,
        tile = tile,
        column = "camps",
        visible = FALSE,
        legend = create_legend(
          d$camps,
          palette = "Reds",
          units = "presence/absence"
        ),
        provenance = provenance,
        total = unname(dataset$get_pu_column_total("camps")),
        details = "These sites include castles, monuments, and churches."
      )
    )

    # create theme objects
    themes <- list(
      new_theme("Species", "Biodiversity"),
      new_theme("Iconic species", "Tourism"),
      new_theme("Medicinal species", "Scientific")
    )

    # create status values for each zone
    alloc <- c("Biodiversity" = "aspas", "Tourism" = "camps")
    s1 <- dataset$get_pu_status(zone = "Biodiversity", alloc)
    s2 <- dataset$get_pu_status(zone = "Tourism", alloc)
    s3 <- dataset$get_pu_status(zone = "Scientific", alloc)

    # create feature objects
    features <- lapply(seq_len(5), function(i) {
      new_feature(
        name = paste0("Species ", i),
        id = paste0("feature-", i),
        zone_targets = simulate_feature_zone_targets(
          seq(
            from = get_golem_config("prioritization_feature_targets")[1],
            to = get_golem_config("prioritization_feature_targets")[2],
            by = get_golem_config("prioritization_feature_targets")[3]
          ),
          3L
        ),
        zone_weights = sample(c(0, 0.5, 1), 3L, replace = TRUE),
        zone_helds = unname(
          c(
            dataset$get_pu_column_held(column = paste0("feat_", i), s1),
            dataset$get_pu_column_held(column = paste0("feat_", i), s2),
            dataset$get_pu_column_held(column = paste0("feat_", i), s3)
          ),
        ),
        themes = themes[c(1, sample(c(2, 3), 1))],
        layer = new_layer(
          dataset = dataset,
          tile = tile,
          column = paste0("feat_", i),
          visible = TRUE,
          hidden = isTRUE(i == 3),
          legend = create_legend(
            d[[paste0("feat_", i)]],
            palette = "viridis",
            units = "suitability"
          ),
          provenance = provenance,
          total = unname(dataset$get_pu_column_total(paste0("feat_", i)))
        )
      )
    })

    # create project
    out <- new_project(
      zones = c("Biodiversity", "Tourism", "Scientific"),
      bbox = sf::st_bbox(d),
      dataset = dataset,
      tiles = list(tile),
      costs = costs,
      locks = list(lock1, lock2),
      features = features,
      solutions = list()
    )

    # add solutions to project
    for (i in seq_len(5)) {
      ## simulate prioritization settings for i'th solution
      s <- simulate_prioritization_settings(out)
      ## set parameters
      n <- ifelse(i == 1, "Solution", paste0("Solution ", i))
      id <- ifelse(i == 1, "solution", paste0("sol", i))
      col <- ifelse(i == 1, "solution", paste0("solution", i))
      ## add i'th solution to project
      out$add_solution(
        new_solution(
          name = n,
          id = id,
          layer = new_layer(
            dataset = dataset,
            tile = tile,
            column = col,
            visible = TRUE,
            legend = create_solution_legend(out),
            provenance = provenance,
            total = unname(dataset$get_pu_column_total(col))
          ),
          settings = s,
          metrics = eval_prioritization(out, s, d[[col]])
        )
      )
    }

    # return project
    out
  })
}

#' Simulate continuous legend
#'
#' Simulate a legend for continuous data.
#'
#' @return A [new_continuous_legend()] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # simulate legend
#' simulate_continuous_legend()
#'
#' @export
simulate_continuous_legend <- function() {
  new_continuous_legend(
    values = c(0, 1),
    colors = c("#000000", "#DDDDDD"),
    breaks = c(0.2, 0.5, 0.8),
    labels = c("Low", "Medium", "High"),
    units = "quantile"
  )
}

#' Simulate solution legend
#'
#' Simulate a legend for solution data.
#'
#' @return A [new_categorical_legend()] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # simulate legend
#' simulate_solution_legend()
#'
#' @export
simulate_solution_legend <- function() {
  new_solution_legend(
    values = seq(1, 6),
    colors = c(
      "#000000", "#DDDDDD", "#AAAAAA",
      "#fbb4ae", "#b3cde3", "#ccebc5"
    ),
    labels = c(
      "Biodiversity locked", "Tourism locked", "Science locked",
      "Biodiversity priority", "Tourism priority", "Science priority"
    )
  )
}

#' Simulate binary legend
#'
#' Simulate a legend for binary data.
#'
#' @return A [new_categorical_legend()] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # simulate legend
#' simulate_binary_legend()
#'
#' @export
simulate_binary_legend <- function() {
  new_categorical_legend(
    values = c(0, 1),
    colors = c("#000000", "#DDDDDD"),
    labels = c("absent", "present"),
    units = "binary"
  )
}

#' Simulate provenance
#'
#' Simulate a provenance information.
#'
#' @return A [new_provenance()] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # simulate provenance
#' simulate_provenance()
#'
#' @export
simulate_provenance <- function() {
  new_provenance(
    name = "Global",
    icon = "globe",
    color = "#123456",
    description = "Data is global.",
    url = "https://google.com"
  )
}

#' Simulate PMtiles file
#'
#' Simulate a PMtiles file by creating a dummy file on disk.
#'
#' @return A `character` value with the file path.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @examples
#' # simulate PMTiles file
#' simulate_pmtiles_file()
#'
#' @export
simulate_pmtiles_file <- function() {
  # define file path
  p <- tempfile(fileext = ".pmtiles")
  # create dummy file
  writeLines("dummy file", p)
  # return path
  p
}

#' Simulate prioritization settings
#'
#' Simulate settings for [solve_prioritization()].
#'
#' @param project [new_project()] object.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @return
#' A `list` with the following elements:
#' `"features"`, `"locks"`, and `"costs"`.
#'
#' @examples
#' # simulate project
#' x <- simulate_project()
#'
#' # simulate prioritization settings
#' s <- simulate_prioritization_settings(x)
#'
#' # print settings
#' print(s)
#'
#' @export
simulate_prioritization_settings <- function(project) {
  # assert that argument is valid
  assertthat::assert_that(inherits(project, "Project"))

  # calculate constants
  nz <- length(project$zones)

  # create feature settings
  feature_settings <- do.call(
    rbind,
    lapply(project$features, function(x) {
      data.frame(
        id = rep(x$id, nz),
        name = rep(x$name, nz),
        column = rep(x$layer$column, nz),
        zone = project$zones,
        target = x$zone_targets,
        weight = x$zone_weights
      )
    })
  )

  # create lock settings
  lock_settings <- do.call(
    rbind,
    lapply(project$locks, function(x) {
      data.frame(
        id = x$id,
        name = x$name,
        column = x$layer$column,
        zone = x$zone
      )
    })
  )
  lock_settings$priority <- seq(nrow(lock_settings), 1L)

  # create cost settings
  cost_settings <- do.call(
    rbind,
    lapply(project$costs, function(x) {
      data.frame(
        id = x$id,
        name = x$name,
        column = x$layer$column,
        zone = x$zone,
        weight = 1
      )
    })
  )

  # return result
  list(
    features = feature_settings,
    locks = lock_settings,
    costs = cost_settings
  )
}

#' Simulate targets
#'
#' Simulate a set of zone target values for a feature.
#'
#' @param x `numeric` vector with options for targets.
#' Note that `x` must range between 0 and 1.
#'
#' @param n `integer` number of zones.
#'
#' @inherit simulate_spatial_data details
#'
#' @family simulation
#'
#' @return A `numeric` vector with a value for each zone.
#'
#' @noRd
simulate_feature_zone_targets <- function(x, n) {
  # assert valid arguments
  assertthat::assert_that(
    ## x
    is.numeric(x),
    assertthat::noNA(x),
    ## n
    assertthat::is.count(n),
    assertthat::noNA(n)
  )
  # prepare values
  x <- unique(c(0, x))
  # sample values
  out <- numeric(n)
  for (i in seq_len(n)) {
    ## pick value
    out[i] <- sample(x, 1L)
    ## remove values from x that would result in the sum exceeding 1
    x <- x[x + sum(out) <= 1]
  }
  ## return output
  out
}

#' Simulate cache
#'
#' Simulate a cache.
#'
#' @param x [sf::st_sf()] object.
#'
#' @param n `integer` number of solutions to create in the cache.
#'
#' @family simulation
#'
#' @return A `list` object.
#'
#' @examples
#' # simulate data
#' d <- simulate_spatial_data()
#'
#' # simulate cache
#' sim_cache <- simulate_cache(d)
#'
#' # preview cache
#' print(sim_cache)
#'
#' @export
simulate_cache <- function(x, n = 10) {
  # assert valid arguments
  assertthat::assert_that(
    ## x
    inherits(x, "sf"),
    ## n
    assertthat::is.count(n),
    assertthat::noNA(n)
  )
  # create object
  out <- list()
  idx <- which(!is.na(x))
  for (i in seq_len(n)) {
    v <- rep(NA_real_, nrow(x))
    v[idx] <- sample.int(6L, size = length(idx), replace = TRUE)
    out[[paste0("precompute_", i)]] <- compress_object(v)
  }
  # return cache
  out
}
