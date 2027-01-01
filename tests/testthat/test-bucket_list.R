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

test_that("bucket_list() uses group_name for the input and css id by default", {
  add <- add_rank_list(text = "From", labels = "a", input_id = "from")
  render <- function(...) {
    as.character(htmltools::renderTags(bucket_list(header = NULL, add, ...))$html)
  }

  for (html in list(
    render(group_name = "grp"),
    render(group_name = "grp", input_id = NULL)
  )) {
    expect_match(html, 'id="grp-bucket-list"', fixed = TRUE)
    expect_match(html, "grp:sortablejs.bucket_list", fixed = TRUE)
  }
})

test_that("bucket_list() input_id sets the input and css id, but not the group", {
  add <- add_rank_list(text = "From", labels = "a", input_id = "from")
  render <- function(...) {
    z <- bucket_list(header = NULL, add, group_name = "grp", input_id = "input", ...)
    as.character(htmltools::renderTags(z)$html)
  }

  html <- render()
  expect_match(html, 'id="input-bucket-list"', fixed = TRUE)
  expect_match(html, "input:sortablejs.bucket_list", fixed = TRUE)
  expect_match(html, '"group":"grp"', fixed = TRUE)

  html <- render(css_id = "css")
  expect_match(html, 'id="css-bucket-list"', fixed = TRUE)
  expect_match(html, "input:sortablejs.bucket_list", fixed = TRUE)
})

test_that("bucket_list() checks input_id", {
  add <- add_rank_list(text = "From", labels = "a", input_id = "from")
  expect_error(
    bucket_list(header = NULL, add, group_name = "grp", input_id = 1),
    "input_id is not a string"
  )
})

test_that("bucket lists in the same group can have separate inputs", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "bucket_list_group"))
  withr::defer(app$stop())

  expect_equal(app$get_value(input = "bucket_1"), list(rank_1 = c("a", "b")))
  expect_equal(app$get_value(input = "bucket_2"), list(rank_2 = "c"))

  app$click("update", wait_ = FALSE)
  app$wait_for_idle()
  expect_equal(
    app$get_text(".bucket-list-header"),
    c("Header 1", "New header", "Header 3", "Header 4")
  )
})

test_that("bucket lists that share an input give one warning in each console", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "bucket_list_group"))
  withr::defer(app$stop())
  app$click("render", wait_ = FALSE)
  app$wait_for_idle()

  logs <- app$get_logs()
  is_warning <- grepl("Duplicate bucket_list() input", logs$message, fixed = TRUE)
  browser <- logs$message[is_warning & logs$location == "chromote"]
  r <- logs$message[is_warning & logs$location == "shiny"]

  expect_length(browser, 1)
  expect_match(browser, '"duplicate" is set by', fixed = TRUE)
  expect_match(browser, "(1) rank_3; (2) rank_4", fixed = TRUE)
  expect_length(r, 1)
  expect_match(r, "input$duplicate is set by", fixed = TRUE)
  expect_match(r, "(1) rank_3; (2) rank_4", fixed = TRUE)
  # the containers have unique ids, so shiny must not find duplicates
  expect_no_match(logs$message, "Duplicate input ID", fixed = TRUE)
})

# the format of the value that the browser sends for one input
duplicate <- function(input, lists = list("from1, to1", "from2, to2")) {
  list(input = input, lists = lists)
}

test_that("warn_duplicate_input() names the input and the rank lists", {
  withr::defer(sortable_env$duplicate_inputs <- NULL)
  sortable_env$duplicate_inputs <- NULL

  expect_warning(
    warn_duplicate_input(list(duplicate("one"))),
    "Duplicate bucket_list() input: input$one is set by",
    fixed = TRUE
  )
  expect_warning(
    warn_duplicate_input(list(duplicate("two"))),
    "(1) from1, to1; (2) from2, to2.",
    fixed = TRUE
  )
  # not a valid name after $
  expect_warning(
    warn_duplicate_input(list(duplicate("mod-one"))),
    'input[["mod-one"]] is set by',
    fixed = TRUE
  )
})

