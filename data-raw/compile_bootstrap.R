# Compile and build in the terminal with system tools.

current_wd <- getwd()

system(
  "git clone https://github.com/twbs/bootstrap-vscode-theme.git data-raw/bootstrap-theme"
)
setwd("./data-raw/bootstrap-theme")
system("npm install")
system("npm run build")

# Copy the themes.
thems <- list.files("themes", pattern = ".json", full.names = TRUE)
file.copy(thems, "../vscode_themes", overwrite = TRUE)

# Restore the working directory and clean up.
setwd(current_wd)
system("rm -rf ./data-raw/bootstrap-theme")
