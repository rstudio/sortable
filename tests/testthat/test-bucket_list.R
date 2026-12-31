test_that("Can use add_rank_list", {
  z <- add_rank_list(text = "missing", labels = NULL, input_id = NULL)
  expect_s3_class(z, "add_rank_list")
})


test_that("Can create bucket_list", {

  z <- bucket_list(
    header = "This is a bucket list. You can drag items between the lists.",
    add_rank_list(
      text = "Drag from here",
      labels = c("a", "bb", "ccc")
    ),
    add_rank_list(
      text = "to here",
      labels = NULL,
      input_id = "input_to"
    )
  )
  expect_s3_class(z, "bucket_list")


  expect_error(
    bucket_list(
      # header = "This is a bucket list. You can drag items between the lists.",
      add_rank_list(
        text = "Drag from here",
        labels = c("a", "bb", "ccc")
      ),
      add_rank_list(
        text = "to here",
        labels = NULL
      )
    ),
    "must be NULL or a string"
  )

  z <- bucket_list(
    header = NA,
    add_rank_list(
      text = "Drag from here",
      labels = c("a", "bb", "ccc")
    ),
    add_rank_list(
      text = "to here",
      labels = NULL
    )
  )
  expect_s3_class(z, "bucket_list")

})

test_that("bucket_list() passes options to each rank list", {
  z <- bucket_list(
    header = "Header",
    add_rank_list(text = "From", labels = c("a", "b"), input_id = "from"),
    add_rank_list(text = "To", labels = NULL, input_id = "to"),
    group_name = "bucket",
    options = sortable_options(animation = 987)
  )
  html <- as.character(htmltools::renderTags(z)$html)

  matches <- regmatches(html, gregexpr('"animation":[0-9]+', html))[[1]]
  expect_equal(matches, rep('"animation":987', 2))
})

test_that("add_rank_list() options override bucket_list() options", {
  z <- bucket_list(
    header = "Header",
    add_rank_list(
      text = "From",
      labels = c("a", "b"),
      input_id = "from",
      options = sortable_options(animation = 987, group = "ignored")
    ),
    add_rank_list(text = "To", labels = NULL, input_id = "to"),
    group_name = "bucket",
    options = sortable_options(animation = 123)
  )
  html <- as.character(htmltools::renderTags(z)$html)

  animation <- regmatches(html, gregexpr('"animation":[0-9]+', html))[[1]]
  expect_equal(animation, c('"animation":987', '"animation":123'))
  group <- regmatches(html, gregexpr('"group":"[^"]+"', html))[[1]]
  expect_equal(group, rep('"group":"bucket"', 2))
})

test_that("bucket_list() keeps the class set in add_rank_list()", {
  z <- bucket_list(
    header = "Header",
    add_rank_list(
      text = "From",
      labels = c("a", "b"),
      input_id = "from",
      class = c("custom-1", "custom-2")
    ),
    add_rank_list(text = "To", labels = NULL, input_id = "to"),
    group_name = "bucket"
  )
  html <- as.character(htmltools::renderTags(z)$html)

  classes <- regmatches(html, gregexpr('rank-list-container [^"]+', html))[[1]]
  expect_equal(
    classes,
    c(
      "rank-list-container default-sortable column_1 custom-1 custom-2",
      "rank-list-container default-sortable column_2"
    )
  )
})

test_that("bucket_list() sets its input if it loads before Shiny is ready", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "bucket_list"))
  withr::defer(app$stop())

  expect_equal(
    app$get_value(input = "bucket"),
    list(from = c("a", "b"), to = "c")
  )
  logs <- app$get_logs()
  expect_no_match(logs$message, "setInputValue is not a function")
})
