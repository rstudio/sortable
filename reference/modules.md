# Check or change whether shiny modules are enabled for `sortable`

Since version 0.7.0, `sortable` supports shiny modules by default. In
version 0.6.0 you had to opt in, by calling `enable_modules()`.

## Usage

``` r
is_modules_enabled()

enable_modules(enable = TRUE)
```

## Arguments

- enable:

  If `TRUE` (the default), enables modules. If `FALSE`, disables them.

## Value

Logical value indicating whether shiny modules are enabled or not.

## Details

With module support, the HTML id of the container of a
[`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md)
is `myid-rank-list`, and of a
[`bucket_list()`](https://rstudio.github.io/sortable/reference/bucket_list.md)
is `myid-bucket-list`. Without module support, these are
`rank-list-myid` and `bucket-list-myid`. This matters only if your own
CSS, JavaScript or tests refer to these ids. Input ids and CSS classes
are the same in both cases.

To keep the old ids, call `enable_modules(FALSE)` before you create any
lists, e.g. directly after
[`library(sortable)`](https://rstudio.github.io/sortable/). The setting
applies to the whole R session. The update functions, e.g.
[`update_rank_list()`](https://rstudio.github.io/sortable/reference/update_rank_list.md),
then don't work inside shiny modules.
