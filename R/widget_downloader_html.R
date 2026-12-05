#' @include internal.R
NULL

#' Scaffold for a downloader widget
#'
#' Create a HTML scaffold for a [downloader()] widget.
#'
#' @param id `character` value with HTML identifier for the widget.
#'
#' @param style Object passed to `htmltools::tags$div()`.
#'
#' @param class Object passed to `htmltools::tags$div()`.
#'
#' @param ... Additional arguments passed to a `htmltools::tags$div()`.
#'
#' @return A `shiny.tag` object.
#'
#' @family downloader
#'
#' @noRd
downloader_html <- function(id, style, class, ...) {
  htmltools::tags$div(
    id = id, class = class, style = style,
    htmltools::div(
      class = "downloader-container",
      htmltools::div(
        htmltools::tags$label(
          class = "form-label",
          "Select data to download:"
        ),
        htmltools::tags$select(
          id = paste0(id, "_select"),
          class = c("downloader-select", "form-select"),
          placeholder = "Select data..",
          multiple = NA
        )
      ),
      htmltools::tags$div(
        class = "downloader-button-container",
        htmltools::tags$button(
          class = c(
            "btn", "btn-primary", "btn-disabled", "downloader-button"
          ),
          type = "button",
          disabled = NA,
          onclick = sprintf(
            "document.getElementById('%s').click();",
            paste0(id, "_button")
          ),
          "Download data"
        ),
        htmltools::tags$div(
          # style = "display: none",
          style = "visibility: hidden; position: absolute;",
          shiny::downloadLink(
            outputId = paste0(id, "_button"),
            enabled = TRUE
          )
        )
      )
    )
  )
}
