library(shiny)
library(sortable)

# Two bucket lists that share a group, each with its own input
list_1 <- bucket_list(
  header = "Header 1",
  group_name = "shared",
  input_id = "bucket_1",
  add_rank_list(text = "1", labels = c("a", "b"), input_id = "rank_1")
)
list_2 <- bucket_list(
  header = "Header 2",
  group_name = "shared",
  input_id = "bucket_2",
  add_rank_list(text = "2", labels = "c", input_id = "rank_2")
)

# Two bucket lists that share a group and an input. The css_id is unique, but
# they still overwrite each other's input value.
list_3 <- bucket_list(
  header = "Header 3",
  group_name = "duplicate",
  css_id = "css_3",
  add_rank_list(text = "3", labels = "d", input_id = "rank_3")
)
list_4 <- bucket_list(
  header = "Header 4",
  group_name = "duplicate",
  css_id = "css_4",
  add_rank_list(text = "4", labels = "e", input_id = "rank_4")
)

shinyApp(
  ui = fluidPage(
    actionButton("update", "Update header"),
    actionButton("render", "Render again"),
    list_1,
    uiOutput("rendered"),
    list_3,
    list_4
  ),
  server = function(input, output, session) {
    # rendering a list again must not count as a duplicate
    output$rendered <- renderUI({
      input$render
      list_2
    })
    observeEvent(input$update, {
      update_bucket_list("bucket_2", header = "New header")
    })
  }
)
