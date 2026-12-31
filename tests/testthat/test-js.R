test_that( "js events can be chained ", {

  fns <- list(
    a = htmlwidgets::JS("function(a) { a  + 1 }"),
    b = htmlwidgets::JS("function(b) { b  + 3 }"),
    c = htmlwidgets::JS("function(c) { c  + 5 }")
  )

  js <- chain_js_events(
    NULL,
    fns$a,
    NULL,
    fns$b,
    fns$c,
    NULL,
    NULL
  )

  expect_equal(
    js,
    htmlwidgets::JS("function() {
  var sortable_chain_values = [];

  try {
    sortable_chain_values.push((function(a) { a  + 1 }).apply(this, arguments));
  } catch(e) {
    if (window.console && window.console.error) window.console.error(e);
  }

  try {
    sortable_chain_values.push((function(b) { b  + 3 }).apply(this, arguments));
  } catch(e) {
    if (window.console && window.console.error) window.console.error(e);
  }

  try {
    sortable_chain_values.push((function(c) { c  + 5 }).apply(this, arguments));
  } catch(e) {
    if (window.console && window.console.error) window.console.error(e);
  }

  if (sortable_chain_values.includes(false)) return false;
  return sortable_chain_values.find(function(x) { return x !== undefined; });
}")
  )


  js <- chain_js_events(
    NULL,
    fns$a,
    NULL
  )
  expect_equal(
    js, fns$a
  )

})

test_that("chained js events return the value that SortableJS needs", {
  skip_on_cran()
  skip_on_ci()
  skip_if_not_installed("shinytest2")

  app <- shinytest2::AppDriver$new(test_path("apps", "bucket_list"))
  withr::defer(app$stop())
  # call the chained functions, that each return one of the values
  chain_value <- function(...) {
    fns <- lapply(c(...), function(x) sprintf("function() { return %s; }", x))
    js <- do.call(chain_js_events, fns)
    app$get_js(sprintf("String((%s)())", js))
  }

  expect_equal(chain_value("undefined", "undefined"), "undefined")
  # false prevents a move, so it always wins
  expect_equal(chain_value("false", "undefined"), "false")
  expect_equal(chain_value("undefined", "false"), "false")
  expect_equal(chain_value("true", "1", "false"), "false")
  # 1 and -1 set the position of the item. Use the first value.
  expect_equal(chain_value("undefined", "-1"), "-1")
  expect_equal(chain_value("1", "-1"), "1")

  # all functions run, even if one returns false or has an error
  js <- chain_js_events(
    "function() { window.calls = ['a']; return false; }",
    "function() { throw 'an error'; }",
    "function(x) { window.calls.push(x); }"
  )
  expect_equal(app$get_js(sprintf("(%s)('b')", js)), FALSE)
  expect_equal(unlist(app$get_js("window.calls")), c("a", "b"))
})
