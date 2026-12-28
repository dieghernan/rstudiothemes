# nocov start
#' Mockable wrapper for `rstudioapi::addTheme()`
#'
#' @param theme,force Passed to `rstudioapi::addTheme()`.
#' @returns The value returned by `rstudioapi::addTheme()`.
#' @noRd
rstudioapi_add_theme <- function(theme, force = TRUE) {
  rstudioapi::addTheme(theme, force = force)
}

#' Mockable wrapper for `rstudioapi::removeTheme()`
#'
#' @param theme Theme name.
#' @returns The value returned by `rstudioapi::removeTheme()`.
#' @noRd
rstudioapi_remove_theme <- function(theme) {
  rstudioapi::removeTheme(theme)
}

#' Mockable wrapper for `rstudioapi::getThemes()`
#'
#' @returns The value returned by `rstudioapi::getThemes()`.
#' @noRd
rstudioapi_get_themes <- function() {
  rstudioapi::getThemes()
}

#' Mockable wrapper for `rstudioapi::getThemeInfo()`
#'
#' @returns The value returned by `rstudioapi::getThemeInfo()`.
#' @noRd
rstudioapi_get_theme_info <- function() {
  rstudioapi::getThemeInfo()
}

#' Mockable wrapper for `rstudioapi::applyTheme()`
#'
#' @param theme Theme name.
#' @returns The value returned by `rstudioapi::applyTheme()`.
#' @noRd
rstudioapi_apply_theme <- function(theme) {
  rstudioapi::applyTheme(theme)
}

#' Mockable wrapper for `readline()`
#'
#' @param prompt Prompt text.
#' @returns The text typed by the user.
#' @noRd
rstudiothemes_readline <- function(prompt) {
  readline(prompt)
}

#' Mockable wrapper for `Sys.sleep()`
#'
#' @param time Number of seconds to wait.
#' @returns Called for its side effects.
#' @noRd
rstudiothemes_sleep <- function(time) {
  Sys.sleep(time)
}

#' Mockable wrapper for `file.copy()`
#'
#' @param from,to,overwrite Passed to `file.copy()`.
#' @returns A logical vector indicating which files were copied.
#' @noRd
copy_theme_files <- function(from, to, overwrite = TRUE) {
  file.copy(from, to, overwrite = overwrite)
}
# nocov end

#' Manage **RStudio** themes
#'
#' @description
#' Install, list, preview or remove the **RStudio** themes included in
#' \CRANpkg{rstudiothemes}. These functions are adapted from selected
#' \pkg{rsthemes} functions.
#'
#' ```{r, echo=FALSE, results='asis'}
#'
#' paste0(" [MIT License](https://github.com/gadenbuie/rsthemes/blob/",
#'   "main/LICENSE.md) Copyright \u00a9 rsthemes authors.") |> cat()
#'
#' ```
#'
#' **Important**: These functions only work in **RStudio** and return `NULL`
#' when called from other IDEs. The exception is
#' `list_rstudiothemes(list_installed = FALSE)`.
#'
#' @section Functions:
#' - `install_rstudiothemes()` installs bundled themes.
#' - `remove_rstudiothemes()` removes installed copies of bundled themes.
#' - `list_rstudiothemes()` lists installed or available themes.
#' - `try_rstudiothemes()` previews installed bundled themes.
#'
#' @section Bundled themes:
#' \CRANpkg{rstudiothemes} includes **RStudio** themes based on the following
#' editor themes:
#'
#' ```{r child="man/chunks/themes.Rmd"}
#'
#' ```
#' @references
#' Aden-Buie G (2026). _rsthemes: Full Themes for **RStudio**_ v1.2+.
#' \pkg{rsthemes} version 0.5.1, commit
#' 48fc078f772e5e63669bc9773eabc8e9cdc7f699,
#' <https://github.com/gadenbuie/rsthemes>.
#'
#' @seealso [convert_to_rstudio_theme()] to convert and install a custom theme
#'   file.
#' @author Garrick Aden-Buie <https://github.com/gadenbuie>
#' @name rstudiothemes-actions
#'
#' @examples
#' list_rstudiothemes(list_installed = FALSE)
NULL

