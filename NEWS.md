# sortable 0.7.0

## Breaking changes

* Support for `shiny` modules is now on by default, so you no longer have to call `enable_modules()`. This changes the HTML ids of the containers of lists:

  * For `rank_list()`, `rank-list-myid` is now `myid-rank-list`.
  * For `bucket_list()`, `bucket-list-myid` is now `myid-bucket-list`.

  You only have to do something if your own CSS, JavaScript or tests use the old ids. Either update the ids, or call `enable_modules(FALSE)` directly after `library(sortable)` to keep the old ones. Input ids and CSS classes have not changed. See the [vignette](https://rstudio.github.io/sortable/articles/shiny_modules.html) for more information.

## Enhancements

* `bucket_list()` gains an `input_id` argument, so that bucket lists with the same `group_name` can each have their own input value. This defaults to `group_name`, so existing code is not affected. If bucket lists do overwrite each other's input value, there is now a warning in the R console and the browser console. #119
* `bucket_list()` now keeps the `pull` and `put` elements of the `group` option. Previously these were ignored. Use these to copy items instead of moving them, or to limit the number of items in a rank list. See `?bucket_list` for an example.

## Deprecations

* The `group_put_max` argument of `bucket_list()` is deprecated. It never had any effect. Use the `put` element of the `group` option instead.

## Bug fixes

* The startup message can now be suppressed with `suppressPackageStartupMessages()`.
* `bucket_list()` now applies `options` to each rank list. Previously these were ignored. Options set in `add_rank_list()` take precedence.
* `update_bucket_list()` now works after calling `enable_modules()`.
* `update_rank_list()` now updates `labels` inside a `shiny` module, after calling `enable_modules()`.
* `bucket_list()` now keeps the `class` set in `add_rank_list()`. Previously this was ignored. #115
* `bucket_list()` now always sets its input value when the app starts. Previously this sometimes failed with the error "Shiny.setInputValue is not a function". #124
* `onMove` can now return `false` to prevent a move in a `bucket_list()`. Previously the value was ignored, because `chain_js_events()` did not return the values of its functions.
* `sortable_js()`, `rank_list()` and `bucket_list()` now work if you use an app object in `shinytest2`, and the app doesn't load `sortable`. #123
* The `text` of `rank_list()` and `add_rank_list()` can again be an html tag, e.g. `shiny::textInput()`. This stopped working in R 4.3. #105
* You can now use `rank_list()`, `bucket_list()` and `sortable_js()` in Quarto documents. Previously the document did not render. #117
* The example app for `shiny` modules now works, and the example for `update_bucket_list()` finds its app.

## Documentation

* New vignette on linking independent rank lists with a shared group. #51
* The help for `rank_list()` and `sortable_js_capture_input()` explains how to detect changes if items have the same text. #121
* The cloning vignette explains how to clone items in `rank_list()` and `bucket_list()`. #107
* The vignette on updating a rank list has a new example, with a dynamic number of rank lists that are restored when the app starts. #52, #101

## Updates

* Update `Sortable.js` to version 1.15.7


# sortable 0.6.0

## Bug fixes

* Fix the problem with using `sortable` with `shiny` modules.  To prevent user code from breaking, this requires opting in by using 'enable_modules()`.  See the [vignette](https://rstudio.github.io/sortable/articles/shiny_modules.html) for more information.


## Enhancements

* New function `update_bucket_list()` to update the items in a bucket list
* New functionality to update `labels` in `update_rank_list()`

## Updates

* Update `Sortable.js` to version 1.15.6


# sortable 0.5.0

## Enhancements

* Add support for `update_rank_list()` 
* Add ability to switch the orientation of `rank_list()` items to horizontal. #92

## Changes

* A `rank_list` now has a unique CSS id, to allow updating the `text` of the 
container.


# sortable 0.4.6

## Upgrade sortable.js

* Include `sortable.js` version 1.15.0


# sortable 0.4.5

## Upgrade sortable.js

* Include `sortable.js` version 1.14.0, as suggested by #82 and #73

## Bug fixes

* Capture error if bucket_list header is empty #31
* Fix rank-list-item that spills outside the container boundary #68
* Allow bucket_list to have empty header, and capture error better #69

## Other changes

* Upgrade tests to `testthat` version 3


# sortable 0.4.4

* No functional changes
* This release removes a Suggests dependency on `lifecycle` to comply with CRAN
policy.  The `lifecycle` package was not used in the project.

# sortable 0.4.3

## Breaking changes:

* Moved the `...` dots argument of `sortable_options()` to the first argument,
where previously it was the last argument. This is to prevent partial name
matching resulting in the incorrect sortable option being set.

## Other:

* Updated `sortable.js` to version 1.10.2

* Added examples for using the `sortable.js` plugins, specifically multiDrag and
swap.

* Added vignette on cloning and removing, contributed by Maya Gans


# sortable 0.4.2

* First release accepted by CRAN


# sortable 0.4.0

* First candidate release to CRAN
