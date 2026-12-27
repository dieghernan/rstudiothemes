# rstudiothemes

Convert **Visual Studio Code**, **Positron** and **TextMate** theme
files to custom **RStudio** themes.

This package provides tools to convert **Visual Studio Code**,
**Positron** and **TextMate** theme files (`.json` and `.tmTheme`
formats) to **RStudio** `.rstheme` files. **RStudio** has supported
custom themes in `.rstheme` format since **RStudio** 1.2. See the
[**RStudio** theme creation
documentation](https://rstudio.github.io/rstudio-extensions/rstudio-theme-creation.html).

Note

This package is stable and maintained on a best-effort basis. I
currently prioritize **CRAN** compatibility and bug and regression fixes
over new features.

## Features

- Convert **Visual Studio Code**, **Positron** and **TextMate** theme
  files to **RStudio** `.rstheme` files.
- Convert themes in both directions between **TextMate** and **Visual
  Studio Code** or **Positron** formats.
- Install bundled ports of popular **Visual Studio Code** and
  **Positron** themes that are ready to use in **RStudio**.
- List, preview and remove bundled **RStudio** themes.
- Read theme files as tabular data for inspection or conversion
  workflows.

## Bundled themes

This package includes ports of several popular **Visual Studio Code**
and **Positron** themes, ready to use in **RStudio**. Use
[`install_rstudiothemes()`](https://dieghernan.github.io/rstudiothemes/dev/reference/rstudiothemes-actions.md)
to install them in your **RStudio** IDE:

``` r

rstudiothemes::install_rstudiothemes()

#> ✔ Installed 40 themes.
#> ℹ Use `rstudiothemes::list_rstudiothemes()` to list installed themes.
#> ℹ Use `rstudiothemes::try_rstudiothemes()` to preview installed themes.

rstudioapi::applyTheme("Winter is Coming Dark Blue")
```

![RStudio screenshot with the Winter is Coming Dark Blue theme applied.
The editor and surrounding panes have dark blue backgrounds, with R code
highlighted in contrasting
colors.](reference/figures/winteriscoming.png)

Available themes include popular choices such as Tokyo Night, Night Owl,
Winter is Coming, SynthWave 84, Nord and many more:

``` r

rstudiothemes::list_rstudiothemes(list_installed = FALSE)
#>  [1] "Andromeda"                  "ayu Dark"                  
#>  [3] "ayu Light"                  "Barbie Theme"              
#>  [5] "Bluloco Light"              "Bootstrap Dark"            
#>  [7] "Bootstrap Light"            "Catppuccin Latte"          
#>  [9] "Catppuccin Mocha"           "cobalt2"                   
#> [11] "CRAN"                       "Dracula2025"               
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

The bundled themes are also distributed in a single `.zip` file at
<https://dieghernan.github.io/rstudiothemes/dist/rstudiothemes.zip>.
Unzip the file and install the themes using the [**RStudio** IDE
interface](https://docs.posit.co/ide/user/ide/guide/ui/appearance.html).

## Installation

Read the documentation for the development version at
<https://dieghernan.github.io/rstudiothemes/dev/>.

You can install the development version of **rstudiothemes** with
**pak**:

``` r

# install.packages("pak")
pak::pak("dieghernan/rstudiothemes")
```

Alternatively, you can install **rstudiothemes** using
[**r-universe**](https://dieghernan.r-universe.dev/rstudiothemes):

``` r

# Install rstudiothemes in R:
install.packages(
  "rstudiothemes",
  repos = c(
    "https://dieghernan.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

## Try the online converter

The online **Shiny** app includes the main **rstudiothemes** conversion
features and lets you convert theme files in your browser:

<https://dieghernan-themeconverter.share.connect.posit.cloud/>

## Convert an existing theme

You can convert a **Visual Studio Code**, **Positron** or **TextMate**
theme file to an **RStudio** `.rstheme` file with this workflow:

1.  Start with a **Visual Studio Code**, **Positron** or **TextMate**
    theme file or a URL to an online theme.
2.  Use
    [`convert_to_rstudio_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_to_rstudio_theme.md)
    to convert and install it:

``` r

rstudiothemes::convert_to_rstudio_theme(
  "<path/to/file>",
  apply = TRUE,
  force = TRUE
)
```

To apply an installed theme in **RStudio**, choose
`Tools > Global Options > Appearance` and select it from the editor
theme list.

![RStudio Appearance options with an editor theme list and a
syntax-highlighted code preview. The Add button below the list opens a
file picker to install a theme.](reference/figures/rstudiogui.png)

### Convert between theme formats

The package also provides
[`convert_vs_to_tm_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_vs_to_tm_theme.md)
and
[`convert_tm_to_vs_theme()`](https://dieghernan.github.io/rstudiothemes/dev/reference/convert_tm_to_vs_theme.md)
for conversion between **Visual Studio Code**, **Positron** and
**TextMate** formats.

## Create themes from scratch

**rstudiothemes** does not provide a built-in theme editor. To create
themes from scratch, use one of these tools and then convert the result:

- **TextMate** `.tmTheme`: Use <https://tmtheme-editor.linuxbox.ninja/>.
  See also the official **RStudio** documentation on [creating
  themes](https://rstudio.github.io/rstudio-extensions/rstudio-theme-creation.html).
- **Visual Studio Code** `.json`: See the official **Visual Studio
  Code** documentation on [creating color
  themes](https://code.visualstudio.com/api/extension-guides/color-theme).

## Contributing

Contributions are welcome. To contribute:

1.  Open an issue to discuss your ideas or proposed changes.
2.  Fork the repository and create a feature branch.
3.  Submit a pull request with clear commit messages and descriptions.

## Citation

Hernangómez D (2026). *rstudiothemes: Create and Install Custom RStudio
Themes*.
[doi:10.32614/CRAN.package.rstudiothemes](https://doi.org/10.32614/CRAN.package.rstudiothemes).
<https://dieghernan.github.io/rstudiothemes/>.

A **BibTeX** entry for **LaTeX** users:

``` R
@Manual{R-rstudiothemes,
  title = {{rstudiothemes}: Create and Install Custom {RStudio} Themes},
  doi = {10.32614/CRAN.package.rstudiothemes},
  author = {Diego Hernangómez},
  year = {2026},
  version = {1.2.0.9000},
  url = {https://dieghernan.github.io/rstudiothemes/},
  abstract = {Create, convert and install custom RStudio editor themes from Visual Studio Code, Positron and TextMate theme files. Convert themes between TextMate, Visual Studio Code and Positron formats and install bundled ports of popular themes for use in RStudio. Inspect theme files as tabular data for custom conversion workflows.},
}
```
