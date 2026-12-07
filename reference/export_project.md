# Export project

Write a geogackage to disk that conains data from a project.

## Usage

``` r
export_project(x, path, ids = NULL)
```

## Arguments

- x:

  [`Project`](https://asoc-org.github.io/apscp/reference/Project.md)
  object.

- path:

  `character` file path to save the geopackage file. Note that `path`
  must have a `.zip` or `.gpkg` file extension.

- ids:

  `character` vector of identifiers for project components to save
  (e.g.,
  [`new_feature()`](https://asoc-org.github.io/apscp/reference/new_feature.md),
  [`new_lock()`](https://asoc-org.github.io/apscp/reference/new_lock.md),
  [`new_cost()`](https://asoc-org.github.io/apscp/reference/new_cost.md),
  [`new_solution()`](https://asoc-org.github.io/apscp/reference/new_solution.md),
  or
  [`new_product()`](https://asoc-org.github.io/apscp/reference/new_product.md)
  objects). Defaults `NULL` such that data for all project components
  are saved.

## Value

An invisible `TRUE`.

## See also

Other functions for reading and writing data:
[`deserialize_object()`](https://asoc-org.github.io/apscp/reference/deserialize_object.md),
[`read_builtin_project()`](https://asoc-org.github.io/apscp/reference/read_builtin_project.md),
[`read_dataset()`](https://asoc-org.github.io/apscp/reference/read_dataset.md),
[`read_matrix()`](https://asoc-org.github.io/apscp/reference/read_matrix.md),
[`read_project()`](https://asoc-org.github.io/apscp/reference/read_project.md),
[`read_sf_data()`](https://asoc-org.github.io/apscp/reference/read_sf_data.md),
[`serialize_object()`](https://asoc-org.github.io/apscp/reference/serialize_object.md),
[`write_dataset()`](https://asoc-org.github.io/apscp/reference/write_dataset.md),
[`write_matrix()`](https://asoc-org.github.io/apscp/reference/write_matrix.md),
[`write_project()`](https://asoc-org.github.io/apscp/reference/write_project.md),
[`write_sf_data()`](https://asoc-org.github.io/apscp/reference/write_sf_data.md)
