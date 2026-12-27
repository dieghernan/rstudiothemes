# Convert a theme file to **RStudio**

Convert a `.tmTheme` or `.json` file that defines a **TextMate**,
**Visual Studio Code** or **Positron** theme and write the equivalent
**RStudio** theme file (`.rstheme`).

Optionally, the generated theme can be installed and applied to the
**RStudio** IDE.

**Important**: This function only works in **RStudio**. It returns
`NULL` when called from other IDEs.

## Usage

``` r
convert_to_rstudio_theme(
  path,
  outfile = tempfile(fileext = ".rstheme"),
  name = NULL,
  use_italics = TRUE,
  output_style = "expanded",
  force = FALSE,
  apply = FALSE
)
```

## Arguments

- path:

  Path or URL to a **TextMate** theme file (`.tmTheme` format) or a
  **Visual Studio Code** or **Positron** theme file (`.json` format).

- outfile:

  Path where the resulting file will be written. Defaults to a temporary
  file created with
  [`tempfile()`](https://rdrr.io/r/base/tempfile.html).

- name:

  Theme name. If `NULL`, the name from the input file is used.

- use_italics:

  Logical. If `TRUE` (default), keep the italics that the source theme
  defines for code. If `FALSE`, remove them, since some themes may look
  better without italics.

- output_style:

  Bracketing and formatting style of the CSS output. Possible styles:
  `"nested"`, `"expanded"`, `"compact"`, and `"compressed"`.

- force:

  Logical. If `TRUE`, install the theme and overwrite an installed theme
  with the same name. Defaults to `FALSE`.

- apply:

  Logical. If `TRUE`, install the theme and apply it with
  [`rstudioapi::applyTheme()`](https://rstudio.github.io/rstudioapi/reference/applyTheme.html).
  Defaults to `FALSE`.

## Value

A [character](https://rdrr.io/r/base/character.html) string containing
the path to the `.rstheme` file written to `outfile`, or
[NULL](https://rdrr.io/r/base/NULL.html) outside **RStudio**. If `force`
or `apply` is `TRUE`, this function also attempts to install the theme.
If `apply` is `TRUE` and installation does not raise an error, it
applies the theme to your **RStudio** IDE.

## Details

**RStudio** supports custom editor themes in two formats, `.tmTheme` and
`.rstheme`. The `.tmTheme` format originated with **TextMate** and has
become a common theme format. [This tmTheme
editor](https://tmtheme-editor.linuxbox.ninja/) hosts a large collection
of `.tmTheme` files. The `.rstheme` format is specific to **RStudio**.

To install a theme file, go to
`Tools > Global Options > Appearance > Add`. To switch themes, select
one from the editor theme list under
`Tools > Global Options > Appearance`.

![RStudio Appearance settings, with Add to import a theme
file](figures/rstudiogui.png)

For more information, see
<https://docs.posit.co/ide/user/ide/guide/ui/appearance.html>.

## See also

- [`read_vs_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/read_vs_theme.md)
  and
  [`read_tm_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/read_tm_theme.md)
  to inspect input theme files.

- [`install_rstudiothemes()`](https://dieghernan.github.io/rstudiothemes/dev/reference/rstudiothemes-actions.md)
  to install bundled themes.

- [`rstudioapi::addTheme()`](https://rstudio.github.io/rstudioapi/reference/addTheme.html)
  and
  [`rstudioapi::applyTheme()`](https://rstudio.github.io/rstudioapi/reference/applyTheme.html)
  to install or apply an **RStudio** theme directly.

Theme file converters:
[`convert_tm_to_vs_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_tm_to_vs_theme.md),
[`convert_vs_to_tm_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_vs_to_tm_theme.md)

## Examples

``` r
if (on_rstudio() && interactive()) {
  vstheme <- system.file("ext/skeletor-syntax-color-theme.json",
    package = "rstudiothemes"
  )

  # Apply the theme for 10 seconds to demonstrate the effect.
  current_theme <- rstudioapi::getThemeInfo()$editor

  # Print the current theme name.
  current_theme
  convert_to_rstudio_theme(vstheme,
    name = "A testing theme",
    apply = TRUE, force = TRUE
  )

  Sys.sleep(10)

  rstudioapi::applyTheme(current_theme)
  rstudioapi::removeTheme("A testing theme")
}
#> ! Detected GUI "X11".
```
