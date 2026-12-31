test_that("Can create rank_list", {
  z <- rank_list(
    text = "You can drag, drap and re-order these items:",
    labels = c("one", "two", "three", "four", "five"),
    input_id = "example_2"
  )

  expect_s3_class(z, "rank_list")
})

test_that("the title of a rank list can be text or html tags", {
  title <- function(text) {
    html <- as.character(rank_list(text = text, labels = "a", input_id = "id"))
    if (grepl("rank-list-title", html)) html else "no title"
  }
  expect_match(title("My title"), "My title")
  expect_match(title(shiny::textInput("name", "Name", "value")), "id=\"name\"")
  expect_match(title(shiny::tagList(shiny::h3("One"), shiny::h4("Two"))), "<h4>Two</h4>")

  expect_equal(title(""), "no title")
  expect_equal(title(NULL), "no title")
  expect_equal(title(shiny::tagList()), "no title")
})
