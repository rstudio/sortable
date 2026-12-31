test_that( "sortable_js makes a htmlwidget ", {
  expect_s3_class( sortable_js( "" ), "htmlwidget" )
  expect_s3_class( sortable_js( "" ), "sortable" )
})

test_that( "sortable_js height and width", {
  # by default sortable_js should be 0 height and width
  #  since intended to be used to provide dependencies
  #  and pass config options
  expect_equal( sortable_js( "" )$width, 0 )
  expect_equal( sortable_js( "" )$height, 0 )
  # however, someone might want to override height/width
  expect_equal( sortable_js( "", width = 100 )$width, 100 )
  expect_equal( sortable_js( "", height = 100 )$height, 100 )
})

test_that( "css_id and options passed as expected", {
  expect_identical( sortable_js( "an_id" )$x$css_id, "an_id" )
  expect_identical(
    sortable_js(
      "an_id",
      options = sortable_options(
        group = "name",
        sort = FALSE,
        disabled = FALSE
      )
    )$x,
    list(
      css_id = "an_id",
      options = modifyList(
        default_sortable_options(),
        sortable_options(
          group = "name",
          sort = FALSE,
          disabled = FALSE
        )
      )
    )
  )
})

test_that("widgets load the sortable package when they are used in a new process", {
  # R loads a namespace if it restores a function that belongs to it
  hook <- sortable_js("id")$preRenderHook
  expect_type(hook, "closure")
  expect_equal(environmentName(topenv(environment(hook))), "sortable")

  # the hook does not change the widget, and users can still set their own
  widget <- sortable_js("id")
  expect_identical(hook(widget), widget)
  own_hook <- function(x) x
  expect_identical(sortable_js("id", preRenderHook = own_hook)$preRenderHook, own_hook)
})

test_that("widgets work in a shiny app object that doesn't load sortable", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  # shinytest2 saves this app, and runs it in a new process. Nothing else in the app
  # must load sortable. The functions in a test belong to the sortable namespace, so
  # change the environment of the server function.
  server <- function(input, output, session) {}
  environment(server) <- globalenv()

  app <- shinytest2::AppDriver$new(
    shiny::shinyApp(
      ui = shiny::fluidPage(
        rank_list(text = "Ranks", labels = c("a", "b"), input_id = "ranks"),
        shiny::tags$ul(id = "list", shiny::tags$li("c"), shiny::tags$li("d")),
        sortable_js(
          css_id = "list",
          options = sortable_options(onLoad = sortable_js_capture_input("items"))
        )
      ),
      server = server
    )
  )
  withr::defer(app$stop())

  expect_equal(app$get_value(input = "ranks"), c("a", "b"))
  expect_equal(app$get_value(input = "items"), c("c", "d"))
})

test_that("sortable_js is not a figure", {
  # Quarto scales figures by their height and width, but these are zero, so this
  # stopped documents from rendering
  expect_false(sortable_js("id")$sizingPolicy$knitr$figure)
})
