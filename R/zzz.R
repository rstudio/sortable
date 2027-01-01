# nocov start

.onLoad <- function(...) {
  as_character_vector <- function(x) {
    # works for both x = NULL and x = list()
    if (length(x) == 0) {
      return(character(0))
    }
    unlist(x)
  }

  # Register input handlers
  shiny::registerInputHandler(
    force = TRUE,
    "sortablejs.rank_list",
    function(val, shinysession, name) {
      ret <- as_character_vector(val)
      ret
    }
  )

  shiny::registerInputHandler(
    force = TRUE,
    "sortablejs.bucket_list",
    function(val, shinysession, name) {
      ret <- lapply(val, function(x) {
        as_character_vector(x)
      })
      ret
    }
  )

  shiny::registerInputHandler(
    force = TRUE,
    "sortablejs.duplicate_input",
    function(val, shinysession, name) {
      warn_duplicate_input(val)
      NULL
    }
  )
}

.onAttach <- function(libname, pkgname) {
  packageStartupMessage(
    "sortable 0.7.0 turns on support for shiny modules by default. ",
    "Most apps are not affected. ",
    "If your CSS or JavaScript stopped working, see ",
    "https://rstudio.github.io/sortable/articles/shiny_modules.html#troubleshooting"
  )
}

# nocov end
