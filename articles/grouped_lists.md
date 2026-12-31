# Using grouped rank_list and bucket_list elements

## Introduction

Imagine you have the following use case:

> I’m attempting to do something special with bucket_list() from
> sortable. I’d like to be able to input a text to subset the list of
> values to drag from.

> I have a large list of variables in my main application, and need to
> make the list shorter at times, but also provide the option to see all
> the variables when needed. In my example code, I have set the default
> subsetting text to the letter “c”, and then only variables that have
> the letter “c” in them are available to choose from. This works fine,
> except that when I change the text input for subsetting, the whole
> bucket list resets, and I have lost what I have already chosen. I’ve
> tried saving off the chosen values to a reactive value, but without
> any luck. Any help or ideas are appreciated!

To achieve this outcome, you have to link the independent rank_lists and
then use `sortable_options(group = "{GROUP}")` in the rank_list
definitions.

(You can think of bucket lists as rank lists that share the same group
value.). See
<https://rstudio.github.io/sortable/reference/sortable_options.html> for
more details.

## Demo

Choose your variable list

names(mtcars)

state.name

You can subset the input list by typing here

Drag the items in any desired bucket

to here

and also here

**Result**

input\$rank_list_1

``` shiny-text-output
```

input\$rank_list_2

``` shiny-text-output
```

input\$rank_list_3

``` shiny-text-output
```

[Powered by ![Connect Cloud by
Posit](https://cdn.connect.posit.cloud/assets/connect-cloud-reverse-v1.svg)](https://connect.posit.cloud/)

![](data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjAiIGhlaWdodD0iMjAiIHZpZXdib3g9IjAgMCAyNCAyNCIgYXJpYS1oaWRkZW49InRydWUiPjxwYXRoIGZpbGw9ImN1cnJlbnRDb2xvciIgZD0iTTE5IDYuNDEgMTcuNTkgNSAxMiAxMC41OSA2LjQxIDUgNSA2LjQxIDEwLjU5IDEyIDUgMTcuNTkgNi40MSAxOSAxMiAxMy40MSAxNy41OSAxOSAxOSAxNy41OSAxMy40MSAxMnoiIC8+PC9zdmc+)

### Source code

This is the source code:

``` r

## Example shiny app with grouped lists

library(shiny)
library(sortable)

ui <- fluidPage(
  tags$head(
    tags$style(HTML(".bucket-list-container {min-height: 350px;}"))
  ),
  fluidRow(
    column(
      width = 12,
      # choose list of variable names to send to bucket list
      radioButtons(
        inputId = "variableList",
        label   = "Choose your variable list",
        choices = c(
          "names(mtcars)" = "names(mtcars)",
          "state.name" = "state.name"
          )
      ),
      # input text to subset variable names
      textInput(
        inputId = "subsetChooseListText",
        label   = "You can subset the input list by typing here",
        value   = ""
      ),
      div(
        # class value is current default class value for container
        class = "bucket-list-container default-sortable",
        "Drag the items in any desired bucket",
        div(
          # class value is current default class value for list
          class = "default-sortable bucket-list bucket-list-horizontal",
          # need to make sure the outer div size is respected
          # use the current default flex value
          column(
            width = 4,
            uiOutput("selection_list", style = "flex:1 0 100px;")
          ),
          column(
            width = 4,
            rank_list(
              text = "to here",
              labels = list(),
              input_id = "rank_list_2",
              options = sortable_options(group = "mygroup")
            )),
          column(
            width = 4,
            rank_list(
              text = "and also here",
              labels = list(),
              input_id = "rank_list_3",
              options = sortable_options(group = "mygroup")
            )
          )
        )
      ),
      uiOutput("dragAndDropList")
    )
  ),
  fluidRow(
    column(
      width = 12,
      tags$b("Result"),
      column(
        width = 12,

        tags$p("input$rank_list_1"),
        verbatimTextOutput("results_1"),

        tags$p("input$rank_list_2"),
        verbatimTextOutput("results_2"),

        tags$p("input$rank_list_3"),
        verbatimTextOutput("results_3")
      )
    )
  )
)

server <- function(input, output) {

  # initialize reactive values
  varList <- reactive({
    req(input$variableList)
    if (input$variableList == "state.name") {
      state.name
    } else {
      names(mtcars)
    }
  })

  subsetChooseList <- reactive({
    items <- varList()
    pattern <- input$subsetChooseListText
    if (nchar(pattern) < 1) {
      return(items)
    }
    items[
      grepl(
        x = items,
        pattern = input$subsetChooseListText,
        ignore.case = TRUE
      )
    ]
  })

  output$selection_list <- renderUI({
    labels <- subsetChooseList()

    # remove already chosen items
    labels <- labels[!(
      labels %in% input$rank_list_2 |
        labels %in% input$rank_list_3
    )]
    rank_list(
      text = "Drag from here",
      labels = labels,
      input_id = "rank_list_1",
      options = sortable_options(group = "mygroup")
    )
  })

  # visual output for debugging
  output$results_1 <- renderPrint(input$rank_list_1)
  output$results_2 <- renderPrint(input$rank_list_2)
  output$results_3 <- renderPrint(input$rank_list_3)

}


shinyApp(ui, server)
```
