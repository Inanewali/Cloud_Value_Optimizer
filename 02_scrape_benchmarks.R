# 02_scrape_benchmarks.R
# ---------------------------------------------------------
# Goal: Scrape CPU performance scores from cpubenchmark.net
# Requirement: Data Skill #1 (Web Scraping)
# ---------------------------------------------------------

# Clear environment
rm(list = ls())

# Load necessary libraries
install_if_missing <- function(pkg) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

install_if_missing("httr")
install_if_missing("rvest")
install_if_missing("dplyr")
install_if_missing("readr")

# Define Target URL
url <- "https://www.cpubenchmark.net/high_end_cpus.html"
print(paste("Target URL:", url))

# Read HTML (with User-Agent)
ua <- "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36"
response <- GET(url, add_headers("User-Agent" = ua))

if (status_code(response) != 200) {
  stop(paste("Failed to load page. Status code:", status_code(response)))
}

webpage <- read_html(response)

# Extract Data

chart_rows <- webpage %>% html_nodes(".chartlist li")

if (length(chart_rows) == 0) {
  stop("Error: No data found. Verify CSS selectors or connection.")
}

print(paste("Extracted", length(chart_rows), "raw records."))

# To extract specific fields
cpu_names <- chart_rows %>% 
  html_node(".prdname") %>% 
  html_text(trim = TRUE)

cpu_scores <- chart_rows %>% 
  html_node(".count") %>% 
  html_text(trim = TRUE)

# Combine into dataframe
raw_df <- data.frame(
  CPU_Name = cpu_names,
  Mark = cpu_scores,
  stringsAsFactors = FALSE
)

# Clean Data
benchmarks_clean <- raw_df %>%
  filter(!is.na(CPU_Name) & !is.na(Mark)) %>%
  # Convert scores to numeric 
  mutate(Mark = suppressWarnings(as.numeric(gsub(",", "", Mark)))) %>% 
  filter(!is.na(Mark))

if (nrow(benchmarks_clean) > 0) {
  print("Preview of scraped data:")
  print(head(benchmarks_clean))
  print("------------------------------")
  
  print(paste("Total CPUs processed:", nrow(benchmarks_clean)))
  
  # Save to CSV
  write_csv(benchmarks_clean, "cpu_benchmarks_raw.csv")
  print("Data saved: cpu_benchmarks_raw.csv")
} else {
  stop("Error: Dataframe is empty after cleaning.")
}