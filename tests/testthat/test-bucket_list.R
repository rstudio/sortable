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

