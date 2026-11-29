#' Summary table for solution
#'
#' Create a [DT::datatable()] to show summary metrics for a [new_solution].
#'
#' @param x [new_solution()] object.
#'
#' @param type `character` value indicating the type of values to return.
#' Available options include `"absolute"` and `"relative"`.
#' Defaults to `"relative"`.
#'
#' @return A [DT::datatable()] object.
#'
#' @export
solution_summary_table <- function(x, type = "relative") {
  # assert valid arguments
  assertthat::assert_that(inherits(x, "Solution"))
  # prepare metrics as data frame
  zones <- names(x$metrics$coverage$locked)
  m <- rbind(
    compute_metrics_dataframe(x$metrics$coverage, x$settings, type),
    compute_metrics_dataframe(x$metrics$performance, x$settings, type)
  )
  # return data table
  DT::datatable(
    m,
    rownames = FALSE,
    escape = FALSE,
    editable = FALSE,
    selection = "none",
    fillContainer = TRUE,
    options = list(
      ### column alignment
      columnDefs = list(list(className = "dt-left", targets = 0:1)),
      ### disable paging and enable scrolling
      extensions = "Scroller",
      options = list(
        deferRender = TRUE,
        scrollY = 200,
        scroller = TRUE
      )
    ),
    container = htmltools::tags$table(
      class = "display",
      htmltools::tags$thead(
        htmltools::tags$tr(
          htmltools::tags$th(colspan = 2, "Statistic"),
          htmltools::tags$th(colspan = length(zones), "Locked"),
          htmltools::tags$th(colspan = length(zones), "Held"),
        ),
        do.call(
          htmltools::tags$tr,
          append(
            list(htmltools::tags$th(colspan = 2, "")),
            lapply(
              rep(zones, 2),
              function(x) htmltools::tags$th(x, colspan = 2)
            )
          )
        )
      )
    )
  )
}

#' Summary table for features
#'
#' Create a [DT::datatable()] to show metrics for features held by a
#' [new_solution].
#'
#' @inheritParams solution_summary_table
#'
#' @inherit solution_summary_table return
#'
#' @return A [DT::datatable()] object.
#'
#' @export
solution_features_table <- function(x) {
  # assert valid arguments
  assertthat::assert_that(inherits(x, "Solution"))
  # prepare metrics as data frame
  m <- datasets::iris # TODO
  # return data table
  DT::datatable(
    m,
    rownames = FALSE,
    escape = FALSE,
    editable = FALSE,
    selection = "none",
    fillContainer = TRUE,
    options = list(
      ### column alignment
      columnDefs = list(list(className = "dt-left", targets = 0:1)),
      ### disable paging and enable scrolling
      extensions = "Scroller",
      options = list(
        deferRender = TRUE,
        scrollY = 200,
        scroller = TRUE
      )
    )
  )
}

#' Summary table for locks
#'
#' Create a [DT::datatable()] to show metrics for locks held by a
#' [new_solution].
#'
#' @inheritParams solution_summary_table
#'
#' @inherit solution_summary_table return
#'
#' @export
solution_locks_table <- function(x) {
  # assert valid arguments
  assertthat::assert_that(inherits(x, "Solution"))
  # prepare metrics as data frame
  m <- datasets::iris # TODO
  # return data table
  DT::datatable(
    m,
    rownames = FALSE,
    escape = FALSE,
    editable = FALSE,
    selection = "none",
    fillContainer = TRUE,
    options = list(
      ### column alignment
      columnDefs = list(list(className = "dt-left", targets = 0:1)),
      ### disable paging and enable scrolling
      extensions = "Scroller",
      options = list(
        deferRender = TRUE,
        scrollY = 200,
        scroller = TRUE
      )
    )
  )
}

#' Summary table for costs
#'
#' Create a [DT::datatable()] to show metrics for costs held by a
#' [new_solution].
#'
#' @inheritParams solution_summary_table
#'
#' @inherit solution_summary_table return
#'
#' @export
solution_costs_table <- function(x) {
  # assert valid arguments
  assertthat::assert_that(inherits(x, "Solution"))
  # prepare metrics as data frame
  m <- datasets::iris # TODO
  # return data table
  DT::datatable(
    m,
    rownames = FALSE,
    escape = FALSE,
    editable = FALSE,
    selection = "none",
    fillContainer = TRUE,
    options = list(
      ### column alignment
      columnDefs = list(list(className = "dt-left", targets = 0:1)),
      ### disable paging and enable scrolling
      extensions = "Scroller",
      options = list(
        deferRender = TRUE,
        scrollY = 200,
        scroller = TRUE
      )
    )
  )
}
