test_that("graph data includes cross-schema edges and configurable colors", {
  model <- build_schema_model(fixture_metadata())
  config <- atlas_report_config(schema_colors = c(public = "blue", audit = "orange"), schema_groups = list(core = "public"))
  graph <- dependency_graph_data(model, config)
  expect_equal(nrow(graph$nodes), 4L)
  expect_true(any(graph$edges$from == "audit.event" & graph$edges$to == "public.account"))
  expect_equal(graph$nodes[id == "audit.event", color], "orange")
  expect_equal(graph$nodes[id == "public.account", group], "core")
  expect_s3_class(dependency_graph(model, config), "visNetwork")
})

test_that("graph schema selection controls nodes, edges, and local links", {
  model <- build_schema_model(fixture_metadata())
  config <- atlas_report_config()
  public <- dependency_graph_data(model, config, schemas = "public")
  expect_setequal(public$nodes$id, c("public.account", "public.membership", "public.standalone"))
  expect_identical(public$edges$from, "public.membership")
  expect_identical(public$edges$to, "public.account")
  combined <- dependency_graph_data(model, config, schemas = c("public", "audit"))
  expect_identical(combined, dependency_graph_data(model, config))

  audit <- dependency_graph(model, config, schemas = "audit")
  expect_identical(audit$x$nodes$id, "audit.event")
  expect_equal(nrow(audit$x$edges), 0L)
  details <- db.atlas:::graph_table_details(model, config, "audit.event")
  expect_identical(details$dependencies[["audit.event"]][[1L]]$dependency_table, "public.account")
})

test_that("rooted graphs show dependencies and usages and stop at configured leaves", {
  model <- build_schema_model(fixture_metadata())
  root <- "public.membership"
  graph <- dependency_graph_data(model, atlas_report_config(graph_entry_point = root))
  expect_setequal(graph$nodes$id, c(root, "public.account", "audit.event"))
  expect_identical(graph$nodes[id == root, color], "red")
  expect_identical(graph$edges$from, c(root, "audit.event"))
  expect_identical(graph$edges$to, rep("public.account", 2L))
  expect_identical(graph$edges$dashes, c(FALSE, TRUE))

  config <- atlas_report_config(graph_entry_point = root, graph_standalone_tables = "public.account")
  limited <- dependency_graph_data(model, config)
  expect_setequal(limited$nodes$id, c(root, "public.account"))
  expect_identical(limited$edges$from, root)
  expect_error(dependency_graph_data(model, config, schemas = "audit"), "Unknown graph entry point")

  standalone <- dependency_graph_data(model, atlas_report_config(graph_entry_point = "public.standalone"))
  expect_identical(standalone$nodes$id, "public.standalone")
  expect_equal(nrow(standalone$edges), 0L)
})
