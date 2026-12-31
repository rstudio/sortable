# Warn in the R console about bucket lists that share an input. The browser finds
# these, and sends a list with the name of each input and a description of each
# of its bucket lists. See rank_list_binding.js
#
# This warns once for each input in an R process, to avoid a warning for every
# visitor to an app. Since the values come from the browser, they can't be
# trusted: ignore anything that isn't a string, escape and cut the text, and
# limit the number of warnings.
warn_duplicate_input <- function(duplicates, max_warnings = 20) {
  for (duplicate in as.list(duplicates)) {
    if (!is.list(duplicate) || !is_string(duplicate$input)) next
    input <- format_input(duplicate$input)
    if (input %in% sortable_env$duplicate_inputs) next
    if (length(sortable_env$duplicate_inputs) >= max_warnings) break

    sortable_env$duplicate_inputs <- c(sortable_env$duplicate_inputs, input)
    warning(
      "Duplicate bucket_list() input: ", input,
      " is set by more than one bucket_list(), so they overwrite each other's value. ",
      format_bucket_lists(duplicate$lists),
      "Set a different `input_id` in each bucket_list(). ",
      "You can still drag items between them if they have the same `group_name`.",
      call. = FALSE
    )
  }
  invisible(NULL)
}

is_string <- function(x) {
  !is.null(x) && is_input_id(x)
}

# The code to get the input value, e.g. input$name or input[["module-name"]]
format_input <- function(id) {
  text <- strtrim(encodeString(id, quote = '"'), 60)
  if (nchar(id) < 60 && make.names(id) == id) {
    paste0("input$", id)
  } else {
    paste0("input[[", text, "]]")
  }
}

format_bucket_lists <- function(lists, max_lists = 5) {
  lists <- utils::head(Filter(is_string, as.list(lists)), max_lists)
  if (length(lists) == 0) return("")
  text <- strtrim(encodeString(unlist(lists)), 80)
  paste0(
    "The bucket lists contain these rank lists: ",
    paste0("(", seq_along(text), ") ", text, collapse = "; "),
    ". "
  )
}
