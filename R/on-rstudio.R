#' Check whether the session is running in **RStudio**
#'
#' @description
#' Detect whether the current \R session is running in **RStudio** to decide
#' whether themes can be applied to the IDE.
#'
#' @returns
#' A [logical][base::logical] value, `TRUE` if running in **RStudio** and
#' `FALSE` otherwise. When it returns `FALSE`, it also prints a message with the
#' detected GUI.
#'
#' @family helpers
#' @encoding UTF-8
#' @export
#'
#' @examples
#' on_rstudio()
on_rstudio <- function() {
  gui <- detect_gui()

  if (gui == "RStudio") {
    return(TRUE)
  }

  cli::cli_alert_warning("Detected GUI {.val {gui}}.")

  FALSE
}

#' Detect the current GUI
#'
#' @returns `"Visual Studio Code"` if detected, otherwise `.Platform$GUI`.
#' @noRd
detect_gui <- function() {
  # Return the platform GUI string, but override it for Visual Studio Code.
  gui <- .Platform$GUI
  if (on_vscode()) {
    gui <- "Visual Studio Code"
  }

  gui
}

#' Check for a Visual Studio Code terminal
#'
#' @returns `TRUE` if the `TERM_PROGRAM` environment variable is `"vscode"`,
#'   otherwise `FALSE`.
#' @noRd
on_vscode <- function() {
  # Detect Visual Studio Code through the `TERM_PROGRAM` variable.
  Sys.getenv("TERM_PROGRAM") == "vscode"
}
