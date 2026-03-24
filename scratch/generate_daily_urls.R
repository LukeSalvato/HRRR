
# Function to support building daily URLs using base URL and date list
generate_urls <- function(base_url, missing_dates_formatted) {
  urls <- paste0(base_url, date_list)
  return(urls)
}

