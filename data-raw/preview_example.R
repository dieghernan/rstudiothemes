# Compare fuel economy across cylinder counts. ----
palette <- c(`4` = "#228B8D", `6` = "#5176BD", `8` = "#A64783")
minimum_mpg <- 15L

summarize_mileage <- function(cars, min_mpg = 15L, automatic_only = FALSE) {
  if (automatic_only) {
    cars <- subset(cars, am == 0L)
  }

  filtered <- subset(cars, mpg >= min_mpg)
  averages <- stats::aggregate(mpg ~ cyl, data = filtered, FUN = mean)
  averages$label <- sprintf("%d cylinders", averages$cyl)
  averages$mpg <- round(averages$mpg, 1)
  averages
}

mileage <- summarize_mileage(mtcars, min_mpg = minimum_mpg)
efficient <- mileage$mpg >= 20
print(mileage[efficient, c("label", "mpg")], row.names = FALSE)

# Estimate the effect of weight. ----
model <- stats::lm(mpg ~ wt + factor(cyl), data = mtcars)
weight_effect <- stats::coef(model)[["wt"]]
message(sprintf(
  "Estimated weight effect: %.2f mpg per 1,000 lb",
  weight_effect
))

# Collect results and plot mileage. ----
car_ids <- tolower(gsub("[^[:alnum:]]+", "_", rownames(mtcars)))
report <- list(groups = mileage, cars = car_ids, model = model)

barplot(
  height = report$groups$mpg,
  names.arg = report$groups$label,
  col = palette[as.character(report$groups$cyl)],
  main = "Average fuel economy",
  ylab = "Miles per gallon"
)
abline(h = 20, col = "gray45", lty = "dashed")
