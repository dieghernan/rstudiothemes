#' Read and parse a **Visual Studio Code** or **Positron** theme file
#'
#' @description
#' Read a `.json` file representing a **Visual Studio Code** or **Positron**
#' theme.
#'
#' @param path Path or URL to a **Visual Studio Code** or **Positron** theme
#'   file in `.json` format.
#'
#' @inherit read_tm_theme return
#'
#' @seealso [convert_vs_to_tm_theme()] and [convert_to_rstudio_theme()] to
#'   convert **Visual Studio Code** or **Positron** themes.
#' @family readers
#' @rdname read_vs_theme
#' @encoding UTF-8
#' @export
#'
#' @examples
#' vstheme <- system.file("ext/test-color-theme.json",
#'   package = "rstudiothemes"
#' )
#' read_vs_theme(vstheme)
#'
read_vs_theme <- function(path) {
  local_file <- local_vs_theme_file(path)

  # Read and prepare the Visual Studio Code or Positron theme.
  vs <- safe_read_json(local_file)

  vs <- rapply(vs, col2hex, how = "list")

  # Trim surrounding whitespace and collapse repeated spaces.
  vs <- rapply(vs, normalize_theme_text, how = "list")

  # Extract high-level inputs.
  name <- paste0(unlist(vs$name)[1], collapse = ", ")
  type <- paste0(unlist(vs$type)[1], collapse = ", ")
  author <- paste0(unlist(vs$author), collapse = ", ")

  top_df <- dplyr::tibble(value = c(name, author, type))

  top_df$section <- "highlevel"
  top_df$name <- c("name", "author", "type")

  # Process semantic token colors when present.
  semantic_df <- NULL
  if ("semanticTokenColors" %in% names(vs)) {
    semantic_list <- vs$semanticTokenColors

    it <- seq_along(semantic_list)

    semantic_df <- lapply(it, function(i) {
      this_tok <- semantic_list[i]

      nm <- paste0("Semantic: ", names(this_tok))

      # Split collapsed scopes into individual pieces.
      scopes <- names(this_tok)
      scopes <- paste0(scopes, collapse = ",")
      scopes <- unlist(strsplit(scopes, ","))

      # Treat an unnamed value as the foreground color.
      vals <- unlist(this_tok[[1]])
      if (any(is.null(names(vals)))) {
        vals <- vals[1]
        names(vals) <- "foreground"
      }

      # Convert to a data frame.
      df_vals <- as.data.frame(t(vals))

      # Convert the italic attribute to `fontStyle`.
      if ("italic" %in% names(df_vals)) {
        if (identical(df_vals$italic, "TRUE")) {
          df_vals$fontStyle <- "italic"
        }
        setdiff(names(df_vals), "italic")
        df_vals <- df_vals[, setdiff(names(df_vals), "italic")]
      }

      this_tok_df <- dplyr::tibble(name = nm, scope = scopes)
      this_tok_df <- dplyr::bind_cols(this_tok_df, df_vals)

      this_tok_df
    })

    semantic_df <- dplyr::bind_rows(semantic_df)
    semantic_df$section <- "semanticTokenColors"
  }

  # Extract high-level color settings.
  settings_list <- vs$colors

  it <- seq_along(settings_list)

  settings_df <- lapply(it, function(i) {
    x <- settings_list[i]
    val <- unlist(x)
    if (length(val) < 1) {
      val <- NA
    }
    dplyr::tibble(name = names(x), foreground = unname(val))
  })

  settings_df <- dplyr::bind_rows(settings_df)
  settings_df$section <- "colors"

  # Process token colors.
  token_list <- vs$tokenColors
  token_list <- token_list[lengths(token_list) > 0]
  it <- seq_along(token_list)

  token_df <- lapply(it, function(i) {
    this_tok <- token_list[i][[1]]

    nm <- unlist(this_tok$name)
    if (is.null(nm)) {
      nm <- paste0("tokenColors ", i)
    }

    # Split collapsed scopes into individual pieces.
    scopes <- sort(unlist(this_tok$scope))
    scopes <- paste0(scopes, collapse = ",")
    scopes <- unlist(strsplit(scopes, ","))

    this_tok_df <- dplyr::tibble(name = nm, scope = scopes)

    this_set <- unlist(this_tok$settings)
    # Convert settings to a data frame.
    sett <- dplyr::as_tibble(t(this_set))

    this_tok_df <- dplyr::bind_cols(this_tok_df, sett)

    this_tok_df
  })

  token_df <- dplyr::bind_rows(token_df)
  token_df$section <- "tokenColors"

  # Combine all data frames.
  final_df <- dplyr::bind_rows(top_df, settings_df, semantic_df, token_df)

  # Add missing columns.
  if (!"background" %in% names(final_df)) {
    final_df$background <- NA
  }

  if (!"fontStyle" %in% names(final_df)) {
    final_df$fontStyle <- NA
  }

  if (!"scope" %in% names(final_df)) {
    final_df$scope <- NA
  }

  nms <- unique(c(
    "section",
    "name",
    "scope",
    "value",
    "foreground",
    "background",
    "fontStyle",
    names(final_df)
  ))

  final_df <- final_df[, nms]

  # Convert empty strings to NA.
  # jarl-ignore-start nzchar: Used over a matrix, not a string.
  final_df[final_df == ""] <- NA
  # jarl-ignore-end nzchar

  # Drop rows with no value or style information.
  undef <- is.na(final_df$value) &
    is.na(final_df$foreground) &
    is.na(final_df$background) &
    is.na(final_df$fontStyle)

  final_df[!undef, ]
}