test_that("warn_duplicate_input() warns once for each input", {
  withr::defer(sortable_env$duplicate_inputs <- NULL)
  sortable_env$duplicate_inputs <- NULL
  one <- duplicate("one")
  two <- duplicate("two")

  expect_warning(warn_duplicate_input(list(one)), "input$one", fixed = TRUE)
  expect_no_warning(warn_duplicate_input(list(one)))
  # the browser sends all duplicates so far
  expect_warning(warn_duplicate_input(list(one, two)), "input$two", fixed = TRUE)
  expect_no_warning(warn_duplicate_input(list(one, two)))
})

test_that("warn_duplicate_input() does not trust values from the browser", {
  withr::defer(sortable_env$duplicate_inputs <- NULL)
  sortable_env$duplicate_inputs <- NULL

  for (bad in list(NULL, "a", 1, list(1, "a", NULL), list(duplicate(1)),
                   list(duplicate(list("a"))), list(duplicate(c("a", "b"))))) {
    expect_no_warning(warn_duplicate_input(bad))
  }

  # line breaks are escaped, so that they can't add lines to the log
  get_message <- function(...) {
    conditionMessage(expect_warning(warn_duplicate_input(list(duplicate(...)))))
  }
  message <- get_message("a\nb")
  expect_no_match(message, "\n", fixed = TRUE)
  message <- get_message("a", list("c\nd", 1, NULL))
  expect_no_match(message, "\n", fixed = TRUE)
  # long values are cut
  long <- strrep("x", 1e5)
  message <- get_message(long, rep(list(long), 100))
  expect_lt(nchar(message), 1000)

  # there is a limit to the number of warnings
  suppressWarnings(warn_duplicate_input(lapply(paste0("id", 1:100), duplicate)))
  expect_length(sortable_env$duplicate_inputs, 20)
  expect_no_warning(warn_duplicate_input(list(duplicate("another"))))
})

test_that("bucket_list() keeps the pull and put options of the group", {
  groups <- function(...) {
    z <- bucket_list(
      header = NULL,
      add_rank_list(text = "1", labels = "a", input_id = "one", ...),
      add_rank_list(text = "2", labels = "b", input_id = "two"),
      group_name = "bucket",
      options = sortable_options(group = list(name = "ignored", pull = "clone"))
    )
    html <- as.character(htmltools::renderTags(z)$html)
    regmatches(html, gregexpr('"group":[{][^}]+[}]', html))[[1]]
  }
  default <- '"group":{"name":"bucket","pull":"clone"}'

  expect_equal(groups(), c(default, default))
  # a group in add_rank_list() is combined with the one in bucket_list()
  expect_equal(
    groups(options = sortable_options(group = list(put = FALSE))),
    c('"group":{"name":"bucket","pull":"clone","put":false}', default)
  )
  expect_equal(
    groups(options = sortable_options(group = list(pull = FALSE))),
    c('"group":{"name":"bucket","pull":false}', default)
  )
  # a string is only a name, and the name is always the group_name
  expect_equal(
    groups(options = sortable_options(group = "ignored")),
    c(default, default)
  )
})

test_that("group_put_max is deprecated in bucket_list()", {
  add <- add_rank_list(text = "1", labels = "a", input_id = "one")
  expect_no_warning(bucket_list(header = NULL, add, group_name = "bucket"))
  expect_warning(
    z <- bucket_list(header = NULL, add, group_name = "bucket", group_put_max = 1),
    "`group_put_max` argument of bucket_list() is deprecated",
    fixed = TRUE,
    class = "deprecatedWarning"
  )
  expect_s3_class(z, "bucket_list")
})

