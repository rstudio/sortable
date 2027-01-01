# Using \`sortable\` with \`shiny\` modules

## Summary

You can use `sortable` with `shiny` modules without any setup.

This is a breaking change in `sortable` 0.7.0, because it changes the
HTML IDs of the containers of lists. Most apps keep working without any
changes. Your app is only affected if your own CSS, JavaScript or tests
use the old IDs.

If something stopped working after you updated `sortable`, see
[Troubleshooting](#troubleshooting). To keep the old IDs, add this line
of code directly after
[`library(sortable)`](https://rstudio.github.io/sortable/):

``` r

enable_modules(FALSE)
```

## Introduction

Modules provide a way to create reusable components in `shiny`
applications. When working with modules, using the correct namespace of
input and output IDs is crucial.

Due to an early design decision, `sortable` did not fully support
`shiny` modules in versions up to 0.5.0. In version 0.6.0 you could opt
in to module support by calling
[`enable_modules()`](https://rstudio.github.io/sortable/reference/modules.md).
Since version 0.7.0, module support is on by default.

## Using `sortable` in a module

Use [`NS()`](https://rdrr.io/pkg/shiny/man/NS.html) for the `input_id`
in the UI of the module, as for any other input. In the server of the
module, use the ID without the namespace:

``` r

library(shiny)
library(sortable)

rank_ui <- function(id) {
  ns <- NS(id)
  tagList(
    rank_list("Change the order", labels = letters[1:3], input_id = ns("ranks")),
    actionButton(ns("reset"), "Reset"),
    verbatimTextOutput(ns("result"))
  )
}

rank_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    output$result <- renderPrint(input$ranks)

    observeEvent(input$reset, {
      update_rank_list("ranks", labels = letters[1:3])
    })
  })
}

ui <- fluidPage(rank_ui("one"), rank_ui("two"))

server <- function(input, output, session) {
  rank_server("one")
  rank_server("two")
}

shinyApp(ui, server)
```

## What changed

In `shiny` modules, element IDs are automatically namespaced using a
prefix followed by a dash. For example, if you create a module with ID
`mymodule` and an input with ID `myinput`, `shiny` will create an ID
like `mymodule-myinput`.

Previously, `sortable` also added a prefix to the ID of the container of
a list, which was incompatible with this approach. It now adds a suffix
instead:

| Function | Old ID | New ID |
|----|----|----|
| [`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md) | `rank-list-myid` | `myid-rank-list` |
| [`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md) | `bucket-list-myid` | `myid-bucket-list` |

The following have not changed:

- The IDs of inputs, e.g. `input$myid`
- The ID of the list inside the container, which is the `css_id`,
  e.g. `#myid`
- CSS classes, e.g. `.rank-list-container` and `.rank-list-item`

## Troubleshooting

### Is this the cause of my problem?

Code that uses an old ID usually doesn’t give an error. It just stops
having an effect, for example:

- Your custom style of a list has disappeared.
- Your JavaScript, or a package such as `shinyjs`, no longer changes,
  shows or hides a list.
- A `shinytest2` test can’t find a list.

To find out if the change of IDs is the cause, add
`enable_modules(FALSE)` directly after
[`library(sortable)`](https://rstudio.github.io/sortable/), and restart
R. If this fixes the problem, your code uses an old ID. If not, the
cause is something else.

Choosing your own `input_id` or `css_id` in
[`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md)
or
[`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md)
is not a problem by itself.

### Find and update the old IDs

Search all files of your app, including `.css` and `.js` files, for
`rank-list-` and `bucket-list-`. Ignore CSS classes, such as
`.rank-list-item`, because these have not changed. Then move the prefix
to the end of the ID:

| Where | Old code | New code |
|----|----|----|
| CSS | `#rank-list-myid {color: red;}` | `#myid-rank-list {color: red;}` |
| JavaScript | `document.getElementById("rank-list-myid")` | `document.getElementById("myid-rank-list")` |
| `shinyjs` | `hide("rank-list-myid")` | `hide("myid-rank-list")` |
| Tests | `app$get_text("#rank-list-myid")` | `app$get_text("#myid-rank-list")` |

Here, `myid` is the `css_id` of the list. Unless you set it, this is the
same as the `input_id`. For a
[`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md),
the default `input_id` is the `group_name`.

If you can’t find the ID, right-click the list in your browser and
select *Inspect*, to see the ID of the container.

### My app already calls `enable_modules()`

Your app continues to work, and its IDs don’t change. You can remove
this line.

## Keeping the old IDs

To disable module support, and keep the IDs of earlier versions, call
this before you create any lists:

``` r

enable_modules(FALSE)
```

This applies to all lists in the R session. The functions
[`update_rank_list()`](https://rstudio.github.io/sortable/reference/update_rank_list.md)
and
[`update_bucket_list()`](https://rstudio.github.io/sortable/reference/update_bucket_list.md)
then don’t work inside modules.

To check if module support is enabled:

``` r

is_modules_enabled()
```
