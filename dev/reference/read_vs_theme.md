# Read and parse a **Visual Studio Code** or **Positron** theme file

Read a `.json` file representing a **Visual Studio Code** or
**Positron** theme.

`read_positron_theme()` is an alias for `read_vs_theme()`.

## Usage

``` r
read_vs_theme(path)

read_positron_theme(path)
```

## Arguments

- path:

  Path or URL to a **Visual Studio Code** or **Positron** theme file in
  `.json` format.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
containing the theme metadata, color settings and token scopes. Its main
columns are `section`, `name`, `scope`, `value`, `foreground`,
`background` and `fontStyle`.

## See also

[`convert_vs_to_tm_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_vs_to_tm_theme.md)
and
[`convert_to_rstudio_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_to_rstudio_theme.md)
to convert **Visual Studio Code** or **Positron** themes.

Theme file readers:
[`read_tm_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/read_tm_theme.md)

## Examples

``` r
vstheme <- system.file("ext/test-color-theme.json",
  package = "rstudiothemes"
)
read_vs_theme(vstheme)
#> # A tibble: 706 × 7
#>    section   name                  scope value   foreground background fontStyle
#>    <chr>     <chr>                 <chr> <chr>   <chr>      <lgl>      <chr>    
#>  1 highlevel name                  NA    Tokyo … NA         NA         NA       
#>  2 highlevel author                NA    Enkia   NA         NA         NA       
#>  3 highlevel type                  NA    dark    NA         NA         NA       
#>  4 colors    foreground            NA    NA      #787C99    NA         NA       
#>  5 colors    descriptionForeground NA    NA      #515670    NA         NA       
#>  6 colors    disabledForeground    NA    NA      #545C7E    NA         NA       
#>  7 colors    focusBorder           NA    NA      #545C7E33  NA         NA       
#>  8 colors    errorForeground       NA    NA      #515670    NA         NA       
#>  9 colors    widget.shadow         NA    NA      #FFFFFF00  NA         NA       
#> 10 colors    scrollbar.shadow      NA    NA      #00000033  NA         NA       
#> # ℹ 696 more rows
```
