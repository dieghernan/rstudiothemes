# From the package root in RStudio on Windows:
# source("data-raw/generate_previews.R")
# generate_previews()                 # Fill in missing previews.
# generate_previews(overwrite = TRUE) # Refresh the entire gallery.

generate_previews <- function(themes = NULL, overwrite = FALSE) {
  if (.Platform$OS.type != "windows" || !rstudioapi::isAvailable()) {
    stop(
      "Run generate_previews() inside RStudio Desktop on Windows.",
      call. = FALSE
    )
  }

  devtools::load_all(quiet = TRUE)
  theme_files <- rstudiothemes:::list_pkg_rstudiothemes()
  if (!is.null(themes)) {
    unknown <- setdiff(themes, names(theme_files))
    if (length(unknown)) {
      stop("Unknown theme: ", paste(unknown, collapse = ", "), call. = FALSE)
    }
    theme_files <- theme_files[unique(themes)]
  }

  image_names <- gsub(" ", "", tolower(names(theme_files)), fixed = TRUE)
  output_dir <- normalizePath("vignettes/articles/screenshots", winslash = "/")
  outputs <- file.path(output_dir, paste0(image_names, ".png"))
  selected <- overwrite | !file.exists(outputs)
  theme_files <- theme_files[selected]
  outputs <- outputs[selected]
  if (!length(outputs)) {
    message("All requested previews already exist.")
    return(invisible(NULL))
  }

  capture_script <- normalizePath(
    "data-raw/capture_preview.ps1",
    winslash = "/"
  )
  example <- normalizePath("data-raw/preview_example.R", winslash = "/")
  workspace <- tempfile("rstudiothemes-preview-")
  dir.create(workspace)
  original_theme <- rstudioapi::getThemeInfo()$editor
  installed <- character()
  window <- NULL

  finish <- function() {
    on.exit(unlink(workspace, recursive = TRUE))
    rstudioapi::applyTheme(original_theme)
    for (theme in installed) {
      rstudioapi::removeTheme(theme)
    }
  }

  # Yield to the IDE between applying each theme and capturing the window.
  schedule <- function(action) {
    later::later(
      function() {
        tryCatch(action(), error = function(error) {
          finish()
          stop(error)
        })
      },
      delay = 0.6
    )
  }

  capture <- function(index) {
    output <- file.path(workspace, basename(outputs[index]))
    args <- c(
      "-NoProfile",
      "-NonInteractive",
      "-File",
      shQuote(capture_script),
      "-OutputPath",
      shQuote(output)
    )
    if (!is.null(window)) {
      args <- c(args, "-ExpectedWindow", window)
    }
    result <- system2("powershell.exe", args, stdout = TRUE, stderr = TRUE)
    if (!is.null(attr(result, "status")) || !file.exists(output)) {
      stop(paste(result, collapse = "\n"), call. = FALSE)
    }
    window <<- tail(result, 1L)

    if (index < length(outputs)) {
      schedule(\() apply_theme(index + 1L))
    } else {
      snapshots <- file.path(workspace, basename(outputs))
      if (!all(file.copy(snapshots, outputs, overwrite = overwrite))) {
        stop("Could not save all requested previews.", call. = FALSE)
      }

      featured <- outputs[names(theme_files) == "Winter is Coming Dark Blue"]
      if (length(featured)) {
        copies <- c(
          "man/figures/winteriscoming.png",
          "vignettes/winteriscoming.png"
        )
        if (
          !all(file.copy(
            rep(featured, length(copies)),
            copies,
            overwrite = TRUE
          ))
        ) {
          stop(
            "Could not update both copies of the featured preview.",
            call. = FALSE
          )
        }
      }

      finish()
      message("Saved ", length(outputs), " preview(s) to ", output_dir)
    }
  }

  apply_theme <- function(index) {
    temporary_name <- paste(basename(workspace), index)
    staged_theme <- file.path(workspace, paste0(temporary_name, ".rstheme"))
    lines <- readLines(theme_files[index], warn = FALSE)
    lines[1] <- paste0("/* rs-theme-name: ", temporary_name, " */")
    writeLines(lines, staged_theme, useBytes = TRUE)
    installed <<- c(installed, temporary_name)
    rstudioapi::addTheme(staged_theme, apply = TRUE)
    schedule(\() capture(index))
  }

  schedule(function() {
    rstudioapi::documentOpen(example, line = 1L, col = 1L)
    rstudioapi::setSelectionRanges(rstudioapi::document_range(
      rstudioapi::document_position(5, 1),
      rstudioapi::document_position(16, 1)
    ))
    apply_theme(1L)
  })
  invisible(NULL)
}
