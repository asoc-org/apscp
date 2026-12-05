test_that("new_project", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create data
  s <- simulate_spatial_data()
  w <- create_dataset_from_sf(s, cache_column = "solution2")
  g <- create_tile_from_sf(s)
  # create bbox
  bb <- sf::st_bbox(c(0, 1, 0, 1), crs = sf::st_crs(4326))
  # create cost
  cost <- new_cost(
    name = "cost",
    weight = 0.5,
    zone = "Tourism",
    layer = new_layer(
      dataset = w,
      tile = g,
      column = "feat_1",
      legend = simulate_continuous_legend(),
      provenance = simulate_provenance(),
      total = 500,
      details = "extra info"
    )
  )
  # create lock
  lock <- new_lock(
    name = "lock",
    zone = "Scientific",
    layer = new_layer(
      dataset = w,
      tile = g,
      column = "aspas",
      legend = simulate_binary_legend(),
      provenance = simulate_provenance(),
      total = 500,
      details = "extra info"
    )
  )
  # create product
  product <- new_product(
    name = "prod",
    layer = new_layer(
      column = "solution",
      total = 500,
      dataset = w,
      tile = g,
      legend = simulate_solution_legend(),
      provenance = simulate_provenance(),
      details = "extra info"
    )
  )
  # create theme
  features <- list(
    new_feature(
      name = "f1",
      zone_targets = c(0.1, 0.2, 0.3),
      zone_weights = c(0.7, 0.8, 0.1),
      zone_helds = c(0.3, 0.1, 0.05),
      themes = list(new_theme("species", "Biodiversity")),
      layer = new_layer(
        dataset = w,
        tile = g,
        column = "feat_1",
        legend = simulate_continuous_legend(),
        provenance = simulate_provenance(),
        total = 500,
        details = "extra info"
      )
    ),
    new_feature(
      name = "f2",
      zone_targets = c(0.2, 0.5, 0.1),
      zone_weights = c(1, 0.3, 0.4),
      zone_helds = c(0.4, 0.2, 0.9),
      themes = list(
        new_theme("species", "Biodiversity"),
        new_theme("species", "tourism")
      ),
      layer = new_layer(
        dataset = w,
        tile = g,
        column = "feat_2",
        legend = simulate_continuous_legend(),
        provenance = simulate_provenance(),
        total = 600,
        details = "extra info 2"
      )
    )
  )
  # create project
  x <- new_project(
    zones = c("Biodiversity", "Tourism", "Scientific"),
    bearing = 50,
    zoom = 1,
    bbox = bb,
    dataset = w,
    tiles = list(g),
    costs = list(cost),
    locks = list(lock),
    features = features,
    products = list(product),
    name = "Project 1",
    author_name = "Greg",
    author_email = "greg@gmail.com"
  )
  # run tests
  expect_r6_class(x, "Project")
  expect_message(print(x))
  expect_equal(x$tiles, list(g))
  expect_equal(x$dataset, w)
  expect_equal(x$costs, list(cost))
  expect_equal(x$locks, list(lock))
  expect_equal(x$features, features)
  expect_equal(x$products, list(product))
  expect_equal(x$solutions, list())
  expect_equal(x$name, "Project 1")
  expect_equal(x$author_name, "Greg")
  expect_equal(x$bearing, 50)
  expect_equal(x$zoom, 1)
})

