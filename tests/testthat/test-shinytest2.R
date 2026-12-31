app_dir <- system.file("shiny/update_rank_list", package = "sortable")

# The app is idle for a moment before it shows the results, so wait for these.
# Otherwise a screenshot sometimes shows the busy indicator.
wait_for_results <- function(app) {
  app$wait_for_js(
    "document.getElementById('results').innerText.includes('\"a\" \"b\" \"c\" \"d\" \"e\"') &&
      !document.querySelector('.recalculating') &&
      !document.documentElement.classList.contains('shiny-busy')"
  )
}

test_that("{shinytest2} recording: test_update_title", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(
    variant = shinytest2::platform_variant(),
    name = "test_update_title",
    app_dir = app_dir,
    seed = 123,
    height = 945,
    width = 1619
  )
  withr::defer(app$stop())
  wait_for_results(app)
  app$expect_screenshot()
  app$click("btnUpdateRank")
  app$wait_for_js(
    "document.querySelector('.rank-list-title').innerText.includes('button 1 times')"
  )
  app$expect_screenshot()
})


test_that("{shinytest2} recording: test_change_labels", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(
    name = "test_change_labels",
    app_dir = app_dir,
    seed = 123,
    height = 945,
    width = 1619
  )
  withr::defer(app$stop())
  wait_for_results(app)
  app$expect_values(output = "results")
  app$click("btnChangeLabels")
  app$set_inputs(
    rank_list_1 = c("W", "C", "R", "F", "I"),
    allow_no_input_binding_ = TRUE,
    priority_ = "event"
  )
  app$expect_values(output = "results")
})


test_that("{shinytest2} recording: test_empty_labels", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(
    name = "test_empty_labels",
    app_dir = app_dir,
    seed = 123,
    height = 945,
    width = 1619
  )
  withr::defer(app$stop())
  wait_for_results(app)
  app$expect_values(output = "results")
  app$click("btnEmptyLabels")
  app$set_inputs(
    rank_list_1 = character(0),
    allow_no_input_binding_ = TRUE,
    priority_ = "event"
  )
  app$expect_values(output = "results")
  app$click("btnChangeLabels")
  app$set_inputs(
    rank_list_1 = c("M", "I", "Z", "W", "Q"),
    allow_no_input_binding_ = TRUE,
    priority_ = "event"
  )
  app$expect_values(output = "results")
})

