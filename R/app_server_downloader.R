#' Sever function: downloader
#'
#' Set behavior for initializing the application.
#'
#' @details
#' This object is designed to be used within `app_server()` function.
#' Within the `app_server()` function, it should be called like this:
#'
#' ```
#' eval(app_server_initialize)
#' ```
#'
#' @noRd
app_server_downloader <- quote({

  # initialize widget
  output$downloader <- renderDownloader({
    suppressMessages(downloader(project = app_data$project))
  })

  # force widget to render when not visible
  shiny::outputOptions(
    output, "downloader",
    suspendWhenHidden = FALSE, priority = 1
  )

  # define handler for downloader button
  output$downloader_button <- shiny::downloadHandler(
    filename = function() {
      get_golem_config("download_filename")
    },
    content = function(file) {
      shiny::req(input$downloader_settings)
      # create temporary file for saving geopackage
      td <- tempfile()
      dir.create(td, showWarnings = FALSE, recursive = TRUE)
      on.exit(unlink(td, recursive = TRUE, force = TRUE), add = TRUE)
      path <- paste0(
        td, "/",
        tools::file_path_sans_ext(get_golem_config("download_filename")),
        ".gpkg"
      )
      # if needed, append .zip to file
      if (!endsWith(file, ".zip")) {
        file <- paste0(file, ".zip")
      }
      # save project data to temporary directory
      export_project(
        x = app_data$project,
        path = path,
        ids = input$downloader_settings
      )
      # compress data in zip file
      withr::with_dir(
        td,
        archive::archive_write_files(file, basename(path), format = "zip")
      )
    },
    contentType = "application/zip"
  )
})
