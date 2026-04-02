# 01_fetch_prices.R
# ---------------------------------------------------------
# Goal: Fetch Virtual Machine pricing from Azure Retail Prices API
# Requirement: Data Skill #1 (API Usage)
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
install_if_missing("jsonlite")
install_if_missing("dplyr")
install_if_missing("readr")

# To define the API Endpoint
# Filter for 'Virtual Machines' in 'US East'
base_url <- "https://prices.azure.com/api/retail/prices"
query_params <- list(
  "$filter" = "serviceName eq 'Virtual Machines' and location eq 'US East'"
)

# Initialize variables for pagination
all_items <- list()
page_counter <- 1
next_link <- NULL

print("Starting API data fetch")

# Used loop to fetch all pages (Azure pagination)
repeat {
  # Construct URL
  if (is.null(next_link)) {
    response <- GET(base_url, query = query_params)
  } else {
    response <- GET(next_link)
  }
  
  # to check request status
  if (status_code(response) != 200) {
    print(paste("Error fetching data. Status code:", status_code(response)))
    break
  }
  
  
  data <- fromJSON(content(response, "text", encoding = "UTF-8"))
  
  # Output preview for Page 1
  if (page_counter == 1) {
    print("Preview of API response (Page 1):")
    print(head(data$Items))
    print("------------------------------")
  }
  
  # Append items
  all_items[[page_counter]] <- data$Items
  
  # Check for next page link
  next_link <- data$NextPageLink
  
  print(paste("Fetched page:", page_counter, "| Total items:", sum(sapply(all_items, nrow))))
  page_counter <- page_counter + 1
  
  # Stop condition
  if (is.null(next_link)) break
}

#Combine and Filter Data
azure_raw <- bind_rows(all_items)

azure_clean <- azure_raw %>%
  # Filter for on-demand prices only 
  filter(is.na(reservationTerm)) %>%
  select(skuId, armSkuName, unitPrice, meterName, productName) %>%
  filter(unitPrice > 0)

print(paste("Total rows processed:", nrow(azure_clean)))

# Save to CSV
write_csv(azure_clean, "azure_prices_raw.csv")
print("Data saved: azure_prices_raw.csv")