# Drag the first item of one rank list to the first item of another
drag_item <- function(app, from, to) {
  center <- function(id) {
    unlist(app$get_js(sprintf(
      "(() => {
        const list = document.getElementById('%s');
        const box = (list.querySelector('.rank-list-item') || list).getBoundingClientRect();
        return [box.x + box.width / 2, box.y + box.height / 2];
      })()",
      id
    )))
  }
  mouse <- function(type, at, buttons = 1) {
    app$get_chromote_session()$Input$dispatchMouseEvent(
      type = type, x = at[1], y = at[2],
      button = "left", buttons = buttons, clickCount = 1
    )
    Sys.sleep(0.04)
  }
  start <- center(from)
  end <- center(to)
  mouse("mousePressed", start)
  for (i in seq(0.1, 1, by = 0.1)) mouse("mouseMoved", start + (end - start) * i)
  mouse("mouseMoved", end + 2)
  # SortableJS checks the position of the mouse every 50ms
  Sys.sleep(0.3)
  mouse("mouseReleased", end + 2, buttons = 0)
  app$wait_for_idle()
}

test_that("pull and put control what can be dragged in a bucket_list()", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(
    test_path("apps", "bucket_list_drag"),
    width = 1000,
    height = 1000
  )
  withr::defer(app$stop())

  # the list accepts one more item, and then it is full
  drag_item(app, "from", "max_2")
  expect_setequal(app$get_value(input = "max_2"), c("a", "x"))
  drag_item(app, "from", "max_2")
  expect_setequal(app$get_value(input = "max_2"), c("a", "x"))

  drag_item(app, "from", "none")
  expect_equal(app$get_value(input = "none"), "y")
  expect_setequal(app$get_value(input = "from"), c("b", "c"))

  # the item is copied, so it stays in the first list
  drag_item(app, "clone_from", "clone_to")
  expect_setequal(app$get_value(input = "clone_to"), c("d", "z"))
  expect_setequal(app$get_value(input = "clone_from"), c("d", "e"))
})

test_that("onMove can prevent a move in a bucket_list()", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(
    test_path("apps", "bucket_list_drag"),
    width = 1000,
    height = 1000
  )
  withr::defer(app$stop())

  drag_item(app, "move_from", "blocked")
  expect_equal(app$get_value(input = "blocked"), "v")
  expect_equal(app$get_value(input = "move_from"), c("f", "g"))

  drag_item(app, "move_from", "allowed")
  expect_setequal(app$get_value(input = "allowed"), c("f", "w"))
})

test_that("the dynamic bucket list app keeps and restores items", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app_dir <- withr::local_tempdir()
  file.copy(
    system.file("examples/example_bucket_list_dynamic.R", package = "sortable"),
    file.path(app_dir, "app.R")
  )
  app <- shinytest2::AppDriver$new(app_dir)
  withr::defer(app$stop())
  ranks <- function() app$get_value(input = "ranks")

  expect_equal(
    ranks(),
    list(items = c("a", "b", "c", "d"), list_1 = character(0), list_2 = character(0))
  )

  drag_item(app, "items", "list_1")
  drag_item(app, "items", "list_2")
  moved <- list(items = c("c", "d"), list_1 = "a", list_2 = "b")
  expect_equal(ranks(), moved)

  # more lists: items stay where they are
  app$set_inputs(n = 3)
  app$wait_for_idle()
  expect_equal(ranks(), c(moved, list(list_3 = character(0))))

  # a new session restores the lists and the items
  new_session <- shinytest2::AppDriver$new(app$get_url())
  withr::defer(new_session$stop())
  expect_equal(new_session$get_value(input = "n"), 3)
  expect_equal(new_session$get_value(input = "ranks"), c(moved, list(list_3 = character(0))))

  # fewer lists: items of a removed list go back to the first list
  app$set_inputs(n = 1)
  app$wait_for_idle()
  expect_equal(ranks(), list(items = c("c", "d", "b"), list_1 = "a"))
})
