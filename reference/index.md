# Package index

## Overview

Overview of the package.

- [`apscp`](https://asoc-org.github.io/apscp/reference/apscp.md)
  [`apscp-package`](https://asoc-org.github.io/apscp/reference/apscp.md)
  : apscp: Decision Support Tool for the Antarctic Peninsula

## Applications

Functions for launching applications.

- [`run_app()`](https://asoc-org.github.io/apscp/reference/run_app.md) :
  Run the Shiny application
- [`run_example_app()`](https://asoc-org.github.io/apscp/reference/run_example_app.md)
  : Run example application

## Classes and methods

Functions and definitions for new classes.

- [`Dataset`](https://asoc-org.github.io/apscp/reference/Dataset.md) :
  R6 class representing a dataset

- [`Project`](https://asoc-org.github.io/apscp/reference/Project.md) :
  Project class

- [`new_categorical_legend()`](https://asoc-org.github.io/apscp/reference/new_categorical_legend.md)
  : New categorical legend

- [`new_continuous_legend()`](https://asoc-org.github.io/apscp/reference/new_continuous_legend.md)
  : New continuous legend

- [`new_cost()`](https://asoc-org.github.io/apscp/reference/new_cost.md)
  : New cost

- [`new_feature()`](https://asoc-org.github.io/apscp/reference/new_feature.md)
  : New feature

- [`new_layer()`](https://asoc-org.github.io/apscp/reference/new_layer.md)
  : New Layer

- [`new_lock()`](https://asoc-org.github.io/apscp/reference/new_lock.md)
  : New lock

- [`new_product()`](https://asoc-org.github.io/apscp/reference/new_product.md)
  : New product

- [`new_project()`](https://asoc-org.github.io/apscp/reference/new_project.md)
  : New project

- [`new_provenance()`](https://asoc-org.github.io/apscp/reference/new_provenance.md)
  : New provenance

- [`new_solution()`](https://asoc-org.github.io/apscp/reference/new_solution.md)
  : New solution

- [`new_solution_legend()`](https://asoc-org.github.io/apscp/reference/new_solution_legend.md)
  : New solution legend

- [`new_theme()`](https://asoc-org.github.io/apscp/reference/new_theme.md)
  : New theme

- [`new_tile()`](https://asoc-org.github.io/apscp/reference/new_tile.md)
  : New tile

- [`contrast_provenance()`](https://asoc-org.github.io/apscp/reference/contrast_provenance.md)
  : Contrast provenance

- [`create_contrast_legend()`](https://asoc-org.github.io/apscp/reference/create_contrast_legend.md)
  : Create contrast legend

- [`create_dataset_from_sf()`](https://asoc-org.github.io/apscp/reference/create_dataset_from_sf.md)
  : Create dataset from sf object.

- [`create_legend()`](https://asoc-org.github.io/apscp/reference/create_legend.md)
  : Create new legend.

- [`create_product()`](https://asoc-org.github.io/apscp/reference/create_product.md)
  : Create product

- [`create_solution()`](https://asoc-org.github.io/apscp/reference/create_solution.md)
  : Create solution

- [`create_solution_from_prioritization()`](https://asoc-org.github.io/apscp/reference/create_solution_from_prioritization.md)
  : Create solution from prioritization

- [`create_solution_legend()`](https://asoc-org.github.io/apscp/reference/create_solution_legend.md)
  : Create solution legend

- [`create_tile_from_file()`](https://asoc-org.github.io/apscp/reference/create_tile_from_file.md)
  : Create tile from file

- [`create_tile_from_project()`](https://asoc-org.github.io/apscp/reference/create_tile_from_project.md)
  : Create tile from project.

- [`create_tile_from_sf()`](https://asoc-org.github.io/apscp/reference/create_tile_from_sf.md)
  :

  Create tile from `sf` data.

- [`heatmap_provenance()`](https://asoc-org.github.io/apscp/reference/heatmap_provenance.md)
  : Heat map provenance

- [`new_dataset()`](https://asoc-org.github.io/apscp/reference/new_dataset.md)
  : New dataset

- [`precomputed_provenance()`](https://asoc-org.github.io/apscp/reference/precomputed_provenance.md)
  : Precomputed provenance

- [`solution_provenance()`](https://asoc-org.github.io/apscp/reference/solution_provenance.md)
  : Solution provenance

## Prioritization

Functions for prioritization.

- [`eval_prioritization()`](https://asoc-org.github.io/apscp/reference/eval_prioritization.md)
  : Evaluate a prioritization
- [`solve_prioritization()`](https://asoc-org.github.io/apscp/reference/solve_prioritization.md)
  : Generate a prioritization

## Mapping

Functions for creating maps.

- [`add_layer_visibility_control()`](https://asoc-org.github.io/apscp/reference/add_layer_visibility_control.md)
  : Add layer visibility control

- [`get_paint_parameters()`](https://asoc-org.github.io/apscp/reference/get_paint_parameters.md)
  : Get paint parameters

- [`has_mapbox_token()`](https://asoc-org.github.io/apscp/reference/has_mapbox_token.md)
  : Has Mapbox token?

- [`map_project()`](https://asoc-org.github.io/apscp/reference/map_project.md)
  : Map project

- [`mapgl_add_layer()`](https://asoc-org.github.io/apscp/reference/mapgl_add_layer.md)
  : Add layer

- [`mapgl_add_source()`](https://asoc-org.github.io/apscp/reference/mapgl_add_source.md)
  : Add source

- [`mapgl_clear_layer()`](https://asoc-org.github.io/apscp/reference/mapgl_clear_layer.md)
  : Clear layer

- [`mapgl_layer_id()`](https://asoc-org.github.io/apscp/reference/mapgl_layer_id.md)
  :

  Get mapgl layer identifier

- [`mapgl_source_id()`](https://asoc-org.github.io/apscp/reference/mapgl_source_id.md)
  :

  Get mapgl source identifier

- [`mapgl_source_layer_id()`](https://asoc-org.github.io/apscp/reference/mapgl_source_layer_id.md)
  :

  Get mapgl source layer identifier

- [`mapgl_source_url()`](https://asoc-org.github.io/apscp/reference/mapgl_source_url.md)
  :

  Get mapgl source URL.

## Reading and writing

Functions for reading and writing from disk and memory.

- [`deserialize_object()`](https://asoc-org.github.io/apscp/reference/deserialize_object.md)
  : Deserialize
- [`export_project()`](https://asoc-org.github.io/apscp/reference/export_project.md)
  : Export project
- [`read_builtin_project()`](https://asoc-org.github.io/apscp/reference/read_builtin_project.md)
  : Read builtin project
- [`read_dataset()`](https://asoc-org.github.io/apscp/reference/read_dataset.md)
  : Read dataset
- [`read_matrix()`](https://asoc-org.github.io/apscp/reference/read_matrix.md)
  : Read matrix
- [`read_project()`](https://asoc-org.github.io/apscp/reference/read_project.md)
  : Read project
- [`read_sf_data()`](https://asoc-org.github.io/apscp/reference/read_sf_data.md)
  : Read sf data from zip file
- [`serialize_object()`](https://asoc-org.github.io/apscp/reference/serialize_object.md)
  : Serialize object
- [`write_dataset()`](https://asoc-org.github.io/apscp/reference/write_dataset.md)
  : Write dataset
- [`write_matrix()`](https://asoc-org.github.io/apscp/reference/write_matrix.md)
  : Write matrix
- [`write_project()`](https://asoc-org.github.io/apscp/reference/write_project.md)
  : Write project
- [`write_sf_data()`](https://asoc-org.github.io/apscp/reference/write_sf_data.md)
  : Write sf data to zip file

## Sidebar widget

Functions for sidebar widget.

- [`acknowledgments_sidebar_pane()`](https://asoc-org.github.io/apscp/reference/acknowledgments_sidebar_pane.md)
  : Acknowledgments sidebar pane
- [`add_sidebar_control()`](https://asoc-org.github.io/apscp/reference/add_sidebar_control.md)
  : Add sidebar control
- [`contact_sidebar_pane()`](https://asoc-org.github.io/apscp/reference/contact_sidebar_pane.md)
  : Contact sidebar pane
- [`sidebar_close()`](https://asoc-org.github.io/apscp/reference/sidebar_close.md)
  : Close sidebar
- [`sidebar_disable()`](https://asoc-org.github.io/apscp/reference/sidebar_disable.md)
  : Disable sidebar
- [`sidebar_enable()`](https://asoc-org.github.io/apscp/reference/sidebar_enable.md)
  : Enable sidebar
- [`sidebar_open()`](https://asoc-org.github.io/apscp/reference/sidebar_open.md)
  : Open sidebar
- [`sidebar_pane()`](https://asoc-org.github.io/apscp/reference/sidebar_pane.md)
  : Sidebar pane
- [`sidebar_tabs()`](https://asoc-org.github.io/apscp/reference/sidebar_tabs.md)
  : Sidebar with tabs

## Mapper widget

Functions for widget to control map.

- [`mapperOutput()`](https://asoc-org.github.io/apscp/reference/mapper-shiny.md)
  [`renderMapper()`](https://asoc-org.github.io/apscp/reference/mapper-shiny.md)
  : Shiny bindings for mapper
- [`mapper()`](https://asoc-org.github.io/apscp/reference/mapper.md) :
  Mapper
- [`mapper_add_lock()`](https://asoc-org.github.io/apscp/reference/mapper_add_lock.md)
  : Add lock to map
- [`mapper_add_product()`](https://asoc-org.github.io/apscp/reference/mapper_add_product.md)
  : Add product to map
- [`mapper_add_solution()`](https://asoc-org.github.io/apscp/reference/mapper_add_solution.md)
  : Add solution to map
- [`mapper_sync()`](https://asoc-org.github.io/apscp/reference/mapper_sync.md)
  : Synchronize mapper

## Solver widget

Functions for widget to control solution settings.

- [`solverOutput()`](https://asoc-org.github.io/apscp/reference/solver-shiny.md)
  [`renderSolver()`](https://asoc-org.github.io/apscp/reference/solver-shiny.md)
  : Shiny bindings for solver
- [`solver()`](https://asoc-org.github.io/apscp/reference/solver.md) :
  Solver
- [`solver_add_lock()`](https://asoc-org.github.io/apscp/reference/solver_add_lock.md)
  : Add lock to solver
- [`solver_reset()`](https://asoc-org.github.io/apscp/reference/solver_reset.md)
  : Reset solver
- [`solver_sync()`](https://asoc-org.github.io/apscp/reference/solver_sync.md)
  : Synchronize solver settings

## Summarizer widget

Functions for widget to summarize solutions.

- [`summarizerOutput()`](https://asoc-org.github.io/apscp/reference/summarizer-shiny.md)
  [`renderSummarizer()`](https://asoc-org.github.io/apscp/reference/summarizer-shiny.md)
  : Shiny bindings for summarizer
- [`summarizer()`](https://asoc-org.github.io/apscp/reference/summarizer.md)
  : Summarizer
- [`summarizer_add_solution()`](https://asoc-org.github.io/apscp/reference/summarizer_add_solution.md)
  : Add solution to summarizer

## Contraster widget

Functions for widget to create a layer to contrast solutions.

- [`contrasterOutput()`](https://asoc-org.github.io/apscp/reference/contraster-shiny.md)
  [`renderContraster()`](https://asoc-org.github.io/apscp/reference/contraster-shiny.md)
  : Shiny bindings for contraster
- [`contraster()`](https://asoc-org.github.io/apscp/reference/contraster.md)
  : Contraster
- [`contraster_add_solution()`](https://asoc-org.github.io/apscp/reference/contraster_add_solution.md)
  : Add solution to contraster widget
- [`contraster_reset()`](https://asoc-org.github.io/apscp/reference/contraster_reset.md)
  : Reset contraster widget
- [`compute_contrast()`](https://asoc-org.github.io/apscp/reference/compute_contrast.md)
  : Compute contrast

## Heatmapper widget

Functions for widget to create heat maps from solutions.

- [`heatmapperOutput()`](https://asoc-org.github.io/apscp/reference/heatmapper-shiny.md)
  [`renderHeatmapper()`](https://asoc-org.github.io/apscp/reference/heatmapper-shiny.md)
  : Shiny bindings for heatmapper
- [`heatmapper()`](https://asoc-org.github.io/apscp/reference/heatmapper.md)
  : Heat mapper
- [`heatmapper_add_solution()`](https://asoc-org.github.io/apscp/reference/heatmapper_add_solution.md)
  : Add solution to heat mapper widget
- [`heatmapper_reset()`](https://asoc-org.github.io/apscp/reference/heatmapper_reset.md)
  : Reset heat mapper widget
- [`compute_heatmap()`](https://asoc-org.github.io/apscp/reference/compute_heatmap.md)
  : Compute heat map

## Downloader widget

Functions for widget to download data.

- [`downloaderOutput()`](https://asoc-org.github.io/apscp/reference/downloader-shiny.md)
  [`renderDownloader()`](https://asoc-org.github.io/apscp/reference/downloader-shiny.md)
  : Shiny bindings for downloader
- [`downloader()`](https://asoc-org.github.io/apscp/reference/downloader.md)
  : Downloader
- [`downloader_add_project_component()`](https://asoc-org.github.io/apscp/reference/downloader_add_project_component.md)
  : Add project component to downloader widget

## Tile server

Functions for creating a tile server.

- [`is_tile_server_active()`](https://asoc-org.github.io/apscp/reference/is_tile_server_active.md)
  : Is tile server active?
- [`tile_server_add_tile()`](https://asoc-org.github.io/apscp/reference/tile_server_add_tile.md)
  : Add a tile to tile server
- [`tile_server_dir()`](https://asoc-org.github.io/apscp/reference/tile_server_dir.md)
  : Tile server directory
- [`tile_server_start()`](https://asoc-org.github.io/apscp/reference/tile_server_start.md)
  : Start tile server
- [`tile_server_stop()`](https://asoc-org.github.io/apscp/reference/tile_server_stop.md)
  : Stop tile server

## Asynchronous processing

Functions for asynchronous processing

- [`mirai_async_start()`](https://asoc-org.github.io/apscp/reference/mirai_async_start.md)
  : Start asynchronous processing
- [`mirai_async_stop()`](https://asoc-org.github.io/apscp/reference/mirai_async_stop.md)
  : Stop asynchronous processing

## Simulation

Functions for simulating data.

- [`simulate_binary_legend()`](https://asoc-org.github.io/apscp/reference/simulate_binary_legend.md)
  : Simulate binary legend
- [`simulate_cache()`](https://asoc-org.github.io/apscp/reference/simulate_cache.md)
  : Simulate cache
- [`simulate_continuous_legend()`](https://asoc-org.github.io/apscp/reference/simulate_continuous_legend.md)
  : Simulate continuous legend
- [`simulate_pmtiles_file()`](https://asoc-org.github.io/apscp/reference/simulate_pmtiles_file.md)
  : Simulate PMtiles file
- [`simulate_prioritization_settings()`](https://asoc-org.github.io/apscp/reference/simulate_prioritization_settings.md)
  : Simulate prioritization settings
- [`simulate_project()`](https://asoc-org.github.io/apscp/reference/simulate_project.md)
  : Simulate project
- [`simulate_provenance()`](https://asoc-org.github.io/apscp/reference/simulate_provenance.md)
  : Simulate provenance
- [`simulate_solution_legend()`](https://asoc-org.github.io/apscp/reference/simulate_solution_legend.md)
  : Simulate solution legend
- [`simulate_spatial_data()`](https://asoc-org.github.io/apscp/reference/simulate_spatial_data.md)
  : Simulate spatial data

## Miscellaneous functions

Functions with assorted uses.

- [`alert_error()`](https://asoc-org.github.io/apscp/reference/alert_error.md)
  : Error alert

- [`as.data.frame(`*`<JsDataFrame>`*`)`](https://asoc-org.github.io/apscp/reference/as.data.frame.JsDataFrame.md)
  :

  Convert `JsDataFrame` object to data.frame

- [`as.list(`*`<JsDataFrameList>`*`)`](https://asoc-org.github.io/apscp/reference/as.list.JsDataFrameList.md)
  :

  Convert `JsDataFrameList` object to list object.

- [`cli_format_vector()`](https://asoc-org.github.io/apscp/reference/cli_format_vector.md)
  : Format atomic vector for printing.

- [`cli_list()`](https://asoc-org.github.io/apscp/reference/cli_list.md)
  : Print list

- [`color_palette()`](https://asoc-org.github.io/apscp/reference/color_palette.md)
  : Color palette

- [`compress_object()`](https://asoc-org.github.io/apscp/reference/compress_object.md)
  : Compress object

- [`decompress_object()`](https://asoc-org.github.io/apscp/reference/decompress_object.md)
  : Decompress object

- [`file_symlink()`](https://asoc-org.github.io/apscp/reference/file_symlink.md)
  : Symlink a file

- [`hash_prioritization_settings()`](https://asoc-org.github.io/apscp/reference/hash_prioritization_settings.md)
  : Hash prioritization settings key

- [`is_installed()`](https://asoc-org.github.io/apscp/reference/is_installed.md)
  : Is package installed?

- [`is_prioritization_settings()`](https://asoc-org.github.io/apscp/reference/is_prioritization_settings.md)
  : Is prioritization settings?

- [`is_relative_path()`](https://asoc-org.github.io/apscp/reference/is_relative_path.md)
  : Is relative path?

- [`sanitize_prioritization_settings()`](https://asoc-org.github.io/apscp/reference/sanitize_prioritization_settings.md)
  : Sanitize prioritization settings

- [`add_external_resources()`](https://asoc-org.github.io/apscp/reference/add_external_resources.md)
  : Add external resources to a Shiny application