#' @param style Theme group: `"all"` (default), `"dark"` or `"light"`.
#' @param destdir Optional directory for `.rstheme` files. By default, themes
#'   are installed with [rstudioapi::addTheme()]. Use this argument to copy
#'   themes to another directory instead. The directory is created if needed and
#'   existing files are overwritten.
#' @param themes Optional character vector of theme names. If provided, only
#'   these themes are used and `style` is ignored.
#'
#' @returns
#' `install_rstudiothemes()` and `remove_rstudiothemes()` are called for their
#' side effects. They invisibly return a [character][base::character] string
#' identifying the final \CRANpkg{cli} message, or [NULL][base::NULL] if there
#' are no themes to install or remove. Outside **RStudio**, they return `NULL`
#' visibly.
#'
#' @rdname rstudiothemes-actions
#' @encoding UTF-8
#' @export
install_rstudiothemes <- function(
  style = c("all", "dark", "light"),
  themes = NULL,
  destdir = NULL
) {
  if (!require_rstudio("install_rstudiothemes")) {
    return(NULL)
  }

  theme_files <- list_pkg_rstudiothemes(style = style, themes = themes)
  theme_files <- unname(theme_files)
  if (is.null(theme_files)) {
    return(invisible(NULL))
  }

  if (!is.null(destdir)) {
    cli::cli_alert_info(
      "Copying {length(theme_files)} theme{?s} to {.path {destdir}}."
    )
    destdir <- path.expand(destdir)

    if (!dir.exists(destdir)) {
      dir.create(destdir, recursive = TRUE)
    }

    copied <- copy_theme_files(theme_files, destdir, overwrite = TRUE)
    if (!all(copied)) {
      failed <- basename(theme_files[!copied]) # nolint
      cli::cli_abort(c(
        "Could not copy all requested themes.",
        "x" = paste0(
          "Failed to copy {length(failed)} theme file{?s}: ",
          "{.file {failed}}."
        )
      ))
    }
    return(invisible(cli::cli_alert_success(
      "Copied {length(theme_files)} theme{?s} to {.path {destdir}}."
    )))
  }

  for (theme in theme_files) {
    suppressWarnings(rstudioapi_add_theme(theme, force = TRUE))
  }
  cli::cli_alert_success("Installed {length(theme_files)} theme{?s}.")
  cli::cli_alert_info(
    "Use {.run rstudiothemes::list_rstudiothemes()} to list installed themes."
  )
  cli::cli_alert_info(
    "Use {.fn rstudiothemes::try_rstudiothemes} to preview installed themes."
  )
}

#' @rdname rstudiothemes-actions
#' @export
remove_rstudiothemes <- function(style = c("all", "dark", "light")) {
  if (!require_rstudio("remove_rstudiothemes")) {
    return(NULL)
  }

  themes <- list_rstudiothemes(style = style)
  if (length(themes) == 0) {
    return(invisible())
  }

  for (theme in themes) {
    rstudioapi_remove_theme(theme)
  }

  cli::cli_alert_success("Uninstalled {length(themes)} theme{?s}.")
}

#' @param list_installed If `TRUE` (default), list installed
#'   \CRANpkg{rstudiothemes} themes. If `FALSE`, list themes available in the
#'   package.
#'
#' @returns
#' `list_rstudiothemes()` returns a [character][base::character] vector of
#' theme names, or [NULL][base::NULL] invisibly if no bundled themes are
#' installed. It returns `NULL` visibly outside **RStudio** when
#' `list_installed = TRUE`.
#'
#' @rdname rstudiothemes-actions
#' @export
list_rstudiothemes <- function(
  style = c("all", "dark", "light"),
  list_installed = TRUE
) {
  if (!list_installed) {
    return(names(list_pkg_rstudiothemes(style = style)))
  }

  if (!require_rstudio("list_rstudiothemes")) {
    return(NULL)
  }

  installed_themes <- vapply(
    rstudioapi_get_themes(),
    function(x) {
      unlist(x["name"], use.names = FALSE)
    },
    FUN.VALUE = character(1),
    USE.NAMES = FALSE
  )
  mythemes <- names(list_pkg_rstudiothemes(style = style))
  themes <- intersect(mythemes, installed_themes)

  if (list_installed && !length(themes)) {
    cli_how2install()
    return(invisible())
  }

  unname(themes)
}

