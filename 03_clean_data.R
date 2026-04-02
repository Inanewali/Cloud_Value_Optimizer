# 03_clean_data.R
# ---------------------------------------------------------
# Goal: Merge Azure Prices with CPU Benchmarks
# Requirement: Data Wrangling (dplyr, stringr)
# ---------------------------------------------------------

# Clear environment
rm(list = ls())

# Load Libraries
if (!require("dplyr")) install.packages("dplyr")
if (!require("readr")) install.packages("readr")
if (!require("stringr")) install.packages("stringr")

library(dplyr)
library(readr)
library(stringr)

# Load the Raw Data
azure_raw <- read_csv("azure_prices_raw.csv", show_col_types = FALSE)
cpu_raw <- read_csv("cpu_benchmarks_raw.csv", show_col_types = FALSE)

print(paste("Loaded", nrow(azure_raw), "Azure rows and", nrow(cpu_raw), "CPU benchmarks."))

# Clean CPU Benchmarks
clean_cpu_name <- function(name) {
  name %>%
    str_remove_all("Intel|AMD|Processor|CPU|@.*GHz") %>% 
    str_remove_all("Gold|Platinum|Silver|Bronze") %>%    
    str_remove_all("v[0-9]") %>%                         
    str_trim() %>%                                       
    str_squish()                                         
}

cpu_clean <- cpu_raw %>%
  mutate(Join_Key = clean_cpu_name(CPU_Name)) %>%
  
  distinct(Join_Key, .keep_all = TRUE)

# Clean Azure Data & Robust Mapping
# Apply mapping logic based on instance generations (v3, v4, v5).
# Maps Azure Instance Families to underlying CPU hardware to maximize coverage.






azure_mapped <- azure_raw %>%
  filter(unitPrice > 0) %>% 
  rename(Instance_Type = armSkuName, Price_Per_Hour = unitPrice) %>%
  mutate(Join_Key = case_when(
    # --- AMD Mappings ---
    grepl("[Da]+s_v4", Instance_Type) ~ "EPYC 7452", 
    grepl("[Ea]+s_v4", Instance_Type) ~ "EPYC 7452",
    grepl("[Da]+s_v5", Instance_Type) ~ "EPYC 7763",
    grepl("[Ea]+s_v5", Instance_Type) ~ "EPYC 7763",
    
    # --- Intel Mappings ---
    grepl("v3", Instance_Type) ~ "Xeon 8171M",   # Broadwell/Haswell
    grepl("v4", Instance_Type) ~ "Xeon 8272CL",  # Cascade Lake
    grepl("v5", Instance_Type) ~ "Xeon 8370C",   # Ice Lake
    grepl("v2", Instance_Type) ~ "Xeon 8168",    # Older Skylake
    
    TRUE ~ NA_character_
  )) %>%
  mutate(Join_Key = clean_cpu_name(Join_Key)) %>%
  filter(!is.na(Join_Key))






# Perform the Merge
final_data <- left_join(azure_mapped, cpu_clean, by = "Join_Key")

# Add Engineering Metrics
final_data <- final_data %>%
  filter(!is.na(Mark)) %>% 
  mutate(
    # Extract vCPUs (look for numbers after family letters)
    vCPUs = as.numeric(str_extract(Instance_Type, "(?<=_D|_E|_F)[0-9]+")),
    
    RAM_GB = case_when(
      grepl("_E", Instance_Type) ~ vCPUs * 8, 
      TRUE ~ vCPUs * 4                        
    ),
    Price_Per_Benchmark_Point = Price_Per_Hour / Mark
  ) %>%
  filter(!is.na(vCPUs)) %>%
  distinct(Instance_Type, .keep_all = TRUE) # Remove duplicate rows

print("PREVIEW OF FINAL DATASET")
print(head(final_data %>% select(Instance_Type, Join_Key, Mark, Price_Per_Hour)))
print("--------------------------------")

# CHECK FOR VARIANCE
print("Number of unique CPU types matched:")
unique_count <- n_distinct(final_data$Join_Key)
print(unique_count)

if(unique_count < 2) {
  print("Warning: Insufficient CPU variance (only 1 type matched). Verify input data.")
}

# 7. Save Final Dataset
write_csv(final_data, "final_cloud_data.csv")
print("Data saved: final_cloud_data.csv")