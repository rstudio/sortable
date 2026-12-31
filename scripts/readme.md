## Developer scripts

All script should be run from the root directory, such as `source("scripts/compile_css.R")`.


* `load_all_shim.R`
  * Adds a shim to source local htmlwidget files and calls `devtools::load_all()`

* `compile_css.R`
  * Compiles all Sass code into css

* `deploy_gallery.R`
  * Publishes the example apps and the learnr tutorial to Posit Connect Cloud
  * Run this by hand, once per release

* `gallery/app.R`
  * The app that contains all the examples in `inst/shiny/`, each on its own page

* `download_sortablejs.R`
  * Downloads a `sortable.js` file and updates the appropriate versions

* `build_docs.R`
  * Build the README.Rmd
  * Installs the pkg to avoid docs issues
  * Build the pkgdocs locally (which is `.gitignore`'d)
