test_that("modules are enabled by default, and users can opt out", {
  withr::defer(enable_modules())
  expect_true(is_modules_enabled())
  expect_equal(as_rank_list_id("one"), "one-rank-list")
  expect_equal(as_bucket_list_id("one"), "one-bucket-list")

  enable_modules(FALSE)
  expect_false(is_modules_enabled())
  expect_equal(as_rank_list_id("one"), "rank-list-one")
  expect_equal(as_bucket_list_id("one"), "bucket-list-one")

  enable_modules()
  expect_true(is_modules_enabled())
  expect_equal(as_rank_list_id("one"), "one-rank-list")
})

test_that("the startup message announces the change and links to troubleshooting", {
  expect_message(.onAttach(), "modules by default", class = "packageStartupMessage")
  expect_message(.onAttach(), "shiny_modules.html#troubleshooting", fixed = TRUE)
})

test_that("update functions send messages to the container id", {
  withr::defer(enable_modules())
  sent_to <- function(update, ...) {
    id <- NULL
    session <- list(sendInputMessage = function(inputId, message) id <<- inputId)
    update("one", ..., session = session)
    id
  }

  enable_modules(FALSE)
  expect_equal(sent_to(update_rank_list, text = "new"), "rank-list-one")
  expect_equal(sent_to(update_bucket_list, header = "new"), "bucket-list-one")

  enable_modules()
  expect_equal(sent_to(update_rank_list, text = "new"), "one-rank-list")
  expect_equal(sent_to(update_bucket_list, header = "new"), "one-bucket-list")
})

test_that("update_rank_list() updates text inside a module", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "modules"))
  withr::defer(app$stop())

  app$click("mod-update_text", wait_ = FALSE)
  app$wait_for_idle()
  expect_equal(
    app$get_text("#mod-ranks-rank-list .rank-list-title"),
    "new text"
  )
})

test_that("update_rank_list() updates labels inside a module", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "modules"))
  withr::defer(app$stop())
  expect_equal(app$get_value(input = "mod-ranks"), c("a", "b"))

  app$click("mod-update_labels", wait_ = FALSE)
  app$wait_for_idle()
  expect_equal(app$get_text("#mod-ranks .rank-list-item"), c("x", "y", "z"))
  expect_equal(app$get_value(input = "mod-ranks"), c("x", "y", "z"))
})

test_that("update functions work after enable_modules(FALSE)", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "modules_disabled"))
  withr::defer(app$stop())

  app$click("update", wait_ = FALSE)
  app$wait_for_js("document.querySelector('#ranks .rank-list-item').innerText === 'x'")
  expect_equal(app$get_text("#rank-list-ranks .rank-list-title"), "new text")
  expect_equal(app$get_text("#ranks .rank-list-item"), c("x", "y", "z"))
  expect_match(app$get_text("#bucket-list-buckets"), "new header")
})

test_that("modules example app updates only its own rank list", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")
  skip_if_not_installed("magrittr")

  app <- shinytest2::AppDriver$new(system.file("shiny/modules", package = "sortable"))
  withr::defer(app$stop())

  app$click("rl2-btnUpdateRank", wait_ = FALSE)
  app$click("rl2-btnEmptyLabels", wait_ = FALSE)
  app$wait_for_idle()
  expect_match(
    app$get_text("#rl2-rank_list_1-rank-list .rank-list-title"),
    "You pressed the update button"
  )
  expect_length(app$get_value(input = "rl2-rank_list_1"), 0)
  expect_equal(app$get_value(input = "rl1-rank_list_1"), letters[1:5])
})
