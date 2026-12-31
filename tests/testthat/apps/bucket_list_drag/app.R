library(shiny)
library(sortable)

# use mouse events instead of native drag-and-drop, so that a test can drag items
options <- function(...) sortable_options(forceFallback = TRUE, animation = 0, ...)

max_2 <- htmlwidgets::JS("function(to) { return to.el.children.length < 2; }")
not_to_blocked <- htmlwidgets::JS("function(evt) { return evt.to.id !== 'blocked'; }")

shinyApp(
  ui = fluidPage(
    bucket_list(
      header = NULL,
      group_name = "limits",
      options = options(),
      add_rank_list("From", labels = c("a", "b", "c"), input_id = "from"),
      add_rank_list(
        "At most 2",
        labels = "x",
        input_id = "max_2",
        options = sortable_options(group = list(put = max_2))
      ),
      add_rank_list(
        "Nothing",
        labels = "y",
        input_id = "none",
        options = sortable_options(group = list(put = FALSE))
      )
    ),
    bucket_list(
      header = NULL,
      group_name = "clones",
      options = options(group = list(pull = "clone")),
      add_rank_list("From", labels = c("d", "e"), input_id = "clone_from"),
      add_rank_list("To", labels = "z", input_id = "clone_to")
    ),
    bucket_list(
      header = NULL,
      group_name = "moves",
      options = options(onMove = not_to_blocked),
      add_rank_list("From", labels = c("f", "g"), input_id = "move_from"),
      add_rank_list("Blocked", labels = "v", input_id = "blocked"),
      add_rank_list("Allowed", labels = "w", input_id = "allowed")
    )
  ),
  server = function(input, output, session) {}
)
