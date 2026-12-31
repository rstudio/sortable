# Dynamically updating a rank_list element

## Introduction

This app demonstrates how to dynamically update a
[`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md)

## Modify a rank list

Update rank list title

Change labels

Sort labels

Empty labels

## Exercise

Change the order

a

b

c

d

e

``` shiny-text-output
```

[Powered by ![Connect Cloud by
Posit](https://cdn.connect.posit.cloud/assets/connect-cloud-reverse-v1.svg)](https://connect.posit.cloud/)

![](data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAiIGhlaWdodD0iMjAiIHZpZXdib3g9IjAgMCAyNCAyNCIgYXJpYS1oaWRkZW49InRydWUiPjxwYXRoIGZpbGw9ImN1cnJlbnRDb2xvciIgZD0iTTE5IDYuNDEgMTcuNTkgNSAxMiAxMC41OSA2LjQxIDUgNSA2LjQxIDEwLjU5IDEyIDUgMTcuNTkgNi40MSAxOSAxMiAxMy40MSAxNy41OSAxOSAxOSAxNy41OSAxMy40MSAxMnoiIC8+PC9zdmc+)

## Full example

And the full code:

## A dynamic number of rank lists

To change the number of rank lists in a
[`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md),
create the bucket list inside
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html). Make a list
of
[`add_rank_list()`](https://rstudio.github.io/sortable/reference/add_rank_list.md)
specifications, and pass this to
[`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md)
with `!!!`.

This app also saves the items every time they change, and restores them
when the app starts again.

``` r

## Example shiny app with a dynamic number of rank lists, that restores the
## items when the app starts again

library(shiny)
library(sortable)

# This file is deleted when R closes, and shared by everyone who uses the app.
# In your own app, use permanent storage, and save the items for each user.
ranks_file <- file.path(tempdir(), "ranks.rds")

load_ranks <- function() {
  if (file.exists(ranks_file)) {
    readRDS(ranks_file)
  } else {
    list(items = c("a", "b", "c", "d"), list_1 = NULL, list_2 = NULL)
  }
}

# The ui is a function, so that each new session loads the saved lists
ui <- function(request) {
  fluidPage(
    numericInput("n", "Number of lists", value = length(load_ranks()) - 1, min = 1),
    uiOutput("bucket_list"),
    verbatimTextOutput("results")
  )
}

server <- function(input, output, session) {

  output$bucket_list <- renderUI({
    req(input$n >= 1)
    list_ids <- paste0("list_", seq_len(input$n))

    # Keep the current items. If a list is removed, move its items to the first list.
    ranks <- isolate(input$ranks)
    if (is.null(ranks)) ranks <- load_ranks()
    removed <- setdiff(names(ranks), c("items", list_ids))
    items <- c(ranks$items, unlist(ranks[removed], use.names = FALSE))

    rank_lists <- lapply(list_ids, function(id) {
      add_rank_list(text = id, labels = ranks[[id]], input_id = id)
    })

    bucket_list(
      header = "Drag the items to any of the lists",
      group_name = "ranks",
      orientation = "horizontal",
      add_rank_list(text = "Drag from here", labels = items, input_id = "items"),
      # Use !!! to pass a list of rank lists
      !!!rank_lists
    )
  })

  observeEvent(input$ranks, saveRDS(input$ranks, ranks_file))

  output$results <- renderPrint(str(input$ranks))
}

shinyApp(ui, server)
```
