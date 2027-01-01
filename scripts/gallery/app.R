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

# Shown above each example, except when it is embedded in a vignette
about <- list(
  rank_list = p(
    "Drag the items to put them in order. The result below each list shows the value that ",
    "your app receives. The tabs show three ways to drag: one item at a time, several ",
    "selected items together, or swapping two items."
  ),
  bucket_list = p(
    "Drag items between the two lists, for example to sort them into categories. ",
    "The results show the items in each list, and in the bucket list as a whole."
  ),
  group_list = p(
    "These are three separate rank lists that share a group, so you can drag items between ",
    "them. Type in the text box to filter the first list. The items that you already moved ",
    "to the other lists stay there."
  ),
  horizontal = p(
    "A rank list can be horizontal or vertical. Both lists have the same items, ",
    "and you can sort each list separately."
  ),
  custom_css = p(
    "This is a normal rank list with its own colours. The app adds a CSS class to the list, ",
    "and a few CSS rules for that class."
  ),
  drag_vars_to_plot = p(
    "Drag one variable to the x box and one to the y box, to draw a scatter plot of the ",
    code("mtcars"), " data. To change the plot, drag a variable back to the list and ",
    "choose another one."
  ),
  clone_remove = p(
    "Drag a letter from the first list, and a copy moves while the original stays in place. ",
    "The box ", strong("To here"), " accepts at most three items. ",
    "To delete a copy, drag it to ", strong("Remove item", .noWS = "after"), "."
  ),
  shiny_tabset = p(
    "Drag the tabs ", strong("Plot", .noWS = "after"), ", ", strong("Summary"), " and ",
    strong("Table"), " to change their order. This is an ordinary Shiny app, with one line ",
    "of code added to make the tabs sortable."
  ),
  update_rank_list = p(
    "The buttons change the list while the app is running. They set a new title, replace the ",
    "items with random letters, sort the items, or remove them all. You can still drag the ",
    "items yourself."
  ),
  update_bucket_list = p(
    "The buttons change the header, add an item to the left list, or move the last item from ",
    "the right list to the left one. The title of each list shows how many items it has, ",
    "and changes when you drag items."
  ),
  update_rank_list_ui = p(
    "Drag the column names to change the order of the columns in the table. ",
    "If you choose other data, the app creates a new list with ",
    code("renderUI()", .noWS = "after"), "."
  ),
  modules = p(
    "This app uses the same Shiny module twice. Each copy has its own list, buttons and ",
    "result, and changing one doesn't affect the other."
  )
)

example_intro <- function(name) {
  tags$div(
    class = "container-fluid",
    style = "margin-bottom: 20px;",
    tags$div(
      style = "max-width: 50em;",
      h1(titles[[name]], style = "margin-top: 0; font-size: 30px;"),
      about[[name]]
    ),
    tags$hr(style = "margin: 15px 0 0;")
  )
}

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
    example_intro(name),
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
