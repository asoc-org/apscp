# Shiny bindings for downloader

Output and render functions for using downloader within Shiny
applications and interactive Rmd documents.

## Usage

``` r
downloaderOutput(outputId, width = "100%", height = "400px")

renderDownloader(expr, env = parent.frame(), quoted = FALSE)
```

## Arguments

- outputId:

  output variable to read from

- width, height:

  Must be a valid CSS unit (like `'100%'`, `'400px'`, `'auto'`) or a
  number, which will be coerced to a string and have `'px'` appended.

- expr:

  An expression that generates a downloader

- env:

  The environment in which to evaluate `expr`.

- quoted:

  Is `expr` a quoted expression (with
  [`quote()`](https://rdrr.io/r/base/substitute.html))? This is useful
  if you want to save an expression in a variable.

## See also

Other downloader:
[`downloader()`](https://asoc-org.github.io/apscp/reference/downloader.md),
[`downloader_add_project_component()`](https://asoc-org.github.io/apscp/reference/downloader_add_project_component.md)
