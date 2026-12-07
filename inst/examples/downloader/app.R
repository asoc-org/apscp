# load packages
library(apscp)
library(sf)
library(shiny)
library(mapgl)

# simulate project data
sim_project <- simulate_project()

# define functions
simulate_solution <- function(project) {
  # define solution index
  i <- length(project$solutions) + 1L
  # simulate solution column values
  project$dataset$set_pu_column_data(
    paste0("s", i),
    sample.int(6, project$dataset$get_n_pu(), replace = TRUE)
  )
  # simulate solution settings
  sim_settings <- simulate_prioritization_settings(project)
  # return simulated solution
  new_solution(
    name = paste("solution", i),
    id = paste0("ss", i),
    layer = new_layer(
      column = paste0("s", i),
      total = 500,
      dataset = project$dataset,
      tile = project$tiles[[1]],
      legend = simulate_solution_legend(),
      provenance = simulate_provenance(),
      details = "extra info"
    ),
    settings = sim_settings,
    metrics = eval_prioritization(
      project, sim_settings,
      project$dataset$get_pu_column_data(paste0("s", i))
    )
  )
}

# define user interface for Shiny application
ui <- bslib::page_fluid(
  add_external_resources(),
  tags$head(tags$style(".btn-default {display: block;}")),
  h4("Downloader Demo"),
  splitLayout(
    cellWidths = c("395px", "80%"),
    tagList(
      h3("Downloader"),
      htmltools::tags$div(
        downloaderOutput("downloader", height = NULL, width = NULL)
      ),
      h3("Additional controls"),
      htmltools::tags$div(
        shiny::actionButton(
          "new_solution_button", label = "Generate new solution"
        )
      )
    )
  )
)

# define server behavior for Shiny application
server <- function(input, output, session) {

  # initialize downloader
  output$downloader <- renderDownloader({
    downloader(project = sim_project)
  })

  # define observer for action button
  observeEvent(input$new_solution_button, {
    req(input$new_solution_button)
    s <- simulate_solution(sim_project)
    sim_project$add_solution(s)
    downloader_add_project_component(id = "downloader", x = s)
  })

}

# launch Shiny application
shinyApp(ui, server)
