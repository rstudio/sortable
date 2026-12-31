# Gallery of the example apps in inst/shiny/, published as a single app by
# scripts/deploy_gallery.R
#
# Each page load runs one example, chosen by the address:
#   /                          list of examples
#   /?app=rank_list            an example, with the gallery menu
#   /?app=rank_list&embed=1    an example without the menu, for iframes
#
# Running one example per page load means that examples can use the same input
# and output IDs. The examples come from the installed sortable package.

library(shiny)
library(sortable)
# Used by the examples. rsconnect only finds packages that are named in this file.
library(glue)
library(htmltools)
library(htmlwidgets)
library(magrittr)

tutorial_url <-
  "https://01a2cc5b-554f-6b73-add3-5264ab01d053.share.connect.posit.cloud/"

# The names are folders in inst/shiny/
menu <- list(
  "Lists" = c(
    rank_list = "Rank list",
    bucket_list = "Bucket list",
    group_list = "Linked rank lists",
    horizontal = "Horizontal list",
    custom_css = "Custom CSS"
  ),
  "Drag anything" = c(
    drag_vars_to_plot = "Drag variables to a plot",
    clone_remove = "Clone and remove items",
    shiny_tabset = "Sort tabs"
  ),
  "Update from R" = c(
    update_rank_list = "Update a rank list",
    update_bucket_list = "Update a bucket list",
    update_rank_list_ui = "Update with renderUI()",
    modules = "Shiny modules"
  )
)

# Examples that are missing from the menu still appear, under their folder name
folders <- dir(system.file("shiny", package = "sortable", mustWork = TRUE))
unlisted <- setdiff(folders, unlist(lapply(menu, names)))
if (length(unlisted) > 0) {
  menu[["Other"]] <- setNames(nm = unlisted)
}

titles <- unlist(unname(menu))

# This setting applies to the whole R process, and the modules example needs it.
# Set it before loading any example, so that all of them are built the same way.
enable_modules()

load_example <- function(name) {
  path <- system.file("shiny", name, "app.R", package = "sortable", mustWork = TRUE)
  env <- new.env(parent = globalenv())
  source(path, local = env)
  list(ui = env$ui, server = env$server)
}

apps <- lapply(setNames(nm = names(titles)), load_example)

# Returns NULL if the address does not name a known example
example_name <- function(query) {
  name <- query$app
  if (length(name) == 1 && name %in% names(titles)) name
}

example_items <- function(names, current = NULL) {
  lapply(names, function(name) {
    tags$li(
      class = if (identical(name, current)) "active",
      tags$a(href = paste0("?app=", name), titles[[name]])
    )
  })
}

external_link <- function(url, text) {
  tags$a(href = url, target = "_blank", rel = "noopener", text, .noWS = "after")
}

gallery_menu <- function(current = NULL) {
  groups <- lapply(names(menu), function(group) {
    tags$li(
      class = "dropdown",
      class = if (isTRUE(current %in% names(menu[[group]]))) "active",
      tags$a(
        href = "#",
        class = "dropdown-toggle",
        `data-toggle` = "dropdown",
        role = "button",
        group,
        tags$span(class = "caret")
      ),
      tags$ul(class = "dropdown-menu", example_items(names(menu[[group]]), current))
    )
  })

  source_link <- if (!is.null(current)) {
    tags$ul(
      class = "nav navbar-nav navbar-right",
      tags$li(external_link(
        paste0(
          "https://github.com/rstudio/sortable/blob/main/inst/shiny/",
          current, "/app.R"
        ),
        "View source"
      ))
    )
  }

  tags$nav(
    class = "navbar navbar-default navbar-static-top",
    tags$div(
      class = "container-fluid",
      tags$div(
        class = "navbar-header",
        tags$a(class = "navbar-brand", href = "?", "sortable examples")
      ),
      tags$ul(
        class = "nav navbar-nav",
        groups,
        tags$li(external_link(tutorial_url, "learnr tutorial"))
      ),
      source_link
    )
  )
}

# Shown on the front page, above the examples in each part of the menu
descriptions <- list(
  "Lists" = p(
    "Use ", code("rank_list()"), " to create a list that people can put in order. ",
    "With ", code("bucket_list()"), " you can have more than one rank list in a ",
    "single object, e.g. to ask students to classify objects into categories."
  ),
  "Drag anything" = p(
    "Use ", code("sortable_js()"), " to add drag-and-drop to any HTML element."
  ),
  "Update from R" = p(
    "Use ", code("update_rank_list()"), " and ", code("update_bucket_list()"),
    " to change a list while the app is running."
  )
)

home_page <- function() {
  docs_url <- "https://rstudio.github.io/sortable/"

  fluidPage(
    title = "sortable examples",
    img(
      src = paste0(docs_url, "logo.svg"),
      alt = "sortable package logo",
      height = 139,
      style = "float: right; margin-left: 20px;"
    ),
    h1("sortable", style = "margin-top: 0;"),
    p(
      class = "lead",
      "The ", code("sortable"), " package enables drag-and-drop behaviour in your Shiny apps."
    ),
    p(
      "It does this by exposing the functionality of the ",
      external_link("https://sortablejs.github.io/Sortable/", "SortableJS"),
      " JavaScript library as an ",
      external_link("https://www.htmlwidgets.org", "htmlwidget"),
      " in R, so you can use this in Shiny apps and widgets, ",
      code("learnr"), " tutorials as well as R Markdown."
    ),
    p(
      external_link(docs_url, "Documentation"),
      " | ",
      external_link("https://github.com/rstudio/sortable", "GitHub"),
      " | ",
      external_link("https://CRAN.R-project.org/package=sortable", "CRAN")
    ),
    h2("Examples"),
    p("Choose an example to try it. Each one has a link to its source code."),
    fluidRow(lapply(names(menu), function(group) {
      column(
        width = 4,
        h3(group),
        descriptions[[group]],
        tags$ul(example_items(names(menu[[group]])))
      )
    })),
    h3("Ranking questions in learnr"),
    p(
      "The package also has a custom ", code("learnr"), " question type, ",
      code("question_rank()", .noWS = "after"), ", for ranking questions with drag-and-drop. ",
      external_link(tutorial_url, "Try the tutorial"), "."
    )
  )
}

ui <- function(req) {
  query <- parseQueryString(req$QUERY_STRING)
  name <- example_name(query)

  if (is.null(name)) {
    return(tagList(gallery_menu(), home_page()))
  }
  if (identical(query$embed, "1")) {
    return(apps[[name]]$ui)
  }
  tagList(
    tags$head(tags$title(paste(titles[[name]], "- sortable examples"))),
    gallery_menu(name),
    apps[[name]]$ui
  )
}

server <- function(input, output, session) {
  name <- example_name(parseQueryString(isolate(session$clientData$url_search)))
  if (is.null(name)) {
    return()
  }

  # As in Shiny itself, the session argument is optional
  example_server <- apps[[name]]$server
  if ("session" %in% names(formals(example_server))) {
    example_server(input, output, session)
  } else {
    example_server(input, output)
  }
}

shinyApp(ui, server)
