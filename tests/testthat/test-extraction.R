test_that("extraction orchestrates packaged SQL through db.tools-compatible delegates", {
  calls <- character()
  raw <- list(
    schemas_description = data.frame(schema_name = "public", description = "Public"),
    tables_description = data.frame(schema_name = "public", table_name = "child", description = "Child"),
    tables_columns = data.frame(schema_name = "public", table_name = "child", column_name = "id", type = "integer", mandatory = "YES", description = "Id"),
    tables_foreign_keys = data.frame(foreign_key = character(), schema_name = character(), table_name = character(), column_name = character(), target_schema = character(), target_table = character(), target_column = character(), column_order = integer()),
    tables_primary_keys = data.frame(schema_name = "public", table_name = "child", column_name = "id", position = 1L)
  )
  index <- 0L
  result <- db.atlas:::extract_schema_metadata_impl(
    "public", function() "connection",
    with_connection = function(provider, code) code(provider()),
    query = function(connection, sql, params) {
      index <<- index + 1L
      calls <<- c(calls, sql)
      raw[[index]]
    },
    sql_reader = function(resource) paste("SQL", resource)
  )
  expect_s3_class(result, "dbschema_metadata")
  expect_length(calls, 5L)
  expect_equal(result$tables_primary_keys$primary_key_columns[[1]], "id")
})

test_that("public extraction explicitly delegates to db.tools", {
  code <- paste(deparse(body(extract_schema_metadata)), collapse = " ")
  expect_match(code, "db.tools::with_db_connection", fixed = TRUE)
  expect_match(code, "db.tools::db_query", fixed = TRUE)
  sql_code <- paste(deparse(body(db.atlas:::read_atlas_sql)), collapse = " ")
  expect_match(sql_code, "db.tools::read_sql_file", fixed = TRUE)
  expect_error(extract_schema_metadata(character(), identity), "non-empty")
})

test_that("extraction keeps composite key columns in PostgreSQL catalogue order", {
  catalogue <- list(
    data.frame(schema_name = "public", description = "Public"),
    data.frame(schema_name = "public", table_name = c("child", "parent"), description = NA_character_),
    data.frame(schema_name = "public", table_name = rep(c("child", "parent"), each = 2L),
      column_name = c("tenant", "account", "tenant_id", "account_id"), type = "integer",
      mandatory = "YES", description = NA_character_),
    data.frame(foreign_key = "child_parent_fk", schema_name = "public", table_name = "child",
      column_name = c("account", "tenant"), target_schema = "public", target_table = "parent",
      target_column = c("account_id", "tenant_id"), column_order = c(2L, 1L)),
    data.frame(schema_name = "public", table_name = "parent",
      column_name = c("account_id", "tenant_id"), position = c(2L, 1L))
  )
  calls <- 0L
  connection <- NULL
  provider <- function() {
    connection <<- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
    connection
  }
  testthat::local_mocked_bindings(db_query = function(connection, sql, params) {
    expect_true(DBI::dbIsValid(connection))
    expect_true(nzchar(sql))
    expect_identical(params, list("public"))
    calls <<- calls + 1L
    catalogue[[calls]]
  }, .package = "db.tools")

  metadata <- extract_schema_metadata(c("public", "public"), provider)
  expect_identical(calls, 5L)
  expect_false(DBI::dbIsValid(connection))
  expect_identical(metadata$tables_primary_keys$primary_key_columns, list(c("tenant_id", "account_id")))
  expect_identical(metadata$tables_foreign_keys$columns, list(c("tenant", "account")))
  expect_identical(metadata$tables_foreign_keys$target_columns, list(c("tenant_id", "account_id")))
})