#' @description
#' `read_positron_theme()` is an alias for `read_vs_theme()`.
#'
#' @rdname read_vs_theme
#' @export
read_positron_theme <- read_vs_theme

#' Validate a theme path and get a local copy of the file
#'
#' Throws an error if `path` is missing or is not a `.json` file.
#'
#' @param path Local path or URL to a `.json` theme file.
#' @param call Environment of the function reported in error messages.
#' @returns The local path. URLs are downloaded to a temporary file.
#' @noRd
local_vs_theme_file <- function(path, call = parent.frame()) {
  if (missing(path)) {
    cli::cli_abort("The {.arg path} argument is required.", call = call)
  }

  if (tools::file_ext(path) != "json") {
    cli::cli_abort(
      paste0(
        "The {.arg path} argument must be a {.file .json} file",
        ", not {.val {tools::file_ext(path)}}."
      ),
      call = call
    )
  }

  local_theme_file(path, "json")
}

#' Read theme JSON with comments and trailing commas
#'
#' Line comments, trailing commas and lines containing `$schema` are removed
#' before parsing.
#'
#' @param local_file Path to a local JSON file.
#' @returns A nested list with the parsed JSON.
#' @noRd
safe_read_json <- function(local_file) {
  lns <- readLines(local_file, warn = FALSE)

  # Drop empty lines and trim surrounding whitespace.
  lns <- trimws(lns[nzchar(lns)])
  # Remove the schema key.
  lns <- lns[!grepl("$schema", lns, fixed = TRUE)]

  # Remove comments without changing double slashes inside JSON strings.
  r2 <- gsub('"(?:\\\\.|[^"\\\\])*"(*SKIP)(*F)|//.*$', "", lns, perl = TRUE)
  r2 <- trimws(r2)
  r2 <- r2[nzchar(r2)]

  # Collapse the JSON to one line, then remove trailing commas.
  r2 <- paste0(r2, collapse = "")
  r2 <- gsub(",}", "}", r2, fixed = TRUE)
  r2 <- gsub(", }", "}", r2, fixed = TRUE)
  r2 <- gsub(", ]", "]", r2, fixed = TRUE)
  r2 <- gsub(",]", "]", r2, fixed = TRUE)

  # Round-trip the JSON so `read_json()` returns nested lists.
  json_ok <- jsonlite::fromJSON(r2)
  tmp_js <- tempfile(fileext = ".json")
  jsonlite::write_json(json_ok, tmp_js)
  ll <- jsonlite::read_json(tmp_js)
  unlink(tmp_js)
  ll
}
