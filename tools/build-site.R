# Prepare the versioned downloads and licence for pkgdown.
source("tools/prepare-site-assets.R")

site <- pkgdown::as_pkgdown()
local({
  page <- "inst/doc/terminology.md"
  copy <- ".github/terminology.md"
  if (file.exists(copy) || !file.copy(page, copy))
    stop("Could not prepare the terminology page.", call. = FALSE)
  on.exit(unlink(copy))

  pkgdown::clean_site(site)
  pkgdown::build_site(site, new_process = FALSE, preview = FALSE,
    install = getOption("pkgdown.install", TRUE))

  # Point the page's source link back to the packaged Markdown.
  output <- file.path(site$dst_path, "terminology.html")
  html <- readLines(output, encoding = "UTF-8")
  writeLines(gsub(copy, page, html, fixed = TRUE), output, useBytes = TRUE)
})
