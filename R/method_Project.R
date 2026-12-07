#' @include internal.R class_Project.R
NULL

#' Read project
#'
#' Import project data.
#'
#' @param path `character` file path for metadata file.
#'
#' @return A [`Project`] object.
#'
#' @family io
#'
#' @examples
#' # find file path for built-in project
#' path <- system.file(
#'   "extdata", "antarctic-peninsula.metadata.rds",
#'   package = "apscp"
#' )
#'
#' # import project
#' x <- read_project(path)
#'
#' # preview project
#' print(x)
#'
#' @export
read_project <- function(path) {
  # assert that arguments are valid
  assertthat::assert_that(
    assertthat::is.string(path),
    assertthat::noNA(path),
    assertthat::is.readable(path)
  )

  # import metadata
  if (endsWith(path, ".yml")) {
    l <- yaml::read_yaml(path)
  } else if (endsWith(path, ".metadata.rds")) {
    l <- readRDS(path)
  } else {
    # nocov start
    rlang::abort("`path` must have a .yml or .metadata.rds file extension.")
    # nocov end
  }

  # validate yaml metadata
  assertthat::assert_that(
    assertthat::has_name(l, "name"),
    assertthat::has_name(l, "author_name"),
    assertthat::has_name(l, "author_email"),
    assertthat::has_name(l, "dataset_paths"),
    assertthat::has_name(l$dataset_paths, "pu_path"),
    assertthat::has_name(l$dataset_paths, "boundary_path"),
    assertthat::has_name(l, "tiles"),
    assertthat::has_name(l, "features"),
    assertthat::has_name(l, "costs"),
    assertthat::has_name(l, "locks"),
    msg = "`path` is not a valid project metadata file."
  )

  # normalize paths to save directory as metadata path
  pu_path <- file.path(dirname(path), l$dataset_paths$pu_path)
  boundary_path <- file.path(dirname(path), l$dataset_paths$boundary_path)
  cache_path <- file.path(dirname(path), l$dataset_paths$cache_path)

  # import dataset
  d <- read_dataset(
    pu_path = pu_path, boundary_path = boundary_path, cache_path = cache_path,
    dataset_dir = tempfile()
  )

  # set dataset paths to NULL because they are not a parameter of new_project
  l$dataset_paths <- NULL

  # if needed, create tile directory
  dir.create(
    get_golem_config("tile_server_dir"),
    showWarnings = FALSE, recursive = TRUE
  )

  # copy the tile files to the tile directory
  file.copy(
    file.path(dirname(path), vapply(l$tiles, `[[`, "path", 1)),
    file.path(get_golem_config("tile_server_dir")),
    overwrite = FALSE
  )

  # return object
  ## note we set global option so that the directory name for tile paths
  ## is specified based on the directory name where the YAML file is found
  withr::with_options(
    list("apscp.project.io" = TRUE),
    withr::with_dir(
      get_golem_config("tile_server_dir"),
      deserialize_object(l, d)
    )
  )
}

