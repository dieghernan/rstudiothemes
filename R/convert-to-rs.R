#' Convert a theme file to **RStudio**
#'
#' @description
#' Convert a `.tmTheme` or `.json` file that defines a **TextMate**,
#' **Visual Studio Code** or **Positron** theme and write the equivalent
#' **RStudio** theme file (`.rstheme`).
#'
#' Optionally, the generated theme can be installed and applied to the
#' **RStudio** IDE.
#'
#' **Important**: This function only works in **RStudio**. It returns `NULL`
#' when called from other IDEs.
#'
#' @details
#' **RStudio** supports custom editor themes in two formats, `.tmTheme` and
#' `.rstheme`. The `.tmTheme` format originated with **TextMate** and has become
#' a common theme format. [This tmTheme
#' editor](https://tmtheme-editor.linuxbox.ninja/) hosts a large collection of
#' `.tmTheme` files. The `.rstheme` format is specific to **RStudio**.
#'
#' To install a theme file, go to `Tools > Global Options > Appearance > Add`.
#' To switch themes, select one from the editor theme list under
#' `Tools > Global Options > Appearance`.
#'
#' \if{html}{
#'   \out{<div style="text-align: center">}
#'
#'    \figure{rstudiogui.png}{options:
#'        alt="RStudio Appearance settings, with Add to import a theme file"
#'        style="max-width:80\%;"}
#'
#'    \out{</div>}
#' }
#'
#' For more information, see
#' <https://docs.posit.co/ide/user/ide/guide/ui/appearance.html>.
#'
#' @param path Path or URL to a **TextMate** theme file (`.tmTheme` format) or a
#'   **Visual Studio Code** or **Positron** theme file (`.json` format).
#' @param use_italics Logical. If `TRUE` (default), keep the italics that the
#'   source theme defines for code. If `FALSE`, remove them, since some themes
#'   may look better without italics.
#' @param force Logical. If `TRUE`, install the theme and overwrite an installed
#'   theme with the same name. Defaults to `FALSE`.
#' @inheritParams sass::sass_options output_style
#' @inheritParams convert_vs_to_tm_theme outfile name
#' @param apply Logical. If `TRUE`, install the theme and apply it with
#'   [rstudioapi::applyTheme()]. Defaults to `FALSE`.
#'
#' @returns
#' A [character][base::character] string containing the path to the `.rstheme`
#' file written to `outfile`, or [NULL][base::NULL] outside **RStudio**. If
#' `force` or `apply` is `TRUE`, this function also attempts to install the
#' theme. If `apply` is `TRUE` and installation does not raise an error, it
#' applies the theme to your **RStudio** IDE.
#'
#' @seealso
#' - [read_vs_theme()] and [read_tm_theme()] to inspect input theme files.
#' - [install_rstudiothemes()] to install bundled themes.
#' - [rstudioapi::addTheme()] and [rstudioapi::applyTheme()] to install or apply
#'   an **RStudio** theme directly.
#' @family converters
#' @export
#' @encoding UTF-8
#'
#' @examples
#' if (on_rstudio() && interactive()) {
#'   vstheme <- system.file("ext/skeletor-syntax-color-theme.json",
#'     package = "rstudiothemes"
#'   )
#'
#'   # Apply the theme for 10 seconds to demonstrate the effect.
#'   current_theme <- rstudioapi::getThemeInfo()$editor
#'
#'   # Print the current theme name.
#'   current_theme
#'   convert_to_rstudio_theme(vstheme,
#'     name = "A testing theme",
#'     apply = TRUE, force = TRUE
#'   )
#'
#'   Sys.sleep(10)
#'
#'   rstudioapi::applyTheme(current_theme)
#'   rstudioapi::removeTheme("A testing theme")
#' }
convert_to_rstudio_theme <- function(
  path,
  outfile = tempfile(fileext = ".rstheme"),
  name = NULL,
  use_italics = TRUE,
  output_style = "expanded",
  force = FALSE,
  apply = FALSE
) {
  if (!require_rstudio("convert_to_rstudio_theme")) {
    return(NULL)
  }

  # Validate inputs.
  if (missing(path)) {
    cli::cli_abort("The {.arg path} argument is required.")
  }

  ext <- tools::file_ext(path)
  valid_ext <- c("tmTheme", "json")

  if (!ext %in% valid_ext) {
    cli::cli_abort(paste0(
      "The {.arg path} argument must be a {.or {.file {valid_ext}}} file",
      ", not {.val {ext}}."
    ))
  }

  if (ext == "json") {
    tm_temp <- tempfile(fileext = ".tmTheme")
    path <- convert_vs_to_tm_theme(path, tm_temp, name = name)
  } else if (grepl("^http", path)) {
    # Download only TextMate files here because
    # `convert_vs_to_tm_theme()` already downloads Visual Studio Code themes.
    path <- local_theme_file(path, "tmTheme")
  }

  tmcols <- read_tm_theme(path)

  # Map top-level colors.
  tb_hlp_top <- dplyr::tibble(name = "caret", rstheme = ".ace_cursor")

  # Adjust ruler color based on theme specification preferences.
  # TextMate themes don't standardize ruler color, so prioritize invisibles,
  # then guide, then gutter for contrast against the background.
  ruler_map <- c("invisibles", "guide", "gutter")
  bg_col <- tmcols[tmcols$section == "colors" & tmcols$name == "background", ]
  tm_sub <- tmcols[tmcols$name %in% ruler_map, ]
  tm_sub <- tm_sub[tm_sub$foreground != bg_col$foreground, ]
  ruler_map <- ensure_null(ruler_map[ruler_map %in% tm_sub$name][1])

  if (!is.null(ruler_map)) {
    tb_hlp_top <- dplyr::bind_rows(
      tb_hlp_top,
      data.frame(name = ruler_map, rstheme = ".ace_print-margin")
    )
  }

  tmcols_top <- dplyr::inner_join(tmcols, tb_hlp_top, by = "name")

  # Add the indent guide.
  if ("guide" %in% tmcols$name) {
    indent_guide <- tmcols[tmcols$name == "guide", ]
    indent_guide$rstheme <- ".ace_indent-guide"

    tmcols_top <- dplyr::bind_rows(tmcols_top, indent_guide[1, ])
  }

  keepvals <- c("rstheme", "foreground", "background", "fontStyle")
  rstheme_top <- tmcols_top[, keepvals]

  # Map `.tmTheme` scopes to ACE editor CSS rules.
  tmcols_scopes <- tmcols[
    !is.na(tmcols$scope),
    c("scope", "foreground", "background", "fontStyle")
  ]

  # Remove empty specifications.
  empty_row <- is.na(tmcols_scopes$foreground) &
    is.na(tmcols_scopes$background) &
    is.na(tmcols_scopes$fontStyle)

  tmcols_scopes <- tmcols_scopes[!empty_row, ]

  # Modify selected scopes for the ACE editor.
  # Rename link-like scopes to `markup.href`.
  tmcols_scopes[
    grepl(
      "markup[\\S]*link|link[\\S]*markdown",
      tmcols_scopes$scope,
      perl = TRUE
    ),
  ]$scope <- "markup.href"

  # Duplicate `markup.heading` scopes as `heading`.
  heading <- tmcols_scopes[
    grepl("markup.heading", tmcols_scopes$scope, fixed = TRUE),
  ]
  heading$scope <- "heading"
  tmcols_scopes <- rbind(tmcols_scopes, heading)

  # Normalize meta tag scopes.
  metan <- c("entity.name.tag.html", "meta.tag")
  tmcols_scopes[tmcols_scopes$scope %in% metan, ]$scope <- "meta.tag"

  # Add the XML pseudo-scope.
  xmlpe <- tmcols_scopes[tmcols_scopes$scope == "comment", ]
  xmlpe$scope <- "xml-pe"
  tmcols_scopes <- rbind(tmcols_scopes, xmlpe)

  tmcols_scopes_end <- create_ace_cascade(tmcols_scopes)

  # Combine the rules and derive font weight and style.
  end_df <- dplyr::bind_rows(rstheme_top, tmcols_scopes_end)

  end_df$fontweight <- ifelse(
    grepl("bold", end_df$fontStyle, ignore.case = TRUE),
    "bold",
    NA
  )

  if (use_italics) {
    end_df$fontstyle <- ifelse(
      grepl("italic", end_df$fontStyle, ignore.case = TRUE),
      "italic",
      NA
    )
  } else {
    end_df$fontstyle <- NA
  }

  new_css <- c("/* CSS rules from the TextMate theme */", "")

  for (cssrule in end_df$rstheme) {
    thisval <- end_df[end_df$rstheme == cssrule, ]
    if (cssrule %in% c(".ace_print-margin")) {
      thisrule <- paste0(cssrule, " {background: ", thisval$foreground, ";}")
      new_css <- c(new_css, thisrule, "")
    } else if (cssrule %in% c(".ace_indent-guide")) {
      thisrule <- paste0(
        ".ace_line .ace_indent-guide { background: linear-gradient(to left, ",
        thisval$foreground,
        " 1px, transparent 1px, transparent); }"
      )
      new_css <- c(new_css, thisrule, "")
    } else {
      newr <- list(
        color = thisval$foreground,
        "background-color" = thisval$background,
        "font-weight" = thisval$fontweight,
        "font-style" = thisval$fontstyle
      )
      newr_clean <- newr[!is.na(newr)]
      if (length(newr_clean) == 0) {
        # Skip empty rules.
        next
      }
      specs <- paste0(names(newr_clean), ": ", newr_clean, ";", collapse = " ")
      thisrule <- paste0(cssrule, " {", specs, "}")
      new_css <- c(new_css, thisrule, "")
    }
  }

  # Build ----
  # Create the initial RStudio theme compilation.
  uuid <- generate_uuid()
  tmp <- file.path(tempdir(), uuid)
  dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
  # Keep the RStudio converter from adding italics back from the source theme.
  if (!use_italics) {
    path <- remove_tmtheme_italics(path)
  }
  theme_name <- rstudioapi_convert_theme(
    path,
    add = FALSE,
    output_location = tmp,
    force = TRUE
  )

  # Read the generated RStudio theme CSS.
  tmpfile <- list.files(tmp, full.names = TRUE)
  themelines <- readLines(tmpfile)

  # Replace the theme name if requested.
  if (!is.null(name)) {
    themelines[grepl("rs-theme-name", themelines, fixed = TRUE)] <- paste(
      "/* rs-theme-name:",
      name,
      "*/"
    )

    theme_name <- name
  }

  themelines <- gsub("blur(1px)", "brightness(75%)", themelines, fixed = TRUE)

  vtext <- paste0("/* Generated with the rstudiothemes R package */")

  # Map high-level colors to Sass variable names.
  hl_sass <- dplyr::tibble(
    section = "colors",
    name = c("foreground", "background", "caret", "selection"),
    var = c("fg", "bg", "accent", "selection")
  )

  hl_vars <- dplyr::inner_join(tmcols, hl_sass, by = c("section", "name"))
  comm <- tmcols[grepl("comment", tmcols$scope, fixed = TRUE), ]$foreground
  sass_vars <- c(
    paste0("$", hl_vars$var, ": ", hl_vars$foreground, ";"),
    paste0("$comment: ", comm[!is.na(comm)][1], ";")
  )

  additional <- c(
    sass_vars,
    readLines(system.file("scss/_themed_ide.scss", package = "rstudiothemes"))
  )

  themelines <- c(themelines, vtext, "", new_css, additional)

  # Write the theme.
  sass_sass(
    themelines,
    output = outfile,
    cache = FALSE,
    options = sass_options(output_style = output_style)
  )

  install_converted_theme(outfile, theme_name, force, apply)

  outfile
}