test_that("methods", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  x <- simulate_project()
  # create dummy data
  new_sol <- x$solutions[[1]]
  new_sol$id <- "new_sol"
  new_lock <- x$locks[[1]]
  new_lock$id <- "new_lock"
  x$features[[1]]$id <- "feature_1"
  x$costs[[1]]$id <- "cost_1"
  new_tile_path <- simulate_pmtiles_file()
  new_tile <- new_tile(
    source_layer = "data-src", path = new_tile_path, max_zoom = 5
  )
  new_prod <- new_product(
    name = "new_prod",
    id = "new_prod",
    layer = new_layer(
      column = "solution",
      total = 500,
      dataset = x$dataset,
      tile = x$tiles[[1]],
      legend = simulate_solution_legend(),
      provenance = simulate_provenance(),
      details = "extra info"
    )
  )
  # run tests
  ## add_solution
  x$add_solution(new_sol)
  expect_true(any(vapply(x$solutions, `[[`, character(1), "id") == "new_sol"))
  ## add_lock
  x$add_lock(new_lock)
  expect_true(any(vapply(x$locks, `[[`, character(1), "id") == "new_lock"))
  ## add_product
  x$add_product(new_prod)
  expect_true(any(vapply(x$products, `[[`, character(1), "id") == "new_prod"))
  ## add_tile
  x$add_tile(new_tile)
  expect_length(x$tiles, 2)
  expect_equal(x$tiles[[2]], new_tile)
  ## get_solution
  expect_equal(x$get_solution("new_sol"), new_sol)
  ## get_lock
  expect_equal(x$get_lock("new_lock"), new_lock)
  ## get_bbox
  bb1 <- x$get_bbox(native = TRUE, expand = 1)
  bb2 <- x$get_bbox(native = FALSE, expand = 1)
  expect_type(bb1, "double")
  expect_length(bb1, 4)
  expect_type(bb2, "double")
  expect_length(bb2, 4)
  ## get_centroid
  ct1 <- x$get_centroid(native = TRUE)
  ct2 <- x$get_centroid(native = FALSE)
  expect_type(ct1, "double")
  expect_length(ct1, 2)
  expect_type(ct2, "double")
  expect_length(ct2, 2)
  ## get_project_element
  expect_s3_class(
    get_project_element(x, "cost_1"),
    "Cost"
  )
  expect_s3_class(
    get_project_element(x, "feature_1"),
    "Feature"
  )
  expect_s3_class(
    get_project_element(x, "new_sol"),
    "Solution"
  )
  expect_s3_class(
    get_project_element(x, "new_lock"),
    "Lock"
  )
  ## has_cache_object
  expect_false(x$dataset$has_pu_column("cache_solution"))
  expect_true(x$has_cache_object("cache_solution"))
  expect_false(x$has_cache_object("asdf"))
  ## set_cache_object
  v <- letters[1:5]
  x$set_cache_object("asdf", v)
  expect_equal(x$get_cache_object("asdf"), v)
})

test_that("map_project", {
  # define skips
  skip_if_missing_mapbox_token()
  skip_if_sim_deps_not_installed()
  # if needed, create tile server directory
  dir.create(
    get_golem_config("tile_server_dir"),
    showWarnings = FALSE, recursive = TRUE
  )
  # create object
  x <- simulate_project()
  tile_server_start(x)
  on.exit(tile_server_stop(), add = TRUE)
  m <- map_project(x)
  # run tests
  expect_s3_class(m, "mapboxgl")
})

test_that("simulate_project", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  x <- simulate_project()
  # run tests
  expect_true(inherits(x, "Project"))
})

test_that("serialize_object", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  d <- simulate_project()
  x <- serialize_object(d)
  # run tests
  expect_type(x, "list")
  expect_type(x$tiles, "list")
  expect_equal(x$tiles[[1]]$class, "Tile")
  expect_type(x$costs, "list")
  expect_equal(x$costs[[1]]$class, "Cost")
  expect_type(x$locks, "list")
  expect_equal(x$locks[[1]]$class, "Lock")
  expect_type(x$features, "list")
  expect_equal(x$features[[1]]$class, "Feature")
  expect_type(x$solutions, "list")
  expect_equal(x$solutions[[1]]$class, "Solution")
  expect_type(x$name, "character")
  expect_type(x$author_name, "character")
  expect_type(x$author_email, "character")
})

test_that("deserialize_object", {
  skip_if_sim_deps_not_installed()
  # create object
  x <- simulate_project()
  y <- deserialize_object(serialize_object(x), dataset = x$dataset)
  # run tests
  expect_equal(x, y)
})

