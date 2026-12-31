library(shiny)
library(sortable)

# Shiny adds Shiny.setInputValue() from a setTimeout() of 1ms. Delay this, so that
# the widgets always load before Shiny is ready. Otherwise the order is random.
delay_shiny <- "
  const original = window.setTimeout;
  window.setTimeout = function(fn, delay, ...args) {
    return original.call(window, fn, delay === 1 ? 200 : delay, ...args);
  };
"

shinyApp(
  ui = fluidPage(
    tags$head(tags$script(HTML(delay_shiny))),
    bucket_list(
      header = NULL,
      group_name = "bucket",
      add_rank_list(text = "From", labels = c("a", "b"), input_id = "from"),
      add_rank_list(text = "To", labels = "c", input_id = "to")
    )
  ),
  server = function(input, output, session) {}
)
