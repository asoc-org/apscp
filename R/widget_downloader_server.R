#' @include internal.R
NULL

#' Add project component to downloader widget
#'
#' Add a project component to a [downloader()]
#' widget.
#'
#' @param id `character` value with identifier for [downloader()] widget.
#'
#' @param x [new_solution()], [new_lock()], or [new_product()] object.
#'
#' @inheritParams sidebar_open
#'
#' @family downloader
#'
#' @inherit downloader examples
#'
#' @export
downloader_add_project_component <- function(
  id, x, session = shiny::getDefaultReactiveDomain()
) {
  # assert valid arguments
  assertthat::assert_that(
    assertthat::is.string(id),
    assertthat::noNA(id),
    inherits(x, c("Solution", "Lock", "Product"))
  )
  # pass data to widget
  session$sendCustomMessage(
    "downloader:addProjectComponent",
    list(
      id = id,
      x = list(id = x$id, name = x$name, class = class(x)[[1]])
    )
  )
}
