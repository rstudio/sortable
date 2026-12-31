# Publish the example apps and the learnr tutorial to Posit Connect Cloud.
#
# Run this once per release, from the package root:
#
#   source("scripts/deploy_gallery.R")
#
# This updates the two items below and keeps their addresses, which are used in
# the vignettes, _pkgdown.yml and scripts/gallery/app.R. If you delete an item on
# Connect Cloud, its address is lost and you must change it in all of these.
#
# Before the first time, log in with rsconnect::connectCloudUser()

account <- "andrie-de-vries"
server <- "connect.posit.cloud"

gallery_id <- "01a2cc5a-6dc0-fcb5-aaf1-bcbe738e50d5"
tutorial_id <- "01a2cc5b-554f-6b73-add3-5264ab01d053"

# Connect Cloud installs the same version of sortable as the one installed here,
# so it must come from CRAN or GitHub, not from devtools::install()
check_sortable <- function() {
  desc <- suppressWarnings(utils::packageDescription("sortable"))
  from_github <- is.list(desc) && identical(desc$RemoteType, "github")
  from_cran <- is.list(desc) && !is.null(desc$Repository)
  if (!from_github && !from_cran) {
    stop(
      "Install sortable from GitHub or CRAN first, e.g. pak::pak(\"rstudio/sortable\"), ",
      "then restart R.",
      call. = FALSE
    )
  }
  origin <- if (from_github) paste("GitHub commit", desc$RemoteSha) else "CRAN"
  message("Publishing with sortable ", desc$Version, " from ", origin)
}

check_account <- function() {
  accounts <- rsconnect::accounts(server = server)
  if (!account %in% accounts$name) {
    stop(
      "Log in to the Connect Cloud account ", account,
      " with rsconnect::connectCloudUser()",
      call. = FALSE
    )
  }
}

# Deploys a copy of one file, so that no other files are published and no
# deployment records are added to the package
deploy_file <- function(path, id, primary_doc = NULL) {
  if (!file.exists(path)) {
    stop("Can't find ", path, ". Run this from the package root.", call. = FALSE)
  }
  app_dir <- tempfile("deploy-")
  dir.create(app_dir)
  on.exit(unlink(app_dir, recursive = TRUE))
  file.copy(path, app_dir)

  ok <- rsconnect::deployApp(
    appDir = app_dir,
    appPrimaryDoc = primary_doc,
    appId = id,
    account = account,
    server = server,
    launch.browser = FALSE
  )
  if (!isTRUE(ok)) {
    stop("Could not deploy ", path, call. = FALSE)
  }
  message("Published https://", id, ".share.connect.posit.cloud/")
}

check_sortable()
check_account()

deploy_file("scripts/gallery/app.R", gallery_id)
deploy_file(
  "inst/tutorials/question_rank/question_rank.Rmd",
  tutorial_id,
  primary_doc = "question_rank.Rmd"
)
