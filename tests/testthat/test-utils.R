test_that("colors are normalized to uppercase hexadecimal values", {
  # Preserve text that is not a color.
  not <- "bold italic underline"
  expect_identical(not, col2hex(not))

  # Expand shorthand hexadecimal colors.
  xpan <- "#FFF"
  expect_identical(expand_hex(xpan), "#FFFFFF")
  expect_identical(col2hex(xpan), "#FFFFFF")
  expect_identical(expand_hex("#F021"), "#FF002211")
  expect_identical(col2hex("#F021"), "#FF002211")
  expect_identical(expand_hex("not_a_color"), "not_a_color")
  expect_identical(col2hex("not_a_color"), "not_a_color")

  # Omit the alpha channel for opaque colors.
  alpha_1 <- "#FFF000FF"

  expect_identical(col2hex(alpha_1), "#FFF000")

  # Preserve the alpha channel for translucent colors.
  hex_alpha <- "#ff00008f"

  expect_identical(col2hex(hex_alpha), "#FF00008F")
})

test_that("brightness separates light, dark and invalid colors", {
  expect_identical(dark_or_light("#fff"), "light")
  expect_identical(dark_or_light("#000"), "dark")
  expect_identical(dark_or_light("grey40"), "dark")
  expect_identical(dark_or_light("grey60"), "light")
  expect_identical(dark_or_light("skyblue"), "light")
  expect_identical(dark_or_light("darkblue"), "dark")
  expect_snapshot(error = TRUE, dark_or_light("not_a_color"))
})

test_that("invalid argument choices produce contextual errors and hints", {
  my_fun <- function(arg_one = c(10, 1000, 3000, 5000)) {
    match_arg_pretty(arg_one)
  }

  # Reject a single unmatched value.
  expect_snapshot(my_fun("error here"), error = TRUE)

  # Reject multiple unmatched values.
  expect_snapshot(my_fun(c("an", "error")), error = TRUE)

  # Suggest a matching value for a unique partial match.
  expect_snapshot(my_fun("5"), error = TRUE)
  # Do not suggest a value when no choice starts with the input.
  expect_snapshot(my_fun("00"), error = TRUE)

  my_fun2 <- function(year = 20) {
    match_arg_pretty(year)
  }

  # Reject multiple values when only one is allowed.
  expect_snapshot(my_fun2(c(1, 2)), error = TRUE)
})

test_that("valid argument choices resolve exact and default matches", {
  my_fun <- function(arg_one = c(10, 1000, 3000, 5000)) {
    match_arg_pretty(arg_one)
  }

  expect_identical(my_fun(1000), "1000")
  expect_identical(my_fun("1000"), "1000")
  expect_identical(my_fun(NULL), "10")
  expect_identical(my_fun(), "10")

  my_fun2 <- function(an_arg = 20) {
    match_arg_pretty(an_arg, c("30", "20"))
  }
  expect_identical(my_fun2(), "20")
  expect_snapshot(my_fun2("3"), error = TRUE)
})

test_that("empty values collapse to NULL while real values are preserved", {
  expect_null(ensure_null(NULL))
  expect_null(ensure_null(c(NULL, NA)))
  expect_null(ensure_null(c(NULL, NA, "")))
  expect_null(ensure_null(c("", character(0))))
  expect_identical(ensure_null(c(1, 2)), c(1, 2))
})

test_that("theme text collapses repeated whitespace", {
  expect_identical(normalize_theme_text("  a  b   c  "), "a b c")
  expect_identical(
    normalize_theme_text(paste0("a", strrep(" ", 9), "b")),
    "a b"
  )
})

test_that("theme mappings expose Visual Studio Code and TextMate fields", {
  mapping <- theme_mapping()

  expect_s3_class(mapping, "data.frame")
  expect_contains(names(mapping), c("vscode", "tm"))
})

test_that("RStudio-only actions proceed inside RStudio", {
  local_mocked_bindings(on_rstudio = function() TRUE)

  expect_true(require_rstudio("test"))
})

test_that("RStudio-only actions explain why other sessions are rejected", {
  local_mocked_bindings(on_rstudio = function() FALSE, detect_gui = function() {
    "RTerm"
  })

  expect_snapshot(s <- require_rstudio("test"))
  expect_false(s)
})

test_that("local theme paths are returned unchanged", {
  local_file <- withr::local_tempfile(fileext = ".json")
  writeLines("{}", local_file)

  expect_identical(local_theme_file(local_file, "json"), local_file)
})

test_that("missing local theme files produce a contextual error", {
  expect_snapshot(error = TRUE, local_theme_file("missing.json", "json"))
})

test_that("URL themes are downloaded to temporary files", {
  local_mocked_bindings(download_theme_file = function(
    url,
    destfile,
    quiet = TRUE,
    mode = "wb"
  ) {
    writeLines("{}", destfile)
    invisible(0)
  })

  downloaded <- local_theme_file("https://example.com/theme.json", "json")
  expect_true(file.exists(downloaded))
  expect_match(basename(downloaded), "[.]json$")
})