#' Remove italics from a TextMate theme
#'
#' @param path Path to a local `.tmTheme` file, which is not modified.
#' @returns The path to a temporary copy without `italic` in its `fontStyle`
#'   settings. Other font styles are preserved.
#' @noRd
remove_tmtheme_italics <- function(path) {
  doc <- xml2::read_xml(path)
  styles <- xml2::xml_find_all(
    doc,
    paste0(
      "//key[normalize-space() = 'fontStyle']",
      "/following-sibling::*[1][self::string]"
    )
  )
  no_italics <- gsub("italic", "", xml2::xml_text(styles), ignore.case = TRUE)
  xml2::xml_set_text(styles, normalize_theme_text(no_italics))

  outfile <- tempfile(fileext = ".tmTheme")
  xml2::write_xml(doc, outfile)

  outfile
}

#' Install and optionally apply a converted theme
#'
#' Installation errors and warnings are reported as messages. The theme is not
#' applied if installation throws an error.
#'
#' @param outfile Path to the `.rstheme` file.
#' @param theme_name Name of the theme to apply.
#' @param force,apply Logical. Install the theme if either is `TRUE`. `force`
#'   overwrites an existing theme and `apply` also applies it.
#' @returns Called for its side effects.
#' @noRd
install_converted_theme <- function(outfile, theme_name, force, apply) {
  if (any(apply, force)) {
    cli::cli_alert_info("Installing RStudio theme {.val {theme_name}}.")

    capture_log <- tryCatch(
      rstudioapi_add_theme(outfile, force = force),
      error = function(e) {
        e
      },
      warning = function(e) {
        e
      }
    )
    install_failed <- "error" %in% attr(capture_log, "class")
    if ("warning" %in% attr(capture_log, "class")) {
      cli::cli_alert_warning("{capture_log$message}")
    } else if (install_failed) {
      cli::cli_alert_danger("{capture_log$message}")
    } else {
      cli::cli_alert_success("Installed theme {.val {capture_log}}.")
    }
    if (apply && !install_failed) {
      cli::cli_alert_info("Applying theme {.val {theme_name}}.")
      rstudioapi_apply_theme(theme_name)
    }
  }
}