#' Write project
#'
#' Export project data.
#'
#' @param x [`Project`] object.
#'
#' @param path `character` file path for metadata file.
#'
#' @return An invisible `TRUE` indicating success.
#'
#' @family io
#'
#' @examples
#' # find file path for built-in project
#' path <- system.file(
#'   "extdata", "antarctic-peninsula.metadata.rds",
#'   package = "apscp"
#' )
#'
#' # import project
#' x <- read_project(path)
#'
#' # preview project
#' print(x)
#'
#' # save project to temporary file
#' write_project(x, tempfile(fileext = ".metadata.rds"))
#'
#' @export
write_project <- function(x, path) {
  # assert that arguments are valid
  assertthat::assert_that(
    ## project
    inherits(x, "Project"),
    ## path
    assertthat::is.string(path),
    assertthat::noNA(path),
    dir.exists(dirname(path))
  )
  assertthat::assert_that(
    endsWith(path, ".yml") || endsWith(path, ".metadata.rds"),
    msg = "`path` must have a .yml or .metadata.rds file extension."
 )

  # define file paths for datasets
  path_no_ext <- tools::file_path_sans_ext(path)
  if (endsWith(path_no_ext, ".metadata")) {
    path_no_ext <- substr(
      path_no_ext,
      1L, nchar(path_no_ext) - nchar(".metadata")
    )
  }
  pu_path <- paste0(path_no_ext, ".gpkg.zip")
  boundary_path <- paste0(path_no_ext, ".boundary.rds")
  cache_path <- paste0(path_no_ext, ".cache.rds")

  # save dataset
  write_dataset(x$dataset, pu_path, boundary_path, cache_path)

  # serialize project
  ## note we set global option so that only the base file name is
  ## stored in the serialized tile objects
  l <- withr::with_options(
    list("apscp.project.io" = TRUE),
    serialize_object(x)
  )

  # assign dataset paths
  l$dataset_paths <- list(
    pu_path = basename(pu_path),
    boundary_path = basename(boundary_path),
    cache_path = basename(cache_path)
  )

  # copy tile files to new directory
  lapply(x$tiles, function(x) {
    file.copy(
      x$path,
      to = file.path(dirname(path), basename(x$path)),
      overwrite = TRUE
    )
  })

  # save metadata
  if (endsWith(path, ".yml")) {
    yaml::write_yaml(l, file = path)
  } else {
    saveRDS(l, path)
  }

  # return success
  invisible(TRUE)
}

#' Read builtin project
#'
#' Import builtin project data for the Antarctic Peninsula.
#'
#' @return A [new_project()] object.
#'
#' @family io
#'
#' @examples
#' # import project
#' x <- read_builtin_project()
#'
#' # preview project
#' print(x)
#'
#' @export
read_builtin_project <- function() {
  # find path by looking for YAML file
  path <- dir(
    system.file("extdata", package = "apscp"),
    pattern = "^.*\\.yml$",
    full.names = TRUE
  )
  # if can't find YAML file, look for RDS file
  if (identical(length(path), 0L)) {
    path <- dir(
      system.file("extdata", package = "apscp"),
      pattern = "^.*\\.metadata\\.rds$",
      full.names = TRUE
    )
  }
  # if can't find path, throw error
  assertthat::assert_that(
    identical(length(path), 1L),
    file.exists(path),
    msg = "Can't find builtin project."
  )
  # return object
  read_project(path)
}

#' Map project
#'
#' Create a map to display the project.
#'
#' @param x [new_project()] object.
#'
#' @param ... arguments passed to [mapgl::mapboxgl()].
#'
#' @return A [mapgl::mapboxgl()] object.
#'
#' @family mapping
#'
#' @examplesIf interactive()
#' # find file path for built-in project
#' path <- system.file(
#'   "extdata", "antarctic-peninsula.metadata.rds",
#'   package = "apscp"
#' )
#'
#' # import project
#' x <- read_project(path)
#'
#' # preview project
#' print(x)
#'
#' # create interactive map for project data
#' map <- map_project(x)
#'
#' # display map
#' print(map)
#' @export
map_project <- function(x, ...) {
  # assert valid arguments
  assertthat::assert_that(inherits(x, "Project"))

  # initialize map
  bounds <- x$get_bbox(native = FALSE)
  m <- mapgl::mapboxgl(
    center = x$get_centroid(native = FALSE),
    bearing = x$bearing,
    zoom = x$zoom,
    projection = "lambertConformalConic",
    parallels = c(bounds[2], bounds[4]),
    ...
  )

  # add underlay for planning region
  m <- mapgl::add_fill_layer(
    m,
    id = "bbox",
    source = sf::st_as_sf(sf::st_as_sfc(x$get_bbox(native = FALSE))),
    fill_color = "#bdbdbd",
    fill_opacity = 0.2
  )

  # add tiles
  for (i in seq_along(x$tiles)) {
    m <- mapgl_add_source(m, x$tiles[[i]])
  }

  # add project components
  ## solutions
  if (length(x$solutions) > 0) {
    for (i in seq(length(x$solutions), 1L)) {
      if (isTRUE(x$solutions[[i]]$layer$visible)) {
        m <- mapgl_add_layer(m, x$solutions[[i]])
      }
    }
  }
  ## locks
  for (i in seq(length(x$locks), 1L)) {
    if (isTRUE(x$locks[[i]]$layer$visible)) {
      m <- mapgl_add_layer(m, x$locks[[i]])
    }
  }
  ## costs
  for (i in seq(length(x$costs), 1L)) {
    if (isTRUE(x$costs[[i]]$layer$visible)) {
      m <- mapgl_add_layer(m, x$costs[[i]])
    }
  }
  ## features
  for (i in seq(length(x$features), 1L)) {
    if (isTRUE(x$features[[i]]$layer$visible)) {
      m <- mapgl_add_layer(m, x$features[[i]])
    }
  }

  # return object
  m
}

