# R/gemini_helper.R — Reusable function to call Google Gemini API

library(httr2)

get_gemini_interpretation <- function(data_summary,
                                      system_prompt = NULL) {

  api_key <- Sys.getenv("GEMINI_API_KEY")
  if (api_key == "" || api_key == "your-key-here") {
    return("Gemini API key not configured. Add it to .env")
  }

  if (is.null(system_prompt)) {
    system_prompt <- paste(
      "You are a hydrologist writing a brief summary for a",
      "general audience. Explain the relationship between",
      "recent rainfall and stream gauge levels in 3-4",
      "sentences. Be specific about numbers and dates."
    )
  }

  prompt <- paste(system_prompt, "\n\nData:\n", data_summary)

  tryCatch({
    resp <- request("https://generativelanguage.googleapis.com/v1beta") |>
      req_url_path_append("models/gemini-2.5-flash:generateContent") |>
      req_url_query(key = api_key) |>
      req_body_json(list(
        contents = list(list(
          parts = list(list(text = prompt))
        ))
      )) |>
      req_perform()

    body <- resp_body_json(resp)
    body$candidates[[1]]$content$parts[[1]]$text

  }, error = function(e) {
    paste("Could not generate interpretation:", e$message)
  })
}
