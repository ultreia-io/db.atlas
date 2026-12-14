# db.atlas 0.4.0

* [dependencies] Require `db.tools` 0.2.0.
* [feature] Include every schema in the supplied model in the tabular report.
* [feature] Move `schemas` from `atlas_report_config()` to `dependency_graph()` and `dependency_graph_data()` to select the schemas shown in each graph.
* [feature] Add linked schema graphs to the report table of contents.
* [fix] Keep references to tables outside a filtered graph visible without linking to absent nodes.
* [docs] Add guides for documenting a database through CSV files and generating HTML reports and dependency graphs.
* [build] Reuse the checked source package across platform checks, site deployment, and releases.

# db.atlas 0.3.0

* Rename the package and repository from dbschemaatlas to db.atlas.
* Use db.tools for connection, query and SQL-file operations.
* Add runnable guides, package resource downloads and an S3 reference index.

# db.atlas 0.2.2

- Allow report indexes to omit generated asset directories and their descendants.
- Add a matching control in the graph details header to hide and restore the panel.
  Keep it aligned with graph controls and fit the graph after each toggle.
- Keep the complete graph fitted while resizing the graph and details panes.
- Keep dependency and usage table identifiers on one line, with horizontal scrolling when needed.
- Start the graph with a narrower, 35% details pane while retaining the resizable divider.

# db.atlas 0.2.1

- Display mandatory, primary-key and foreign-key icons beside report column names, with an icon legend.
- Deploy release websites through develop using the released tag as the site source.

# db.atlas 0.2.0

- Restore interactive reports with all rows visible and their natural order preserved.
- Show missing comments in red, language badges, and quoted schema and table descriptions.
- Restore dependency graphs with schema colours, directed relationships and linked table details.
- Add a legend for column icons, node colours and relationships, with hover preview and click-to-pin.
- Add matching zoom, fit and help icons with descriptive tooltips.
- Improve graph fitting and provide a draggable divider with keyboard resizing between graph and details.
- Refine detail tables with unwrapped column names, compact type columns and full-height scrolling.
- Embed report and graph presentation assets for offline viewing.

# db.atlas 0.1.0

- Extract PostgreSQL schema metadata through caller-supplied DBI connections.
- Save and load portable metadata snapshots with composite-key support.
- Build dependency and reverse-usage models, trees, graphs, and offline HTML reports.
- Delegate connection lifecycle, query execution, and SQL loading to `db.tools`.
- License the package under LGPL-2.1, matching `db.tools`.