# nocov start
#' Mockable wrapper for `rstudioapi::convertTheme()`
#'
#' @param path,add,output_location,force Passed to
#'   `rstudioapi::convertTheme()`.
#' @returns The value returned by `rstudioapi::convertTheme()`.
#' @noRd
rstudioapi_convert_theme <- function(
  path,
  add = FALSE,
  output_location = tempdir(),
  force = TRUE
) {
  rstudioapi::convertTheme(
    path,
    add = add,
    outputLocation = output_location,
    force = force
  )
}

#' Mockable wrapper for `sass::sass()`
#'
#' @param input,output,cache,options Passed to `sass::sass()`.
#' @returns The value returned by `sass::sass()`.
#' @noRd
sass_sass <- function(input, output, cache = FALSE, options = sass_options()) {
  sass::sass(input, output = output, cache = cache, options = options)
}

#' Mockable wrapper for `sass::sass_options()`
#'
#' @param output_style Passed to `sass::sass_options()`.
#' @returns The value returned by `sass::sass_options()`.
#' @noRd
sass_options <- function(output_style = "expanded") {
  sass::sass_options(output_style = output_style)
}
# nocov end

#' Convert TextMate scopes to ACE rules
#'
#' Scopes with spaces or more than three components are dropped. Missing parent
#' scopes inherit colors, but not `fontStyle`, from their children.
#'
#' @param tmcols_scopes Data frame with columns `scope`, `foreground`,
#'   `background` and `fontStyle`.
#' @returns A data frame with one row per scope and columns `rstheme`,
#'   `foreground`, `background` and `fontStyle`.
#' @noRd
create_ace_cascade <- function(tmcols_scopes) {
  full <- tmcols_scopes
  style_cols <- c("scope", "foreground", "background", "fontStyle")
  full[style_cols] <- lapply(full[style_cols], as.character)
  full <- dplyr::distinct(full, .keep_all = FALSE)

  # Exclude scopes containing spaces (pseudo-CSS).
  full <- full[!grepl(" ", full$scope, fixed = TRUE), ]

  # Classify scopes by hierarchy level.
  level <- vapply(
    full$scope,
    function(x) {
      ll <- gregexpr(".", x, fixed = TRUE)
      if (-1 %in% ll) {
        return(1)
      }

      length(unlist(ll)) + 1
    },
    FUN.VALUE = numeric(1)
  )

  level <- unname(level)

  lev3 <- full[level == 3, ]
  lev2 <- full[level == 2, ]
  lev1 <- full[level == 1, ]

  # Ensure a single value for each scope at level 3.
  lev3 <- more_freq_rule(lev3)

  # Enrich level-2 scopes with color information from level 3.
  lev2_xtra <- lev3

  # Do not inherit `fontStyle` from level 3.
  lev2_xtra$fontStyle <- NA_character_

  lev2_xtra$scope <- vapply(
    lev3$scope,
    function(x) {
      l <- unlist(strsplit(x, split = ".", fixed = TRUE))

      paste0(l[seq_len(2)], collapse = ".")
    },
    FUN.VALUE = character(1)
  )

  lev2_xtra <- more_freq_rule(lev2_xtra)

  lev2_end <- dplyr::bind_rows(
    lev2,
    lev2_xtra[!lev2_xtra$scope %in% lev2$scope, ]
  )

  lev2_end <- more_freq_rule(lev2_end)

  # Enrich level-1 scopes with color information from level 2.
  lev1_xtra <- lev2_end

  # Do not inherit `fontStyle` from level 2.
  lev1_xtra$fontStyle <- NA_character_

  lev1_xtra$scope <- vapply(
    lev2_end$scope,
    function(x) {
      l <- unlist(strsplit(x, split = ".", fixed = TRUE))

      l[1]
    },
    FUN.VALUE = character(1)
  )
  lev1_xtra <- more_freq_rule(lev1_xtra)

  lev1_end <- dplyr::bind_rows(
    lev1,
    lev1_xtra[!lev1_xtra$scope %in% lev1$scope, ]
  )

  lev1_end <- more_freq_rule(lev1_end)

  final_ace <- dplyr::bind_rows(lev1_end, lev2_end, lev3)
  final_ace <- more_freq_rule(final_ace)
  final_ace <- final_ace[!duplicated(final_ace$scope), ]
  final_ace <- final_ace[order(final_ace$scope), ]
  final_ace$rstheme <- paste0(
    ".ace_",
    gsub(".", ".ace_", final_ace$scope, fixed = TRUE)
  )
  final_ace[, c("rstheme", "foreground", "background", "fontStyle")]
}

#' Keep the most frequent style for each scope
#'
#' @param df Data frame with a `scope` column.
#' @returns A tibble with the columns of `df` and one row per scope.
#' @noRd
more_freq_rule <- function(df) {
  df_g <- dplyr::grouped_df(df, names(df))
  df_g <- dplyr::mutate(df_g, n = dplyr::n())
  df_g <- df_g[order(df_g$scope, df_g$n), ]
  df_g <- dplyr::grouped_df(df_g, "scope")
  df_g <- dplyr::slice_tail(df_g, n = 1)
  df_g <- dplyr::ungroup(df_g)
  df_g[, names(df)]
}
