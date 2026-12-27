#' Convert a color to uppercase hex
#'
#' @param x A single string.
#' @returns A `#RRGGBB` string, or `#RRGGBBAA` if the color is not opaque. If
#'   `x` is not a color, the trimmed input.
#' @noRd
col2hex <- function(x) {
  x <- trimws(x)
  x <- expand_hex(x)

  # Try to interpret the input as a color and convert it.
  res <- try(col2rgb(x, alpha = TRUE), silent = TRUE)
  if (inherits(res, "try-error")) {
    return(x)
  }

  res <- t(res)

  # Keep the alpha channel only for translucent colors.
  if (res[4] < 255) {
    # Convert to hexadecimal with alpha.
    hex <- rgb(
      red = res[1],
      green = res[2],
      blue = res[3],
      alpha = res[4],
      maxColorValue = 255
    )
  } else {
    # Omit the alpha channel for opaque colors.
    hex <- rgb(red = res[1], green = res[2], blue = res[3], maxColorValue = 255)
  }

  toupper(hex)
}

#' Classify a color as dark or light
#'
#' Throws an error if `x` is not a valid color.
#'
#' @param x A single color.
#' @returns `"light"` if the weighted brightness is above 128, otherwise
#'   `"dark"`.
#' @noRd
dark_or_light <- function(x) {
  theme_type <- "dark"

  x <- expand_hex(x)
  rgb_values <- try(t(col2rgb(x)), silent = TRUE)

  if (inherits(rgb_values, "try-error")) {
    cli::cli_abort("Color {.val {x}} is not valid.")
  }

  bright <- sum(rgb_values * c(0.299, 0.587, 0.114))

  if (bright > 128) {
    theme_type <- "light"
  }

  theme_type
}

#' Expand short hex colors
#'
#' Compatibility helper for \R 4.4 and earlier.
#'
#' @param x A single string.
#' @returns The `#RGB` or `#RGBA` color in long form. Other inputs are returned
#'   unchanged.
#' @noRd
expand_hex <- function(x) {
  if (all(grepl("^#", x), nchar(x) %in% c(4, 5))) {
    rem <- gsub("#", "", x, fixed = TRUE)
    pieces <- unlist(strsplit(rem, "*"))
    new <- paste(unlist(lapply(pieces, rep, 2)), collapse = "")
    x <- paste0("#", new)
  }

  x
}

#' Match an argument against allowed values
#'
#' Alternative to `match.arg()` that requires exact matches and suggests a close
#' match in its error message.
#'
#' @param arg Function argument to validate.
#' @param choices Allowed values. If missing, use the defaults of `arg` in the
#'   calling function.
#' @returns The matched string, or the first choice if `arg` is `NULL` or
#'   identical to `choices`.
#' @noRd
match_arg_pretty <- function(arg, choices) {
  arg_name <- as.character(substitute(arg)) # nolint
  sys_par <- sys.parent()
  if (missing(choices)) {
    formal_args <- formals(sys.function(sys_par))
    choices <- eval(
      formal_args[[as.character(substitute(arg))]],
      envir = sys.frame(sys_par)
    )
  }
  choices <- as.character(choices)

  if (is.null(arg)) {
    return(choices[1L])
  }

  arg <- as.character(arg)

  if (identical(arg, choices)) {
    return(arg[1])
  }

  lmatch <- match(arg, choices)
  # Find a unique partial match for the error hint.
  aproxmatch <- pmatch(arg, choices)[1]

  if (length(arg) > 1 || is.na(lmatch)) {
    # Create the error message.
    if (length(choices) == 1) {
      msg <- paste0("{.str ", choices, "}")
    } else {
      l_choices <- length(choices)
      msg <- paste0("{.str ", choices[-l_choices], "}", collapse = ", ")
      msg <- paste0(msg, " or {.str ", choices[l_choices], "}")
      msg <- paste0("one of ", msg)
    }

    msg <- paste0(msg, ", not ")
    bad_arg <- paste0("{.str ", arg, "}", collapse = " or ")
    msg <- paste0(msg, bad_arg, ".")

    # Build a close-match suggestion when available.
    reg_msg <- NULL
    if (!is.na(aproxmatch)) {
      aprox <- choices[aproxmatch]
      aprox_val <- paste0("{.str ", aprox, "}", collapse = " or ")
      reg_msg <- paste0("Did you mean ", aprox_val, "?")
    }

    cli::cli_abort(
      c(paste0("{.arg {arg_name}} should be ", msg), "i" = reg_msg),
      call = NULL
    )
  }

  choices[lmatch]
}

#' Convert missing or empty values to `NULL`
#'
#' @param x A vector.
#' @returns `NULL` if all values are missing or empty. Otherwise, `x` without
#'   missing values.
#' @noRd
ensure_null <- function(x) {
  x_init <- x[!is.na(x)]
  x <- as.vector(x)
  x[is.null(x)] <- NA
  x[is.na(x)] <- NA
  x[!nzchar(as.character(x), keepNA = TRUE)] <- NA
  if (all(is.na(x))) {
    return(NULL)
  }

  x_init
}

#' Trim text and collapse repeated spaces
#'
#' @param x A character vector.
#' @returns A character vector.
#' @noRd
normalize_theme_text <- function(x) {
  x <- gsub(" {2,}", " ", x)

  trimws(x)
}

#' Read the color mapping table
#'
#' @returns A data frame with columns `priority`, `tm`, `vscode` and `rstheme`.
#'   Empty cells are `NA`.
#' @noRd
theme_mapping <- function() {
  read.csv(
    system.file("csv/mapping.csv", package = "rstudiothemes"),
    na.strings = c("NA", "")
  )
}

#' Check that a function is running in RStudio
#'
#' @param caller Name of the calling function, without parentheses.
#' @returns `TRUE` in **RStudio**. Otherwise, `FALSE` after printing a message.
#' @noRd
require_rstudio <- function(caller) {
  if (on_rstudio()) {
    return(TRUE)
  }

  gui <- detect_gui() # nolint
  cli::cli_alert_danger(paste0(
    "{.fn rstudiothemes::{caller}} can only run in RStudio, ",
    "not in {.val {gui}}."
  ))
  cli::cli_alert_info("No changes made.")

  FALSE
}

#' Get a local copy of a theme file
#'
#' Throws an error if the file does not exist.
#'
#' @param path Local path or URL.
#' @param fileext File extension without the leading dot.
#' @returns The local path. URLs are downloaded to a temporary file.
#' @noRd
local_theme_file <- function(path, fileext) {
  if (grepl("^http", path)) {
    local_file <- tempfile(fileext = paste0(".", fileext))
    cli::cli_alert_info("Downloading theme from {.url {path}}.")
    download_theme_file(path, local_file, quiet = TRUE, mode = "wb")
  } else {
    local_file <- path
  }

  if (!file.exists(local_file)) {
    cli::cli_abort("File {.file {local_file}} was not found.")
  }

  local_file
}

# nocov start
#' Mockable wrapper for `download.file()`
#'
#' @param url,destfile,quiet,mode Passed to `download.file()`.
#' @returns The value returned by `download.file()`.
#' @noRd
download_theme_file <- function(url, destfile, quiet = TRUE, mode = "wb") {
  download.file(url, destfile, quiet = quiet, mode = mode)
}
# nocov end
