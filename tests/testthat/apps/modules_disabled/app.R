library(shiny)
library(sortable)

enable_modules(FALSE)

ui <- fluidPage(
  actionButton("update", "Update"),
  rank_list("old text", labels = c("a", "b"), input_id = "ranks"),
  bucket_list(
    "old header",
    add_rank_list("from", labels = "a", input_id = "from"),
    group_name = "buckets"
  )
)

server <- function(input, output, session) {
  observeEvent(input$update, {
    update_rank_list("ranks", text = "new text", labels = c("x", "y", "z"))
    update_bucket_list("buckets", header = "new header")
  })
}

shinyApp(ui, server)
