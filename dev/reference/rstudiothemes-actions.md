# Manage **RStudio** themes

Install, list, preview or remove the **RStudio** themes included in
[rstudiothemes](https://CRAN.R-project.org/package=rstudiothemes). These
functions are adapted from selected rsthemes functions. [MIT
License](https://github.com/gadenbuie/rsthemes/blob/main/LICENSE.md)
Copyright © rsthemes authors.

**Important**: These functions only work in **RStudio** and return
`NULL` when called from other IDEs. The exception is
`list_rstudiothemes(list_installed = FALSE)`.

## Usage

``` r
install_rstudiothemes(
  style = c("all", "dark", "light"),
  themes = NULL,
  destdir = NULL
)

remove_rstudiothemes(style = c("all", "dark", "light"))

list_rstudiothemes(style = c("all", "dark", "light"), list_installed = TRUE)

try_rstudiothemes(style = c("all", "dark", "light"), themes = NULL, delay = 0)
```

## Arguments

- style:

  Theme group: `"all"` (default), `"dark"` or `"light"`.

- themes:

  Optional character vector of theme names. If provided, only these
  themes are used and `style` is ignored.

- destdir:

  Optional directory for `.rstheme` files. By default, themes are
  installed with
  [`rstudioapi::addTheme()`](https://rstudio.github.io/rstudioapi/reference/addTheme.html).
  Use this argument to copy themes to another directory instead. The
  directory is created if needed and existing files are overwritten.

- list_installed:

  If `TRUE` (default), list installed
  [rstudiothemes](https://CRAN.R-project.org/package=rstudiothemes)
  themes. If `FALSE`, list themes available in the package.

- delay:

  Number of seconds to wait before advancing automatically. If `0`
  (default), wait for you to type a choice and press Enter after each
  theme.

## Value

`install_rstudiothemes()` and `remove_rstudiothemes()` are called for
their side effects. They invisibly return a
[character](https://rdrr.io/r/base/character.html) string identifying
the final [cli](https://CRAN.R-project.org/package=cli) message, or
[NULL](https://rdrr.io/r/base/NULL.html) if there are no themes to
install or remove. Outside **RStudio**, they return `NULL` visibly.

`list_rstudiothemes()` returns a
[character](https://rdrr.io/r/base/character.html) vector of theme
names, or [NULL](https://rdrr.io/r/base/NULL.html) invisibly if no
bundled themes are installed. It returns `NULL` visibly outside
**RStudio** when `list_installed = TRUE`.

`try_rstudiothemes()` is called for its side effects. It previews
installed bundled themes and restores your original theme when you quit
or finish the preview, invisibly returning a
[character](https://rdrr.io/r/base/character.html) string identifying
the final [cli](https://CRAN.R-project.org/package=cli) message. If you
choose to keep a theme, it leaves that theme active and invisibly
returns [NULL](https://rdrr.io/r/base/NULL.html). Outside **RStudio**,
it returns `NULL` visibly.

## Functions

- `install_rstudiothemes()` installs bundled themes.

- `remove_rstudiothemes()` removes installed copies of bundled themes.

- `list_rstudiothemes()` lists installed or available themes.

- `try_rstudiothemes()` previews installed bundled themes.

## Bundled themes

[rstudiothemes](https://CRAN.R-project.org/package=rstudiothemes)
includes **RStudio** themes based on the following editor themes:

- Andromeda Theme by Eliver Lara (MIT License).

- Ayu Theme by teabyii (MIT License).

- [Barbie Theme](https://github.com/mihtoa/barbie-theme) by Milene
  Toazza (MIT License).

- [Bluloco Light Theme](https://github.com/uloco/theme-bluloco-light) by
  Umut Topuzoglu (GNU Lesser General Public License version 3).

- Bootstrap Light and Dark Themes by
  [Bootstrap](https://getbootstrap.com/) (MIT License).

- Catppuccin Theme by [Catppuccin](https://catppuccin.com/) (MIT
  License).

- Cobalt2 Theme by Wes Bos (MIT License).

- CRAN Theme by dieghernan, based on the **CRAN** (**R Project**)
  website theme created with **Pandoc** (MIT License).

- Dracula Theme by [Dracula](https://draculatheme.com/) (MIT License).

- GitHub Dark and Light Themes by GitHub (MIT License).

- JellyFish Theme by Pawel Borkar (Apache License 2.0).

- Matcha Theme by Luca Falasco (MIT License).

- Matrix Theme by UstymUkhman (MIT License).

- Night Owl Dark and Light Themes (no italics) by Sarah Drasner (MIT
  License).

- Nord Theme by Arctic Ice Studio (MIT License).

- OKSolar Theme by dieghernan (MIT License).

- One Dark Pro Theme by binaryify (MIT License).

- Overflow Theme by dieghernan (MIT License).

- Panda Syntax Theme by Panda Theme (no license declared).

- Positron Dark and Light Themes by dieghernan, inspired by the
  **Positron IDE** (MIT License).

- Selenized Themes by dieghernan (MIT License).

- Skeletor Syntax Theme by dieghernan (MIT License).

- SynthWave '84 Theme by Robb Owen (MIT License).

- Tokyo Night Theme by Enkia (MIT License).

- Visual Studio Code Dark and Light Themes by Microsoft (MIT License).

- Winter is Coming Theme by John Papa (MIT License).

## References

Aden-Buie G (2026). *rsthemes: Full Themes for **RStudio*** v1.2+.
rsthemes version 0.5.1, commit 48fc078f772e5e63669bc9773eabc8e9cdc7f699,
<https://github.com/gadenbuie/rsthemes>.

## See also

[`convert_to_rstudio_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_to_rstudio_theme.md)
to convert and install a custom theme file.

## Author

Garrick Aden-Buie <https://github.com/gadenbuie>

## Examples

``` r
list_rstudiothemes(list_installed = FALSE)
#>  [1] "Andromeda"                  "ayu Dark"                  
#>  [3] "ayu Light"                  "Barbie Theme"              
#>  [5] "Bluloco Light"              "Bootstrap Dark"            
#>  [7] "Bootstrap Light"            "CRAN"                      
#>  [9] "Catppuccin Latte"           "Catppuccin Mocha"          
#> [11] "cobalt2"                    "Dracula2025"               
#> [13] "GitHub Dark"                "GitHub Light"              
#> [15] "JellyFish Theme"            "Matcha"                    
#> [17] "Matrix"                     "Night Owl"                 
#> [19] "Night Owl Light"            "Nord"                      
#> [21] "OKSolar Dark"               "OKSolar Light"             
#> [23] "OKSolar Sky"                "One Dark Pro"              
#> [25] "Overflow Dark"              "Overflow Light"            
#> [27] "Panda Syntax"               "Positron Dark"             
#> [29] "Positron Light"             "Selenized Dark"            
#> [31] "Selenized Light"            "Skeletor Syntax"           
#> [33] "SynthWave 84"               "Tokyo Night"               
#> [35] "Tokyo Night Light"          "Tokyo Night Storm"         
#> [37] "VSCode Dark"                "VSCode Light"              
#> [39] "Winter is Coming Dark Blue" "Winter is Coming Light"    
```
