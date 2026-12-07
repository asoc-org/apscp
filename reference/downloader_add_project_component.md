# Add project component to downloader widget

Add a project component to a
[`downloader()`](https://asoc-org.github.io/apscp/reference/downloader.md)
widget.

## Usage

``` r
downloader_add_project_component(
  id,
  x,
  session = shiny::getDefaultReactiveDomain()
)
```

## Arguments

- id:

  `character` value with identifier for
  [`downloader()`](https://asoc-org.github.io/apscp/reference/downloader.md)
  widget.

- x:

  [`new_solution()`](https://asoc-org.github.io/apscp/reference/new_solution.md),
  [`new_lock()`](https://asoc-org.github.io/apscp/reference/new_lock.md),
  or
  [`new_product()`](https://asoc-org.github.io/apscp/reference/new_product.md)
  object.

- session:

  `session` object passed to function given to `shinyServer`. Default is
  [`shiny::getDefaultReactiveDomain()`](https://rdrr.io/pkg/shiny/man/domains.html).

## See also

Other downloader:
[`downloader()`](https://asoc-org.github.io/apscp/reference/downloader.md),
[`downloader-shiny`](https://asoc-org.github.io/apscp/reference/downloader-shiny.md)

## Examples

``` r
if (FALSE) { # interactive()
# run example app showing a download widget
run_example_app("downloader")
}
```