test_that("read_project/write_project (YAML)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create objects
  x <- simulate_project()
  td <- tempfile()
  dir.create(td, showWarnings = FALSE, recursive = TRUE)
  path <- tempfile(tmpdir = td, fileext = ".yml")
  # write project
  write_project(x, path)
  # read project
  y <- read_project(path)
  # run tests
  file <- tools::file_path_sans_ext(basename(path))
  meta_file <- paste0(file, ".yml")
  pu_file <- paste0(file, ".gpkg.zip")
  bd_file <- paste0(file, ".boundary.rds")
  pm_file <- basename(x$tiles[[1]]$path)
  ## file were saved
  expect_true(file.exists(file.path(td, meta_file)))
  expect_true(file.exists(file.path(td, pu_file)))
  expect_true(file.exists(file.path(td, bd_file)))
  expect_true(file.exists(file.path(td, pm_file)))
  ## data imported correctly
  x1 <- serialize_object(x)
  expect_equal(
    ## note that path elements are set to NULL because the file paths
    ## should correspond to different locations
    update_named_list_elements(x1, "path", NULL),
    update_named_list_elements(serialize_object(y), "path", NULL),
    tolerance = 1e-4
  )
})

test_that("read_project/write_project (rds)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create objects
  x <- simulate_project()
  td <- tempfile()
  dir.create(td, showWarnings = FALSE, recursive = TRUE)
  path <- tempfile(tmpdir = td, fileext = ".metadata.rds")
  # write project
  write_project(x, path)
  # read project
  y <- read_project(path)
  # run tests
  file <- tools::file_path_sans_ext(basename(path))
  meta_file <- basename(path)
  pu_file <- paste0(
    tools::file_path_sans_ext(
      tools::file_path_sans_ext(
        basename(path)
      )
    ),
    ".gpkg.zip"
  )
  bd_file <- paste0(
    tools::file_path_sans_ext(
      tools::file_path_sans_ext(
          basename(path)
      )
    ),
    ".boundary.rds"
  )
  pm_file <- basename(x$tiles[[1]]$path)
  ## file were saved
  expect_true(file.exists(file.path(td, meta_file)))
  expect_true(file.exists(file.path(td, pu_file)))
  expect_true(file.exists(file.path(td, bd_file)))
  expect_true(file.exists(file.path(td, pm_file)))
  ## data imported correctly
  x1 <- serialize_object(x)
  expect_equal(
    ## note that path elements are set to NULL because the file paths
    ## should correspond to different locations
    update_named_list_elements(x1, "path", NULL),
    update_named_list_elements(serialize_object(y), "path", NULL),
    tolerance = 1e-4
  )
})

test_that("export_project (ids = NULL)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  x <- simulate_project()
  path <- tempfile(fileext = ".gpkg")
  export_project(x, path = path)
  # run tests
  expect_true(file.exists(path))
  expect_s3_class(sf::read_sf(path), "sf")
})

test_that("export_project (ids = character)", {
  # define skips
  skip_if_sim_deps_not_installed()
  # create object
  x <- simulate_project()
  pc <- list(
    x$features[[1]],
    x$features[[2]],
    x$features[[3]],
    x$locks[[1]],
    x$solutions[[1]]
  )
  path <- tempfile(fileext = ".gpkg")
  export_project(
    x, path = path,
    ids = vapply(pc, function(x) x$id, character(1))
  )
  # run tests
  expect_true(file.exists(path))
  y <- sf::read_sf(path)
  expect_s3_class(y, "sf")
  expect_setequal(
    names(y),
    c(vapply(pc, function(x) x$name, character(1)), "geom")
  )
})

test_that("read_builtin_project", {
  # create object
  x <- read_builtin_project()
  # run tests
  expect_r6_class(x, "Project")
  expect_true(
    all(file.exists(vapply(x$tiles, `[[`, character(1), "path")))
  )
})
