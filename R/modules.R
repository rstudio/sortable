# create environment for storing shiny module status
sortable_env = new.env()
sortable_env$modules = TRUE

#' Check or change whether shiny modules are enabled for `sortable`
#'
#' Since version 0.7.0, `sortable` supports shiny modules by default. In version
#' 0.6.0 you had to opt in, by calling `enable_modules()`.
#'
#' With module support, the HTML id of the container of a [rank_list()] is
#' `myid-rank-list`, and of a [bucket_list()] is `myid-bucket-list`. Without
#' module support, these are `rank-list-myid` and `bucket-list-myid`. This matters
#' only if your own CSS, JavaScript or tests refer to these ids. Input ids and CSS
#' classes are the same in both cases.
#'
#' To keep the old ids, call `enable_modules(FALSE)` before you create any lists,
#' e.g. directly after `library(sortable)`. The setting applies to the whole R
#' session. The update functions, e.g. [update_rank_list()], then don't work
#' inside shiny modules.
#'
#' @rdname modules
#' @return Logical value indicating whether shiny modules are enabled or not.
#' @export
is_modules_enabled <- function(){
  isTRUE(sortable_env$modules)
}

#' @rdname modules
#' @param enable If `TRUE` (the default), enables modules. If `FALSE`, disables
#'   them.
#' @export
enable_modules <- function(enable = TRUE){
  assertthat::assert_that(is.logical(enable))
  sortable_env$modules = enable
  is_modules_enabled()
}
