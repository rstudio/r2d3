context("knit")

source("utils.R")

test_succeeds("r2d3 can knit visualizations", {
  skip_on_cran()

  if (!rmarkdown::pandoc_available())
    skip("rmarkdown requires pandoc")

  output <- tempfile(fileext = ".html")
  rmarkdown::render("barchart.Rmd", output_file = output)
})

test_that("publishing vignette knits verbatim R Markdown chunks cleanly", {
  skip_if_not_installed("knitr")
  publishing_rmd <- "../../vignettes/publishing.Rmd"
  skip_if_not(file.exists(publishing_rmd), "vignettes/publishing.Rmd not present")

  output <- tempfile(fileext = ".md")
  on.exit(unlink(output), add = TRUE)
  knitr::knit(publishing_rmd, output = output, quiet = TRUE)
  rendered <- paste(readLines(output, warn = FALSE), collapse = "\n")

  expect_false(grepl("`r ````", rendered, fixed = TRUE))
  expect_false(grepl("eng````", rendered, fixed = TRUE))
  expect_false(grepl("&lt;", rendered, fixed = TRUE))
  expect_true(grepl("R Markdown engine:", rendered, fixed = TRUE))
  expect_true(grepl("```{r}\nlibrary(r2d3)", rendered, fixed = TRUE))
  expect_true(grepl("```{r setup}\nlibrary(r2d3)\nbars <- c(10, 20, 30)", rendered, fixed = TRUE))
  expect_true(grepl("```{d3 data=bars, options=list(color = 'orange')}", rendered, fixed = TRUE))
})
