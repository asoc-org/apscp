#' Compute data frame with metrics
#'
#' Convert a `list` element with metrics for a solution to a data
#' frame.
#'
#' @param x `list` object .
#'
#' @param settings `list` object with settings.
#'
#' @inheritParams solution_summary_table
#'
#' @return A `data.frame` object.
#'
#' @export
compute_metrics_dataframe <- function(x, settings, type = "relative"
) {
  # assert valid arguments
  assertthat::assert_that(
    is.list(x),
    is.list(settings),
    assertthat::is.string(type),
    assertthat::noNA(type),
    type %in% c("relative", "absolute")
  )

  # prepare data
  zones <- names(x$locked)
  locked_data <- as.matrix(x$locked)
  held_data <- as.matrix(x$held)
  total_data <- unlist(x$total, recursive = FALSE, use.names = FALSE)

  # set column names
  colnames(locked_data) <- paste0("locked_", colnames(locked_data))
  colnames(held_data) <- paste0("held_", colnames(held_data))

  # if needed, convert to relative values
  if (identical(type, "relative")) {
    ## convert locked values
    locked_data <-
      locked_data /
      matrix(
        rep(total_data, length(zones)),
        ncol = ncol(locked_data),
        nrow = nrow(locked_data)
      )
    locked_data[] <- paste0(round(locked_data * 100, 2), "%")
    ## convert absolute values
    held_data <-
      held_data /
      matrix(
        rep(total_data, length(zones)),
        ncol = ncol(held_data),
        nrow = nrow(held_data)
      )
    held_data[] <- paste0(round(held_data * 100, 2), "%")
    ## convert total
    total_data <- "100%"
  }

  # return data framed
  cbind(
    tibble::tibble(
      name = unlist(x$name, recursive = FALSE, use.names = FALSE),
      units = unlist(x$units, recursive = FALSE, use.names = FALSE),
      total = total_data
    ),
    as.data.frame(locked_data),
    as.data.frame(held_data)
  )
}