#' Export project
#'
#' Write a geogackage to disk that conains data from a project.
#'
#' @inheritParams write_project
#'
#' @param path `character` file path to save the geopackage file.
#' Note that `path` must have a `.zip` or `.gpkg` file extension.
#'
#' @param ids `character` vector of identifiers for project components
#' to save (e.g., [new_feature()], [new_lock()], [new_cost()],
#' [new_solution()], or [new_product()] objects). Defaults
#' `NULL` such that data for all project components are saved.
#'
#' @return An invisible `TRUE`.
#'
#' @family io
#' @export
export_project <- function(x, path, ids = NULL) {
  # assert valid arguments
  assertthat::assert_that(
    inherits(x, "Project"),
    assertthat::is.string(path),
    assertthat::noNA(path),
    endsWith(path, ".gpkg")
  )

  # define file path to save geopackage
  temp_dir <- tempfile()
  dir.create(temp_dir, showWarnings = FALSE, recursive = TRUE)
  temp_path <- paste0(temp_dir, "/", basename(path))

  # identify project components to retain
  pc <-
    list(x$features, x$locks, x$costs, x$solutions, x$products) |>
    unlist(recursive = FALSE)
  if (!is.null(ids)) {
    pc <- Filter(function(x) x$id %in% ids, pc)
  }

  assertthat::assert_that(
    length(pc) > 0,
    msg = "`ids` does not contain any recognized project components."
  )

  # prepare display names and column names
  display_names <- vapply(pc, function(x) x$name, character(1))
  column_names <- vapply(pc, function(x) x$layer$column, character(1))

  # create geopackage with selected fields
  sf::gdal_utils(
    util = "vectortranslate",
    source = x$dataset$pu_path,
    destination = temp_path,
    options = c(
      "-f", "GPKG",
      "-sql", paste0(
        "SELECT ",
        paste(
          paste0("\"", column_names, "\" AS \"", display_names, "\""),
          collapse = ", "
        ),
        ", geom FROM ",
        x$dataset$pu_db_table
      )
    )
  )

  # move file to desired file path
  if (file.exists(path)) unlink(path, force = TRUE) # nocov
  file.rename(temp_path, path)

  # return success
  invisible(TRUE)
}

#' Get project element
#'
#' Get a [new_feature()], [new_cost()], [new_lock()], or [new_solution()]
#' object from a project.
#'
#' @return An object.
#'
#' @noRd
get_project_element <- function(project, id) {
  # assert valid object
  assertthat::assert_that(
    inherits(project, "Project"),
    assertthat::is.string(id),
    assertthat::noNA(id)
  )
  # search for object
  i <- which(vapply(project$features, `[[`, character(1), "id") == id)
  if (identical(length(i), 1L)) {
    return(project$features[[i]])
  }
  i <- which(vapply(project$costs, `[[`, character(1), "id") == id)
  if (identical(length(i), 1L)) {
    return(project$costs[[i]])
  }
  i <- which(vapply(project$locks, `[[`, character(1), "id") == id)
  if (identical(length(i), 1L)) {
    return(project$locks[[i]])
  }
  i <- which(vapply(project$solutions, `[[`, character(1), "id") == id)
  if (identical(length(i), 1L)) {
    return(project$solutions[[i]])
  }
  # if couldn't find element, then return error
  cli::cli_abort(paste0("Couldn't find element `", id, "` in project.")) # nocov
}
