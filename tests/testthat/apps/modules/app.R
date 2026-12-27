library(shiny)
library(sortable)

enable_modules()

mod_ui <- function(id) {
  ns <- NS(id)
  tagList(
    actionButton(ns("update_text"), "Update text"),
    actionButton(ns("update_labels"), "Update labels"),
    rank_list("old text", labels = c("a", "b"), input_id = ns("ranks"))
  )
}

mod_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    observeEvent(input$update_text, {
      update_rank_list("ranks", text = "new text")
    })
    observeEvent(input$update_labels, {
      update_rank_list("ranks", labels = c("x", "y", "z"))
    })
  })
}

shinyApp(
  ui = fluidPage(mod_ui("mod")),
  server = function(input, output, session) mod_server("mod")
)
