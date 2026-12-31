#' Add a rank list inside bucket list.
#'
#' Since a [bucket_list] can contain more than one [rank_list], you need
#' an easy way to define the contents of each individual rank list.  This
#' function serves as a specification of a rank list.
#'
#' @inheritParams rank_list
#' @param ... Other arguments passed to `rank_list`
#'
#' @seealso [bucket_list()], [rank_list()] and [update_rank_list()]
#' @return A list of class `add_rank_list`
#' @export
add_rank_list <- function(text, labels = NULL, input_id = NULL,
  css_id = input_id, ...)
{ # nolint
  if (is.null(input_id)) {
    input_id <- increment_rank_list_input_id()
  }
  z <- list(
    text = text,
    labels = labels,
    input_id = input_id,
    css_id = css_id,
    ...
  )
  class(z) <- c("add_rank_list", "list")
  z
}

is_add_rank_list <- function(x) {
  inherits(x, "add_rank_list")
}


# The group option is either a name, or a list with a name and the pull and put
# elements. Set the name, but keep pull and put.
set_group_name <- function(options, group_name) {
  group <- if (is.list(options$group)) options$group else list()
  group$name <- NULL
  options$group <- c(list(name = group_name), group)
  options
}


#' Create a bucket list.
#'
#' A bucket list can contain more than one [rank_list] and allows drag-and-drop
#' of items between the different lists.
#'
#' The `options` apply to every rank list in the bucket list. To change the
#' options of a single rank list, use the `options` argument of [add_rank_list],
#' which takes precedence.
#'
#' The name of the `group` option is always set to `group_name`, but you can use
#' its `pull` and `put` elements to control how items move between the lists. For
#' example, to limit a rank list to 3 items, use this in [add_rank_list]:
#'
#' ```r
#' options = sortable_options(
#'   group = list(
#'     put = htmlwidgets::JS("function(to) { return to.el.children.length < 3; }")
#'   )
#' )
#' ```
#'
#' The `class` also applies to every rank list. If you set `class` in
#' [add_rank_list], it is added to the classes of that rank list.
#'
#' @template options
#'
#' @param header Text that appears at the top of the bucket list.  (This is
#'   encoded as an HTML `<p>` tag, so not strictly speaking a header.)  Note
#'   that you must explicitly provide `header` argument, especially in the case
#'   where you want the header to be empty - to do this use `header = NULL` or
#'   `header = NA`.
#'
#' @param ... One or more specifications for a rank list, and must be defined by
#'   [add_rank_list]. To use a list of these, e.g. if the number of rank lists is
#'   dynamic, use `!!!`. For example, `bucket_list(NULL, !!!my_rank_lists)`.
#'
#' @param class A css class applied to the bucket list and rank lists.  This can
#'   be used to define custom styling.
#'
#' @param group_name Passed to `SortableJS` as the group name. Items can be
#'   dragged between bucket lists which share the same group name.
#'
#' @param input_id The name of the Shiny input that contains the values of all
#'   the rank lists in this bucket list (`input[[input_id]]`). This defaults to
#'   the value of `group_name`. If more than one bucket list has the same
#'   `group_name`, set a different `input_id` for each, otherwise they overwrite
#'   each other's value.
#'
#' @param group_put_max Deprecated. This never had any effect. To limit the number
#'   of items in a rank list, use the `put` element of the `group` option. See
#'   the details section.
#'
#' @param orientation Either `horizontal` or `vertical`, and specifies the
#'   layout of the components on the page.
#'
#' @param css_id This is the css id to use, and must be unique in your shiny
#'   app. This defaults to the value of `input_id`, and will be appended to the
#'   value "bucket-list-container", to ensure the CSS id is unique for the
#'   container as well as the embedded rank lists.
#'
#' @return A list with class `bucket_list`
#' @seealso [rank_list], [update_rank_list]
#' @export
#'
#' @example inst/examples/example_bucket_list.R
#' @examples
#' ## Example of a shiny app
#' if (interactive()) {
#'   app <- system.file(
#'     "shiny/bucket_list/app.R",
#'     package = "sortable"
#'   )
#'   shiny::runApp(app)
#' }
bucket_list <- function(
  header = NULL,
  ...,
  group_name,
  input_id = group_name,
  css_id = input_id,
  group_put_max = NULL,
  options = sortable_options(),
  class = "default-sortable",
  orientation = c("horizontal", "vertical")
) {

  assert_that(is_header(header))
  if (isTRUE(is.na(header))) header <- NULL

  if (!is.null(group_put_max)) {
    .Deprecated(msg = paste(
      "The `group_put_max` argument of bucket_list() is deprecated, and has no effect.",
      "Use the `put` element of the `group` option instead. See ?bucket_list for an example."
    ))
  }

  assert_that(is_sortable_options(options))
  if (missing(group_name) || is.null(group_name)) {
    group_name <- increment_bucket_group()
  }
  assert_that(is_input_id(input_id))
  if (is.null(input_id)) input_id <- group_name

  orientation <- match.arg(orientation)

  class <- paste(class, collapse = " ")

  # capture the dots
  rlang::check_dots_unnamed()
  dot_vals <- rlang::list2(...)

  # Remove any NULL elements
  dot_vals <- dot_vals[!vapply(dot_vals, is.null, FUN.VALUE = logical(1))]

  # modify the dots by adding the group_name to the sortable options
  dots <- lapply(seq_along(dot_vals), function(i) {
    dot <- dot_vals[[i]]
    assert_that(is_add_rank_list(dot))

    if (is.null(dot$css_id)) {
      dot$css_id <- increment_rank_list()
    }

    # options in add_rank_list() override those in bucket_list(), but the name of
    # the group is always set by group_name
    options <- set_group_name(options, group_name)
    if (!is.null(dot$options)) {
      assert_that(is_sortable_options(dot$options))
      options <- modifyList(options, set_group_name(dot$options, group_name))
    }
    # without pull and put, use only the name
    if (length(options$group) == 1) options$group <- group_name
    dot$options <- options
    dot$class <- paste(c(class, paste0("column_", i), dot$class), collapse = " ")
    dot
  })

  css_ids <- vapply(dots, function(dot) dot$css_id, character(1))
  input_ids <- vapply(dots, function(dot) dot$input_id, character(1))

  set_bucket <- sortable_js_capture_bucket_input(input_id, input_ids, css_ids)
  display_empty_class <- sortable_js_set_empty_class(css_ids)

  dots <- lapply(dots, function(dot) {
    dot$options$onLoad <- chain_js_events(set_bucket, dot$options$onLoad) # nolint
    dot$options$onSort <- chain_js_events(set_bucket, dot$options$onSort) # nolint
    dot$options$onMove <- chain_js_events(dot$options$onMove, display_empty_class) # nolint
    dot
  })

  # construct list rank_list objects
  sortables <- lapply(dots, function(dot) do.call(rank_list, dot))

  title_tag <-
    if (!is.null(header)) {
      tags$p(class = "bucket-list-header", header)
    } else {
      NULL
    }

  z <- tagList(
    tags$div(
      class = paste("bucket-list-container", class),
      id = as_bucket_list_id(css_id),
      "data-bucket-input-id" = input_id,
      "data-bucket-rank-lists" = paste(input_ids, collapse = ", "),
      title_tag,
      tags$div(
        class = paste(class, "bucket-list",
                      paste0("bucket-list-", orientation)
                      ),
        sortables
      )
    ),
    bucket_list_dependencies()
  )

  as_bucket_list(z)
}
