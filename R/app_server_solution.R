#' Sever function: solve
#'
#' Set behavior for generating a solution.
#'
#' @details
#' This object is designed to be used within `app_server()` function.
#' Within the `app_server()` function, it should be called like this:
#'
#' ```
#' eval(app_server_solution)
#' ```
#'
#' @noRd
app_server_solution <- quote({

  # define task for generating solutions
  solver_task <- ExtendedTask$new(
    function(id, name, project, settings, gap, solver, gurobi_server, verbose) {
      # if project has solution, then return prioritization based on it
      if (app_data$project$has_cache_object(id)) {
        x <- app_data$project$get_cache_object(id)
        return(
          list(
            id = id,
            name = name,
            settings = settings,
            prioritization = x,
            metrics = eval_prioritization(project, settings, x),
            cache = TRUE
          )
        )
      }
      # otherwise, generate prioritization with optimization...
      app_data$task_mirai <- mirai::mirai(
        {
          x <- try(
            solve_prioritization(
              project = project,
              settings = settings,
              gap = gap,
              solver = solver,
              gurobi_server = gurobi_server,
              verbose = verbose
            ),
            silent = !isTRUE(verbose)
          )
          list(
            id = id,
            name = name,
            prioritization = x,
            settings = settings,
            metrics = try(
              eval_prioritization(project, settings, x),
              silent = TRUE
            ),
            cache = FALSE
          )
        },
        .args = list(
          "id" = id,
          "name" = name,
          "project" = project,
          "settings" = settings,
          "gap" = gap,
          "solver" = solver,
          "gurobi_server" = gurobi_server,
          "verbose" = verbose
        )
      )
      # return task
      app_data$task_mirai
    }
  ) |> bslib::bind_task_button("solver_start_button")

  # define observer for solver settings,
  # this is triggered when the user clicks on the solve button
  observeEvent(input$solver_settings, {
    # define inputs
    req(input$solver_settings)
    # create id for solution and set as task id
    id <- hash_prioritization_settings(input$solver_settings)
    app_data$task_id <- id
    # create asynchronous task
    solver_task$invoke(
      id = id,
      name = input$solver_settings$name,
      project = app_data$project,
      settings = input$solver_settings,
      gap = get_golem_config("solver_gap"),
      solver = get_golem_config("solver_name"),
      gurobi_server = get_golem_config("solver_gurobi_server"),
      verbose = get_golem_config("verbose")
    )
  })

  # define observer for task result,
  # this is triggered when the asynchronous task has completed
  shiny::observe({
    # obtain task result
    result <- try(solver_task$result(), silent = TRUE)
    # if result has different identifier than expected, then exit observer
    if (
      inherits(result, "try-error") ||
      is.null(result) ||
      is.null(result$id) ||
      is.null(app_data$task_id) ||
      !identical(result$id, app_data$task_id)
    ) {
      return()
    }
    # if result threw an error, then display error message and exit observer
    if (
      inherits(result$prioritization, "try-error") ||
      inherits(result$metrics, "try-error")
    ) {
      ## define default error message
      error_msg <- paste(
        "Something went unexpected wrong!",
        "To resolve this, please try changing the solution settings",
        "and try again."
      )
      ## if custom error, then extract it and use for alert
      if (
        inherits(result$prioritization, "try-error") &&
        inherits(attr(result$prioritization, "condition"), "custom_error")
      ) {
        error_msg <- attr(result$prioritization, "condition")$message
      }
      ## throw error
      alert_error(text = error_msg)
      ## reset solver
      solver_reset("solver")
      ## exit observer
      return()
    }
    # if needed, cache result
    if (!isTRUE(result$cache)) {
      # define cache ids
      id1 <- paste0("s-", result$id)
      id2 <- paste0("m-", result$id)
      if (!isTRUE(app_data$project$has_cache_object(id1))) {
        app_data$project$set_cache_object(id1, result$prioritization)
      }
      if (!isTRUE(app_data$project$has_cache_object(id2))) {
        app_data$project$set_cache_object(id2, result$metrics)
      }
    }
    # if cache, then update id to avoid solutions with duplicate identifiers
    if (isTRUE(result$cache)) {
      result$id <- uuid::UUIDgenerate()
    }
    # create solution
    sol <- create_solution_from_prioritization(
      id = result$id,
      name = result$name,
      project = app_data$project,
      prioritization = result$prioritization,
      settings = result$settings,
      metrics = result$metrics
    )
    # add solution to project
    app_data$project$add_solution(sol)
    # reset state
    app_data$task_mirai <- NULL
    app_data$task_id <- NULL
    # add solution to mapper
    suppressMessages(
      mapper_add_solution(
        id = "mapper",
        map = mapgl::mapboxgl_proxy("map"),
        solution = sol,
        visible = TRUE
      )
    )
    # add solution to widgets
    summarizer_add_solution(id = "summarizer", solution = sol, show = TRUE)
    contraster_add_solution(id = "contraster", solution = sol)
    heatmapper_add_solution(id = "heatmapper", solution = sol)
    downloader_add_project_component(id = "downloader", x = sol)
    # open solution results sidebar
    sidebar_open(id = "right_sidebar", pane_id = "results_pane")
    sidebar_enable(id = "right_sidebar", pane_id = "contrast_pane")
    sidebar_enable(id = "right_sidebar", pane_id = "heatmap_pane")
    # reset solver widget
    solver_reset("solver")
  })

  # define stop button behavior
  observeEvent(input$solver_stop_button, {
    # define inputs
    req(app_data$task_mirai)
    # abort processing
    mirai::stop_mirai(app_data$task_mirai)
    # reset state
    app_data$task_mirai <- NULL
    app_data$task_id <- NULL
    # reset solver widget
    solver_reset("solver")
  })

})
