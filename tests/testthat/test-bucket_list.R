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


test_that("bucket_lists with the same group_name have distinct HTML ids", {
  b1 <- bucket_list(
    header = "First",
    group_name = "bucket_list_group",
    add_rank_list(text = "a", input_id = "rank_1")
  )
  b2 <- bucket_list(
    header = "Second",
    group_name = "bucket_list_group",
    add_rank_list(text = "b", input_id = "rank_2")
  )

  id1 <- b1[[1]]$attribs$id
  id2 <- b2[[1]]$attribs$id

  expect_match(id1, "^bucket-list-bucket_list_id_\\d+$")
  expect_match(id2, "^bucket-list-bucket_list_id_\\d+$")
  expect_false(identical(id1, id2))

  b_custom <- bucket_list(
    header = "Custom",
    group_name = "bucket_list_group",
    css_id = "custom_bucket",
    add_rank_list(text = "c", input_id = "rank_3")
  )
  expect_equal(b_custom[[1]]$attribs$id, "bucket-list-custom_bucket")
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
