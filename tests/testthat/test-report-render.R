test_that("offline report generation and indexing work end to end", {
  skip_if_not_installed("rmarkdown")
  output <- withr::local_tempdir()
  config <- atlas_report_config(
    title = "Fixture atlas <safe>", output_directory = output,
    filename_prefix = "fixture", timestamp_format = "",
    schema_graph_links = c(public = "public-graph.html"),
    sections = c(columns = TRUE, dependencies = TRUE, usages = TRUE, graphs = FALSE)
  )
  report <- render_schema_report(build_schema_model(fixture_metadata()), config,
                                 timestamp = as.POSIXct("2026-01-02 03:04:05", tz = "UTC"))
  expect_true(file.exists(report))
  expect_equal(basename(report), "fixture.html")
  html <- paste(readLines(report, warn = FALSE), collapse = "\n")
  expect_match(html, "Fixture atlas")
  expect_match(html, "public.account", fixed = TRUE)
  expect_match(html, "audit.event", fixed = TRUE)
  expect_match(html, 'id="graph_public"', fixed = TRUE)
  expect_match(html, 'href="public-graph.html"', fixed = TRUE)
  expect_no_match(html, 'id="graph_audit"', fixed = TRUE)
  indexes <- generate_report_indexes(output, "Fixture reports")
  expect_true(all(file.exists(indexes)))
  expect_match(paste(readLines(file.path(output, "index.html")), collapse = ""), basename(report), fixed = TRUE)
})

test_that("template overrides are honored", {
  template <- withr::local_tempfile(fileext = ".Rmd")
  style <- withr::local_tempfile(fileext = ".css")
  writeLines(c("---", "title: '{{title}}'", "output: html_document", "---", "CUSTOM", "{{{body}}}"), template)
  writeLines("body { color: black; }", style)
  config <- atlas_report_config(template_overrides = list(report = template, style = style))
  expect_equal(db.atlas:::template_path(config, "report", "report.Rmd.tpl"), template)
})

test_that("index generation validates roots and handles subdirectories", {
  expect_error(generate_report_indexes(file.path(tempdir(), "missing-atlas-root")), "does not exist")
  root <- withr::local_tempdir()
  dir.create(file.path(root, "child"))
  paths <- generate_report_indexes(root)
  expect_length(paths, 2L)
})

test_that("asset directories are omitted from report indexes", {
  root <- withr::local_tempdir()
  dir.create(file.path(root, "dated", "graph-assets"), recursive = TRUE)
  dir.create(file.path(root, "dated", "report-files"))
  indexes <- generate_report_indexes(root, exclude_directories = "graph-assets")
  expect_length(indexes, 3L)
  expect_false(file.exists(file.path(root, "dated", "graph-assets", "index.html")))
  dated_index <- paste(readLines(file.path(root, "dated", "index.html")), collapse = "")
  expect_false(grepl("graph-assets", dated_index, fixed = TRUE))
  expect_true(grepl("report-files", dated_index, fixed = TRUE))
})

test_that("reports include configured assets and create a separate graph file", {
  skip_if_not_installed("rmarkdown")
  skip_if_not(rmarkdown::pandoc_available(), "Pandoc is required to render reports")
  output <- withr::local_tempdir()
  logo <- withr::local_tempfile(fileext = ".svg")
  analytics <- withr::local_tempfile(fileext = ".html")
  writeLines('<svg xmlns="http://www.w3.org/2000/svg" width="12" height="12"></svg>', logo)
  writeLines('<span id="test-analytics"></span>', analytics)
  config <- atlas_report_config(output_directory = output, filename_prefix = "fixture",
    author = "Fixture author", logo = logo, analytics_html = analytics,
    domain_labels = c(public = "Core data"))
  report <- render_schema_report(build_schema_model(fixture_metadata()), config,
    timestamp = as.POSIXct("2026-01-02 03:04:05", tz = "UTC"))

  expect_identical(basename(report), "fixture_2026-01-02_03-04-05.html")
  expect_true(file.exists(file.path(output, basename(logo))))
  html <- paste(readLines(report, warn = FALSE), collapse = "\n")
  expect_match(html, "Fixture author", fixed = TRUE)
  expect_match(html, "Core data (public)", fixed = TRUE)
  expect_match(html, 'id="test-analytics"', fixed = TRUE)
  graph <- file.path(output, "fixture_dependencies.html")
  expect_true(file.exists(graph))
  expect_true(file.info(graph)$size > 0L)
})
