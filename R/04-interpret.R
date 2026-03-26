# R/04-interpret.R — Generate AI interpretation of the combined data

library(readr)

if (file.exists(".env")) dotenv::load_dot_env()
source("R/gemini_helper.R")

combined <- read_csv("data/clean/combined.csv", show_col_types = FALSE)

summary_text <- paste0(
  "Stream gauge: Eno River near Durham, NC\n",
  "Period: ", min(combined$date), " to ", max(combined$date), "\n",
  "Gauge height range: ", round(min(combined$gauge_min), 2),
  " to ", round(max(combined$gauge_max), 2), " ft\n",
  "Daily data:\n",
  paste(
    combined$date, ": gauge max =", round(combined$gauge_max, 2),
    "ft, precip =", combined$precip_mm, "mm",
    collapse = "\n"
  )
)

interpretation <- get_gemini_interpretation(summary_text)

writeLines(interpretation, "data/clean/interpretation.txt")

cat("Interpretation saved\n")
