test_that("metadata snapshots round trip list columns and missing descriptions", {
  path <- withr::local_tempdir()
  original <- fixture_metadata()
  expect_invisible(write_metadata(original, path))
  result <- read_metadata(path)
  expect_s3_class(result, "dbschema_metadata")
  expect_equal(result$tables_primary_keys$primary_key_columns, original$tables_primary_keys$primary_key_columns)
  expect_equal(result$tables_foreign_keys$target_columns, original$tables_foreign_keys$target_columns)
  expect_true(is.na(result$tables_description[table == "standalone", description]))
})

test_that("metadata validation reports missing inputs", {
  expect_error(build_schema_model(list()), "Missing metadata component")
  expect_error(read_metadata(withr::local_tempdir()), "Metadata file not found")
  expect_error(write_metadata(fixture_metadata(), ""), "single non-empty")
})

test_that("metadata retains a dependency table and accepts a snapshot directory as model input", {
  path <- withr::local_tempdir()
  metadata <- fixture_metadata()
  metadata$dependencies <- model_dependencies(build_schema_model(metadata))[, .(table_id, target_table_id)]

  write_metadata(metadata, path)
  expect_equal(read_metadata(path)$dependencies, metadata$dependencies)
  expect_equal(model_dependencies(build_schema_model(path)), model_dependencies(build_schema_model(metadata)))
})

test_that("metadata errors identify the missing component columns", {
  metadata <- fixture_metadata()
  metadata$tables_columns$description <- NULL
  expect_error(build_schema_model(metadata), "tables_columns.*missing column.*description")
  expect_error(build_schema_model(42), "must be a named list")
})