#' List the theme files bundled with the package
#'
#' @param style Theme group: `"all"`, `"dark"` or `"light"`.
#' @param themes Optional character vector of theme names. If provided, `style`
#'   does not filter the result.
#' @returns A character vector of file paths named by theme, or `NULL` if no
#'   requested theme matches.
#' @noRd
list_pkg_rstudiothemes <- function(
  style = c("all", "dark", "light"),
  themes = NULL
) {
  style <- match_arg_pretty(style)
  allt <- list.files(
    system.file("rsthemes", package = "rstudiothemes"),
    full.names = TRUE
  )

  nms <- vapply(
    allt,
    function(x) {
      lns <- readLines(x, n = 1)
      trimws(gsub("(.*):|\\*(.*)", "", lns))
    },
    FUN.VALUE = character(1),
    USE.NAMES = FALSE
  )

  names(allt) <- nms

  # Validate specific theme selections.
  if (!is.null(themes)) {
    sel <- ensure_null(allt[intersect(themes, nms)])
    unmatched <- setdiff(themes, nms)

    # Inform the user if some themes are not found.
    if (length(unmatched) > 0) {
      cli::cli_alert_warning(paste0(
        "Could not match {length(unmatched)} requested theme name{?s}: ",
        "{.val {unmatched}}."
      ))
      cli::cli_alert_info(paste0(
        "Use {.run rstudiothemes::list_rstudiothemes(list_installed = FALSE)} ",
        "to check available names."
      ))
    }

    if (is.null(sel)) {}

    return(sel)
  }

  if (style == "all") {
    return(allt)
  }

  # Determine the theme type.
  dark <- vapply(
    allt,
    function(x) {
      lns <- readLines(x, n = 2)[2]
      grepl("TRUE", lns, fixed = TRUE)
    },
    FUN.VALUE = logical(1),
    USE.NAMES = FALSE
  )

  if (style == "dark") {
    return(allt[dark])
  }

  allt[!dark]
}

#' @param delay Number of seconds to wait before advancing automatically. If `0`
#'   (default), wait for you to type a choice and press Enter after each theme.
#'
#' @returns
#' `try_rstudiothemes()` is called for its side effects. It previews installed
#' bundled themes and restores your original theme when you quit or finish
#' the preview, invisibly returning a [character][base::character] string
#' identifying the final \CRANpkg{cli} message. If you choose to keep a theme,
#' it leaves that theme active and invisibly returns [NULL][base::NULL].
#' Outside **RStudio**, it returns `NULL` visibly.
#'
#' @rdname rstudiothemes-actions
#' @export
try_rstudiothemes <- function(
  style = c("all", "dark", "light"),
  themes = NULL,
  delay = 0
) {
  style <- match_arg_pretty(style)

  if (!require_rstudio("try_rstudiothemes")) {
    return(NULL)
  }

  # Use explicit theme names when supplied. Otherwise, filter by style.
  if (!is.null(themes)) {
    # Keep only the requested themes that are installed.
    all_installed <- intersect(themes, list_rstudiothemes())
  } else {
    all_installed <- list_rstudiothemes(style)
  }

  # Order themes light before dark.
  try_themes <- unique(c(
    all_installed[all_installed %in% names(list_pkg_rstudiothemes("light"))],
    all_installed[all_installed %in% names(list_pkg_rstudiothemes("dark"))]
  ))

  current_theme <- rstudioapi_get_theme_info()

  cli::cli_alert(
    "Trying {length(try_themes)} theme{?s} from {.pkg rstudiothemes}."
  )
  if (isTRUE(delay <= 0)) {
    cli::cli_alert("At the prompt, type one of these and press Enter:")
    cli::cli_bullets(c(
      "*" = "{.kbd n} or {.kbd SPACE} to try the {.strong next} theme.",
      "*" = "{.kbd k} to {.strong keep} that theme.",
      "*" = "{.kbd q} to {.strong quit} and restore your original theme."
    ))
  }
  for (theme in try_themes) {
    cli::cli_bullets(c("*" = "{.val {theme}}"))
    rstudioapi_apply_theme(theme)
    if (delay > 0) {
      rstudiothemes_sleep(delay)
    } else {
      res <- rstudiothemes_readline("[n,k,q]: ")
      if (tolower(res) == "k") {
        return(invisible())
      }
      if (tolower(res) == "q") break
    }
  }
  rstudioapi_apply_theme(current_theme$editor)
  cli::cli_alert_success(
    "Restored the original theme {.val {current_theme$editor}}."
  )
}

#' Explain how to install the bundled themes
#'
#' @returns Called for its side effects.
#' @noRd
cli_how2install <- function() {
  cli::cli_alert_warning(
    "No matching {.pkg rstudiothemes} themes are installed."
  )
  cli::cli_alert_info(paste0(
    "Use {.fn rstudiothemes::install_rstudiothemes} to install ",
    "the package themes."
  ))
}
