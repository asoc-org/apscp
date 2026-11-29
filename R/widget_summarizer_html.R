#' @include internal.R
NULL

#' Scaffold for a summarizer widget
#'
#' Create a HTML scaffold for a [summarizer()] widget.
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
#' @noRd
summarizer_html <- function(id, style, class, ...) {
  # HTML scaffold
  x <- htmltools::tags$div(
    id = id, class = class, style = style,
    # main widget
    htmltools::div(
      class = "summarizer-container",
      ## select input
      htmltools::tags$div(
        class = c("summarizer-header", "align-items-stretch"),
        htmltools::tags$select(
          class = "summarizer-select",
          placeholder = "Select a solution..",
          id = paste0(id, "-select")
        ),
        htmltools::tags$div(
          `data-toggle` = "tooltip",
          `data-placement` = "top",
          `data-container` = "body",
          `data-trigger` = "hover",
          title = "Open table with summary information.",
          htmltools::tags$button(
            id = paste0(id, "-show-modal"),
            `data-bs-toggle` = "modal",
            `data-bs-target` = paste0("#", id, "-modal"),
            class = c(
              "btn", "btn-primary", "btn-sm", "summarizer-show-modal"
            ),
            htmltools::tags$i(class = "fa fa-table")
          )
        )
      ),
      ## define tabset for panels
      bslib::navset_tab(
        id = paste0(id, "-tabset"),
        selected = "summary-panel",
        ### summary panel
        bslib::nav_panel(
          id = paste0(id, "-summary-panel"),
          value = "summary-panel",
          class = "summary-panel",
          title = htmltools::tags$div(
            `data-toggle` = "tooltip",
            `data-placement` = "top",
            `data-container` = "body",
            `data-trigger` = "hover",
            title = "Summary information for solution.",
            fontawesome::fa_i("clipboard-list")
          )
        ),
        ### features panel
        bslib::nav_panel(
          id = paste0(id, "-features-panel"),
          value = "features-panel",
          class = "features-panel",
          title = htmltools::tags$div(
            `data-toggle` = "tooltip",
            `data-placement` = "top",
            `data-container` = "body",
            `data-trigger` = "hover",
            title = "Information on Features for solution.",
            fontawesome::fa_i("star")
          )
        ),
        ### locks panel
        bslib::nav_panel(
          id = paste0(id, "-locks-panel"),
          value = "locks-panel",
          class = "locks-panel",
          title = htmltools::tags$div(
            `data-toggle` = "tooltip",
            `data-placement` = "top",
            `data-container` = "body",
            `data-trigger` = "hover",
            title = "Information on Locks for solution.",
            fontawesome::fa_i("lock")
          )
        ),
        ### costs panel
        bslib::nav_panel(
          id = paste0(id, "-costs-panel"),
          value = "costs-panel",
          class = "costs-panel",
          title = htmltools::tags$div(
            `data-toggle` = "tooltip",
            `data-placement` = "top",
            `data-container` = "body",
            `data-trigger` = "hover",
            title = "Information on Costs for solution.",
            fontawesome::fa_i("dollar-sign")
          )
        )
      )
    ),
    # modal
    htmltools::tags$template(
      class = "summarizer-modal-template",
      htmltools::tags$div(
        id = paste0(id, "-modal"),
        class = c("summarizer-modal", "modal"),
        tabindex = "-1",
        htmltools::tags$div(
          class = c("modal-dialog", "modal-xl", "mt-2"),
          htmltools::tags$div(
            class = "modal-content",
            ## modal-header
            htmltools::tags$div(
              class = "modal-header",
              htmltools::tags$div(
                class = "modal-menu",
                htmltools::tags$div(
                  class = c("modal-select-container"),
                  htmltools::tags$div(
                    class = c("modal-select", "modal-form"),
                    htmltools::tags$label(
                      "Select solution:",
                      class = "form-label",
                      `for` = paste0(id, "-modal-select")
                    ),
                    htmltools::tags$select(
                      id = paste0(id, "-modal-select"),
                      class = "summarizer-modal-select",
                      placeholder = "Select a solution.."
                    )
                  )
                ),
                htmltools::tags$div(
                  class = "modal-search-container",
                  ## summary table search
                  htmltools::tags$div(
                    class = c(
                      "modal-form",
                      "modal-search",
                      "modal-search-summary-panel"
                    ),
                    style = "display:flex",
                    htmltools::tags$label(
                      "Search in table:",
                      class = "form-label",
                      `for` = paste0(id, "-modal-search-summary")
                    ),
                    htmltools::tags$input(
                      id = paste0(id, "-modal-search-summary"),
                      class = c(
                        "modal-search-summary",
                        "form-control"
                      )
                    )
                  ),
                  ## features table search
                  htmltools::tags$div(
                    class = c(
                      "modal-form",
                      "modal-search",
                      "modal-search-features-panel"
                    ),
                    style = "display:none",
                    htmltools::tags$label(
                      "Search in table:",
                      class = "form-label",
                      `for` = paste0(id, "-modal-search-features")
                    ),
                    htmltools::tags$input(
                      id = paste0(id, "-modal-search-features"),
                      class = c(
                        "modal-search-features",
                        "form-control"
                      )
                    )
                  ),
                  ## locks table search
                  htmltools::tags$div(
                    class = c(
                      "modal-form",
                      "modal-search",
                      "modal-search-locks-panel"
                    ),
                    style = "display:none",
                    htmltools::tags$label(
                      "Search in table:",
                      class = "form-label",
                      `for` = paste0(id, "-modal-search-locks")
                    ),
                    htmltools::tags$input(
                      id = paste0(id, "-modal-search-locks"),
                      class = c(
                        "modal-search-locks",
                        "form-control"
                      )
                    )
                  ),
                  ## costs table search
                  htmltools::tags$div(
                    class = c(
                      "modal-form",
                      "modal-search",
                      "modal-search-costs-panel"
                    ),
                    style = "display:none",
                    htmltools::tags$label(
                      "Search in table:",
                      class = "form-label",
                      `for` = paste0(id, "-modal-search-costs")
                    ),
                    htmltools::tags$input(
                      id = paste0(id, "-modal-search-costs"),
                      class = c(
                        "modal-search-costs",
                        "form-control"
                      )
                    )
                  )
                ),
                htmltools::tags$div(
                  class = "modal-radio-container",
                  htmltools::tags$div(
                    class = c("form-check", "form-check-inline"),
                    htmltools::tags$input(
                      class = "form-check-input",
                      `data-value` = "relative",
                      type = "radio",
                      name = paste0(id, "-modal-radio"),
                      id = paste0(id, "-modal-radio-relative"),
                      checked = NA,
                      htmltools::tags$label(
                        class = "form-check-label",
                        `for` = paste0(id, "-modal-radio-relative"),
                        "Show percentages"
                      )
                    )
                  ),
                  htmltools::tags$div(
                    class = c("form-check", "form-check-inline"),
                    htmltools::tags$input(
                      class = "form-check-input",
                      `data-value` = "absolute",
                      type = "radio",
                      name = paste0(id, "-modal-radio"),
                      id = paste0(id, "-modal-radio-absolute"),
                      htmltools::tags$label(
                        class = "form-check-label",
                        `for` = paste0(id, "-modal-radio-absolute"),
                        "Show units"
                      )
                    )
                  )
                ),
                htmltools::tags$div()
              ),
              htmltools::tags$button(
                type = "button",
                class = "btn-close",
                `data-bs-dismiss` = "modal",
                `aria-label` = "Close"
              )
            ),
            ## modal-body
            htmltools::tags$div(
              class = "modal-body",
              bslib::navset_tab(
                id = paste0(id, "-modal-tabset"),
                selected = "summary-panel",
                ### summary panel
                bslib::nav_panel(
                  id = paste0(id, "-summary-panel"),
                  value = "summary-panel",
                  class = "summary-panel",
                  title = fontawesome::fa_i(
                    "clipboard-list",
                    `data-toggle` = "tooltip",
                    `data-placement` = "top",
                    `data-container` = "body",
                    `data-trigger` = "hover",
                    title = "Summary information for solution."
                  ),
                  htmltools::tags$div(class = "summary-table-container")
                ),
                ### features panel
                bslib::nav_panel(
                  id = paste0(id, "-modal-features-panel"),
                  value = "features-panel",
                  class = "features-panel",
                  title = fontawesome::fa_i(
                    "star",
                    `data-toggle` = "tooltip",
                    `data-placement` = "top",
                    `data-container` = "body",
                    `data-trigger` = "hover",
                    title = "Information on Features for solution."
                  ),
                  htmltools::tags$div(class = "features-table-container")
                ),
                ### locks panel
                bslib::nav_panel(
                  id = paste0(id, "-modal-locks-panel"),
                  value = "locks-panel",
                  class = "locks-panel",
                  title = fontawesome::fa_i(
                    "lock",
                    `data-toggle` = "tooltip",
                    `data-placement` = "top",
                    `data-container` = "body",
                    `data-trigger` = "hover",
                    title = "Information on Locks for solution."
                  ),
                  htmltools::tags$div(class = "locks-table-container")
                ),
                ### costs panel
                bslib::nav_panel(
                  id = paste0(id, "-modal-costs-panel"),
                  value = "costs-panel",
                  class = "costs-panel",
                  title = fontawesome::fa_i(
                    "dollar-sign",
                    `data-toggle` = "tooltip",
                    `data-placement` = "top",
                    `data-container` = "body",
                    `data-trigger` = "hover",
                    title = "Information on Costs for solution."
                  ),
                  htmltools::tags$div(class = "costs-table-container")
                )
              )
            )
          )
        )
      )
    )
  )

  # return HTML scaffold
  x
}
