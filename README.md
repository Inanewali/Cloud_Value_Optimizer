# Cloud Value Optimizer

I built this project to identify underpriced Azure Virtual Machines by combining real-time pricing data with CPU benchmark performance metrics. Basically, I wanted to find the best bang for your buck in Azure compute instances.

**Check it out on GitHub**: [github.com/Inanewali/Cloud_Value_Optimizer](https://github.com/Inanewali/Cloud_Value_Optimizer)

## What This Does

Cloud Value Optimizer helps identify exceptional value in Azure VM instances by analyzing the relationship between compute performance and hourly pricing. I fetched pricing data from the Azure API and matched it with CPU benchmark scores to spot instances offering the best performance-to-price ratio.

The whole pipeline is automated - it pulls live data, joins it intelligently, runs statistical analysis, and gives you actionable insights about which VMs are actually underpriced.

## What I Did Here

- **Automated the data fetching** from Azure's pricing API and CPU benchmark websites
- **Joined datasets** intelligently on CPU types to connect pricing with performance
- **Built statistical models** to understand how price relates to performance (and found some interesting patterns)
- **Identified underpriced instances** - AMD VMs are getting seriously undervalued
- **Created visualizations** showing the pricing trends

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

## Analysis Results

### What I Found

1. **Price scales with vCPUs almost perfectly** - The elasticity is 0.976, meaning if you double the CPUs, you roughly double the price. My log-log model nailed this (R² = 0.700).

2. **RAM is actually expensive** - Each extra GB adds about $0.0056/hour. That's where a lot of the pricing premium comes from.

3. **Some instances are way underpriced** - Like seriously:
   - Standard_E112ias_v5 should be ~$5.60/hr but it's only $2.46/hr
   - Standard_E64as_v4 should be ~$3.02/hr but it's only $0.806/hr
   
   AMD instances in general are undervalued compared to their performance.

4. **I analyzed 59 VM instances** across 4 CPU types. The data was clean enough to work with after joining the pricing and benchmark datasets.

## How to Run This

Want to see how I did it? Here's what you need:

**Requirements:**
- R 4.3 or later
- Packages: httr, rvest, dplyr, tidyr, readr, ggplot2

**Steps:**
```bash
git clone https://github.com/Inanewali/Cloud_Value_Optimizer.git
cd Cloud_Value_Optimizer
```

2. Install packages:
```r
install.packages(c("httr", "rvest", "dplyr", "tidyr", "readr", "ggplot2"))
```

3. Run the pipeline:
```bash
# 1. Get Azure pricing
Rscript 01_fetch_prices.R

# 2. Grab CPU benchmarks  
Rscript 02_scrape_benchmarks.R

# 3. Join and clean the data
Rscript 03_clean_data.R

# 4. Run the analysis
Rscript 04_analysis.R
```

Or just open them in RStudio and run interactively - whatever works for you.

## Where the Data Comes From

- **Azure Pricing API** - Real-time pricing data for VMs in US East
- **cpubenchmark.net** - CPU performance scores (web scraped)

## How I Built It

**1. Data Collection**
- Hit the Azure API to get pricing data for US East VMs
- Scraped cpubenchmark.net for the latest CPU scores
- Handled pagination and error cases

**2. Joining the Data**
- Matched pricing records to benchmarks by CPU type (EPYC, Xeon, etc.)
- Extracted vCPU count and RAM from instance names
- Dealt with the fact that one CPU type maps to multiple VM instances

**3. Regression Analysis**
- Tried 4 different models to understand the price-performance relationship
- Simple model (just performance), then added RAM, then brand, then tried log-log
- The log-log model worked best (R² = 0.700)

**4. Finding the Good Deals**
- Used residuals from the model to find instances priced way below expectations
- Identified AMD instances as the best value overall

## What's in This Repo

- `azure_prices_raw.csv` - The raw pricing data I pulled from Azure
- `cpu_benchmarks_raw.csv` - Raw benchmark scores from the web scrape
- `final_cloud_data.csv` - Cleaned data after joining pricing and benchmarks
- `final_data_for_powerbi.csv` - My analysis results (predictions, residuals, etc.)
- `Rplots.pdf` - Some charts showing the analysis
- `Final Project Cloud Optimizer.pbix` - Power BI dashboard if you want to explore interactively

## What I Learned

**AMD is genuinely cheaper** - The EPYC instances are consistently underpriced compared to what the regression model predicts. If you're looking for cost savings, go AMD.

**Memory is expensive** - A big chunk of the price premium comes from having more RAM. If you can use smaller instances with less memory, you'll save a lot.

**Weird sweet spots** - Some instance types are just weirdly underpriced (like the E112ias), probably because they're not as popular. Those are the ones to go after if they match your workload.

**The D-series could be smarter** - If you don't need the memory, some D-series instances offer decent price-to-performance compared to the E-series.

## Limitations (Things to Keep in Mind)

- This is a snapshot from April 1, 2026. Prices change.
- I only looked at US East. Azure has like 30+ regions and pricing varies.
- CPU matching relies on naming conventions. Some instances might not have matched properly.
- Benchmark scores are synthetic - real-world performance depends on your specific workload.
- Spot and reserved instances aren't in here - just on-demand pricing.

## Dashboard & Visualizations

I created a Power BI dashboard that makes it easy to explore the data. It includes:

- **Price Efficiency Analysis** - Scatter plot showing performance (GeekBench Score) vs hourly price, color-coded by value rating
- **Cost Efficiency Leaderboard** - Rankings of instances by their "bang for buck" ratio
- **Recommended Deal List** - Top underpriced instances with their total performance score and combined hourly cost
- **Filter by Memory (RAM)** - Interactive matrix to slice instances by RAM configuration

The dashboard file (`Final Project Cloud Optimizer.pbix`) is in the repo if you want to download and explore it in Power BI Desktop.

## Future Enhancements

- [ ] Multi-region analysis
- [ ] Time-series pricing trends
- [ ] Machine learning classification for workload-to-instance recommendations
- [ ] API automation for weekly/monthly updates
- [ ] Cost simulation tool for capacity planning

## What I Used to Build This

- R for everything (tidyverse, ggplot2, statistical modeling)
- Azure API for pricing data
- Web scraping with rvest
- Power BI to visualize the results
- Git for version control

---

## License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Last Updated**: April 1, 2026  
**Data Currency**: April 1, 2026  
**Analysis Version**: 1.0
