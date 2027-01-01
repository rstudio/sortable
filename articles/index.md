# Articles

### Getting started

Create drag-and-drop lists in a Shiny app, and change how they look.

- [Rank lists and bucket
  lists](https://rstudio.github.io/sortable/articles/built_in.md):

  An introduction to rank list and bucket list elements, as provided by
  the `sortable` package. A rank list allows you to rank items by
  drag-and-drop, and a bucket list lets you drag items between linked
  rank lists.

- [Using custom styles with
  CSS](https://rstudio.github.io/sortable/articles/using_custom_css.md):

  Sometimes you may want to control the appearance of your
  [`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md)
  elements, and override the default CSS classes.

### Lists in Shiny apps

Update, link and copy lists, and use them in Shiny modules.

- [Updating a
  list](https://rstudio.github.io/sortable/articles/updating_rank_list.md):

  You can dynamically update the values inside a
  [`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md)
  by using standard shiny reactive programming techniques.

- [Linking lists with
  groups](https://rstudio.github.io/sortable/articles/grouped_lists.md):

  You can link independent rank lists by giving them the same group, so
  that you can update one list without resetting the others.

- [Cloning and removing
  elements](https://rstudio.github.io/sortable/articles/cloning.md):

  You can clone and remove elements in a
  [`rank_list()`](https://rstudio.github.io/sortable/reference/rank_list.md),
  i.e. drag an element multiple times.

- [Using sortable with Shiny
  modules](https://rstudio.github.io/sortable/articles/shiny_modules.md):

  How to use `sortable` with Shiny modules, what changed in version
  0.7.0, and how to fix an app that is affected by the change.

### Beyond lists

Use the SortableJS library directly, to drag and drop any HTML element.

- [Understanding the interface to
  sortable.js](https://rstudio.github.io/sortable/articles/understanding_sortable_js.md):

  Understanding the key idea of `sortable.js` will help you to write
  your own custom sortable widgets.

- [Sorting any Shiny
  element](https://rstudio.github.io/sortable/articles/novel_solutions.md):

  Once you understand some of the inner workings of `sortable.js`, you
  can create sortable widgets using any shiny object.
