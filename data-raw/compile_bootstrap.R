# Refresh the Bootstrap theme sources from upstream.

local({
  destination <- normalizePath("data-raw/vscode_themes", mustWork = TRUE)
  npm <- if (.Platform$OS.type == "windows") "npm.cmd" else "npm"

  withr::with_tempdir({
    status <- system2(
      "git",
      c(
        "clone",
        "--depth",
        "1",
        "https://github.com/twbs/bootstrap-vscode-theme.git",
        "bootstrap-vscode-theme"
      )
    )
    stopifnot("Could not clone Bootstrap's theme repository" = status == 0L)

    withr::with_dir("bootstrap-vscode-theme", {
      stopifnot(
        "Could not install Bootstrap's theme dependencies" = system2(
          npm,
          "ci"
        ) ==
          0L,
        "Could not build Bootstrap's themes" = system2(
          npm,
          c("run", "build")
        ) ==
          0L
      )

      theme_files <- file.path(
        "themes",
        c(
          "bootstrap-dark.json",
          "bootstrap-dark-vibrant.json",
          "bootstrap-light.json",
          "bootstrap-light-vibrant.json"
        )
      )
      stopifnot(all(file.exists(theme_files)))
      stopifnot(all(file.copy(theme_files, destination, overwrite = TRUE)))
    })
  })
})
