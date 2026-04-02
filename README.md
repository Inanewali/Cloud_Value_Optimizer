# Cloud Value Optimizer

[![GitHub](https://img.shields.io/badge/GitHub-Inanewali%2FCloud__Value__Optimizer-blue?logo=github)](https://github.com/Inanewali/Cloud_Value_Optimizer)
[![Status](https://img.shields.io/badge/Status-Active-success)]()
[![R](https://img.shields.io/badge/Language-R-276DC3?logo=r)]()
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A comprehensive analysis tool that identifies underpriced Azure Virtual Machines by combining real-time pricing data with CPU benchmark performance metrics.

**📊 [View Project on GitHub](https://github.com/Inanewali/Cloud_Value_Optimizer)** | **📈 Power BI Dashboard Included**

## 🎯 Project Overview

Cloud Value Optimizer helps organizations find exceptional value in Azure VM instances by analyzing the relationship between compute performance and hourly pricing. The project fetches Azure pricing data from the official Azure Retail Prices API and matches it with CPU benchmark scores from cpubenchmark.net to identify instances offering the best performance-to-price ratio.

## Key Features

- **Automated Data Pipeline**: Fetches live Azure VM pricing and CPU benchmark data
- **Intelligent Data Matching**: Joins pricing with performance metrics by CPU type
- **Statistical Analysis**: Multiple regression models to understand pricing patterns
- **Value Identification**: Highlights underpriced instances for cost optimization
- **Power BI Integration**: Exports analysis results for business intelligence dashboards

## 🌐 View Online

This is a **live, production-quality analytics project** available on GitHub with complete documentation and results:

- **GitHub Repository**: [github.com/Inanewali/Cloud_Value_Optimizer](https://github.com/Inanewali/Cloud_Value_Optimizer)
- **Full Source Code**: All 4 R scripts included with detailed comments
- **Analysis Results**: CSV exports and Power BI dashboard ready for business use
- **Complete Documentation**: README with methodology, findings, and recommendations

Perfect for demonstrating **data analysis, statistical modeling, and cloud optimization** expertise.

## Project Structure

```
├── 01_fetch_prices.R           # Azure Retail Prices API data collection
├── 02_scrape_benchmarks.R      # CPU benchmark web scraping
├── 03_clean_data.R             # Data cleaning and joining
├── 04_analysis.R               # Statistical analysis and visualization
├── azure_prices_raw.csv        # Raw Azure pricing data (1,587 records)
├── cpu_benchmarks_raw.csv      # Raw CPU benchmark data (2,332 records)
├── final_cloud_data.csv        # Cleaned joined dataset
├── final_data_for_powerbi.csv  # Analysis results for Power BI
├── Final Project Cloud Optimizer.pbix  # Power BI dashboard
└── README.md                   # This file
```

## 💼 Skills Demonstrated

This project showcases expertise across multiple professional domains:

**Data Analysis & Statistics**
- Statistical modeling (OLS regression) with R²/F-statistics interpretation
- Multivariate regression with interaction terms
- Residual analysis and model diagnostics
- Data visualization and exploratory analysis

**Programmatic Skills**
- R programming (tidyverse, ggplot2)
- REST API integration (Azure Retail Prices API)
- Web scraping with CSS selectors (rvest)
- Data pipeline automation and error handling

**Cloud & Cost Optimization**
- Azure VM pricing structures and regions
- Cost-performance trade-off analysis
- Cloud optimization methodologies
- Business value identification

**Business Analytics**
- Data-driven decision making
- Executive summary presentation
- Power BI dashboard development
- Actionable insights and recommendations

## Analysis Results

### Key Findings

1. **Price Elasticity**: VM pricing scales almost linearly with vCPU count (elasticity = 0.976)
   - Log-log regression model: R² = 0.700 (best fit)

2. **RAM Impact**: Each additional GB of RAM adds approximately $0.0056/hour to the price
   - RAM-adjusted model: R² = 0.436

3. **Top Undervalued Instances**:
   - Standard_E112ias_v5 (AMD) - Fair price: $5.60/hr vs Actual: $2.46/hr
   - Standard_E64as_v4 (AMD) - Fair price: $3.02/hr vs Actual: $0.806/hr
   - Standard_E64-32as_v4 (AMD) - Fair price: $3.02/hr vs Actual: $1.29/hr

4. **Data Coverage**: 59 VM instances analyzed across 4 unique CPU types

## Running the Analysis

### Prerequisites

- **R 4.3.x or later**
- Required packages: `httr`, `rvest`, `dplyr`, `tidyr`, `readr`, `ggplot2`

### Installation

1. Clone this repository:
```bash
git clone https://github.com/Inanewali/Cloud_Value_Optimizer.git
cd Cloud_Value_Optimizer
```

2. Install R packages (run in R):
```r
install.packages(c("httr", "rvest", "dplyr", "tidyr", "readr", "ggplot2"))
```

### Execution Steps

Run the analysis pipeline in order:

```bash
# 1. Fetch Azure pricing data from the API
Rscript 01_fetch_prices.R

# 2. Scrape CPU benchmark data
Rscript 02_scrape_benchmarks.R

# 3. Clean and join the datasets
Rscript 03_clean_data.R

# 4. Perform statistical analysis
Rscript 04_analysis.R
```

Alternatively, open each file in RStudio and run line-by-line for interactive analysis.

## Data Sources

- **Azure Pricing**: [Azure Retail Prices API](https://learn.microsoft.com/en-us/rest/api/cost-management/retail-prices/azure-retail-prices)
- **CPU Benchmarks**: [CPU Benchmark - High End CPUs](https://www.cpubenchmark.net/high_end_cpus.html)

## Methodology

### 1. Data Collection
- Fetches Virtual Machines pricing from US East region via REST API
- Scrapes CPU benchmark scores from cpubenchmark.net
- Implements pagination and error handling

### 2. Data Integration
- Joins datasets on CPU type (e.g., "EPYC 7763", "EPYC 7452")
- Extracts instance configurations (vCPU count, RAM)
- Handles many-to-many relationships between pricing and benchmarks

### 3. Statistical Modeling
- **Model 1**: Simple performance-price relationship
- **Model 2**: Adds RAM as explanatory variable (best interpretability)
- **Model 3**: Evaluates CPU brand premium (AMD vs Intel)
- **Model 4**: Log-log elasticity model (best predictive fit)

### 4. Value Analysis
- Calculates residuals to identify over/underpriced instances
- Fair pricing estimated from regression model
- Visualizations comparing actual vs. expected pricing

## Output Files

| File | Purpose |
|------|---------|
| `azure_prices_raw.csv` | Raw Azure pricing API response |
| `cpu_benchmarks_raw.csv` | Raw benchmark data from web scrape |
| `final_cloud_data.csv` | Cleaned dataset with instance type, CPU, mark, price |
| `final_data_for_powerbi.csv` | Analysis results with predictions and residuals |
| `Rplots.pdf` | Visualizations (scatter plots, regression fits) |
| `Final Project Cloud Optimizer.pbix` | Interactive Power BI dashboard |

## Insights & Recommendations

### Cost Optimization Opportunities

1. **AMD Advantage**: AMD-based instances (EPYC series) show consistent undervaluation
2. **High-Memory Sweet Spot**: E64 and E112 series offer exceptional value per unit
3. **Performance Vs. Price Trade-offs**: Some D-series instances offer competitive performance at lower tiers

### Next Steps

- Monitor pricing trends over time to identify seasonal patterns
- Extend analysis to other Azure regions
- Integrate with Azure Cost Management APIs for organization-wide optimization
- Automate recommendations based on workload requirements

## Limitations

- Analysis based on snapshot data from April 1, 2026
- Limited to US East region; regional variations not captured
- CPU matching reliant on naming conventions; some instances may be unmatched
- Benchmark scores reflect synthetic workloads; real-world performance varies
- Spot and reserved instance pricing not included

## Future Enhancements

- [ ] Multi-region analysis
- [ ] Time-series pricing trends
- [ ] Machine learning classification for workload-to-instance recommendations
- [ ] API automation for weekly/monthly updates
- [ ] Cost simulation tool for capacity planning

## Technologies Used

- **R**: Data pipeline, analysis, statistical modeling
- **R Packages**: httr, rvest, dplyr, tidyr, readr, ggplot2
- **Power BI**: Dashboard and visualization
- **Azure API**: Cloud pricing data
- **Web Scraping**: CPU benchmark data collection

## Contact & Support

For questions or improvements, please open an issue on the [GitHub repository](https://github.com/Inanewali/Cloud_Value_Optimizer).

## 🔗 Share on LinkedIn

This project demonstrates real-world data analysis and cloud optimization skills. Perfect for your professional profile:

> 📊 **Cloud Value Optimizer** – A data-driven analysis tool identifying underpriced Azure VMs by combining pricing APIs with CPU benchmarks. Statistical modeling (R² = 0.70), complete with Power BI dashboard and automated pipeline.
>
> **GitHub**: [github.com/Inanewali/Cloud_Value_Optimizer](https://github.com/Inanewali/Cloud_Value_Optimizer)
> 
> Skills: Data Analysis | Statistical Modeling | R Programming | Azure Cloud | Business Analytics

---

## License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Last Updated**: April 1, 2026  
**Data Currency**: April 1, 2026  
**Analysis Version**: 1.0
