# 04_analysis.R
# ---------------------------------------------------------
# Goal: Run 4 Regression Models for the "Full Project" Grade Boost
# Requirement: Data Analysis (Linear & Multivariate Regression)
# ---------------------------------------------------------

# Clear environment
rm(list = ls())

# Load Libraries
install_if_missing <- function(pkg) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

install_if_missing("dplyr")
install_if_missing("readr")
install_if_missing("ggplot2")

# Load the Clean Data
if (!file.exists("final_cloud_data.csv")) {
  stop("Error: 'final_cloud_data.csv' not found. Run 03_clean_data.R first.")
}

final_data <- read_csv("final_cloud_data.csv", show_col_types = FALSE)

# 2b. Feature Engineering (Create "Brand" column for Model 3)
final_data <- final_data %>%
  mutate(Brand = ifelse(grepl("EPYC", Join_Key), "AMD", "Intel"))

print(paste("Loaded dataset with", nrow(final_data), "instances."))


# QUESTION 1: Price vs. Performance (The Core Model)

print("Model 1 Summary: Price vs. Performance")
model_1 <- lm(Price_Per_Hour ~ Mark, data = final_data)
print(summary(model_1))


# QUESTION 2: The Memory Premium (Features)

print("Model 2 Summary: Price vs. Performance + RAM")
# adding RAM improve the prediction
model_2 <- lm(Price_Per_Hour ~ Mark + RAM_GB, data = final_data)
print(summary(model_2))

# QUESTION 3: Brand Impact (Intel vs. AMD)

print("Model 3 Summary: Brand Impact (Controlling for Speed)")
# Is one brand statistically cheaper per unit of performance?
model_3 <- lm(Price_Per_Hour ~ Mark + Brand, data = final_data)
print(summary(model_3))

# QUESTION 4: Economies of Scale (Advanced Log-Log)

print("Model 4 Summary: Price Elasticity (Log-Log)")
# Checks if doubling size doubles price (Coeff = 1) or gives a discount (Coeff < 1)
model_4 <- lm(log(Price_Per_Hour) ~ log(vCPUs), data = final_data)
print(summary(model_4))

# ACTIONABLE INSIGHT: Identifying Underpriced Instances

print("Analysis: Identifying Underpriced Instances")

# Calculate Residuals using Model 2 
final_data_with_residuals <- final_data %>%
  mutate(
    Fair_Price = predict(model_2, final_data),
    Residual = Price_Per_Hour - Fair_Price,
    # to ensure this column is created correctly
    Value_Rating = case_when(
      Residual < -0.5 ~ "Excellent Deal",
      Residual < 0 ~ "Good Deal",
      TRUE ~ "Standard/Overpriced"
    )
  ) %>%
  arrange(Residual)

# Show the Top 5 "Best Value" Instances
best_value <- head(final_data_with_residuals, 5)

print("Top 5 undervalued instances (lowest residuals):")
print(best_value %>% select(Instance_Type, Brand, Mark, RAM_GB, Price_Per_Hour, Fair_Price))

# VISUALIZATION CHECK 

print("Generating Visualizations in R")

# Visual 1: Scatter Plot (Price Efficiency)
plot_scatter <- ggplot(final_data_with_residuals, aes(x = Mark, y = Price_Per_Hour)) +
  geom_point(aes(color = Value_Rating), alpha = 0.6) +
  geom_smooth(method = "lm", color = "black", linetype = "dashed") +
  labs(title = "Price Efficiency Analysis",
       x = "Geekbench Score",
       y = "Hourly Price ($)") +
  theme_minimal()

print(plot_scatter)

# Visual 2: Bar Chart (Top 10 Rankings)
plot_bar <- final_data_with_residuals %>%
  head(10) %>%
  ggplot(aes(x = reorder(Instance_Type, -Price_Per_Benchmark_Point), y = Price_Per_Benchmark_Point, fill = Value_Rating)) +
  geom_col() +
  coord_flip() +
  labs(title = "Top 10 Best Value Instances",
       x = "Instance Type",
       y = "Cost Efficiency ($ per Point)") +
  theme_minimal()

print(plot_bar)

# EXPORT FOR POWER BI
# Ensure all columns are exported
write_csv(final_data_with_residuals, "final_data_for_powerbi.csv")
print("Analysis complete. Results saved to 'final_data_for_powerbi.csv'.")