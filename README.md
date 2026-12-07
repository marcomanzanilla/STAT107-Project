# STAT107-Project

#### Question:
Does age and sex have an impact on the COVID-19 vs pneumonia mortality rates?

#### Team:
Tirth P, Riya A, Marco M

## Files

#### Provisional_COVID-19_Deaths_by_Sex_and_Age_20261027.csv
Raw CDC data used in the analysis (provisional deaths by sex and age, Jan 2020 - Sep 2023)

#### Excess_Deaths_Associated_with_COVID-19_20261027.csv
Additional CDC dataset, not used in the analysis so far

#### 00_requirements.R
Installs (if not already installed) and loads the packages used, which are knitr and rmarkdown. The analysis itself uses base R only

#### 01_funct_Data_Processing.R
Holds the helper functions used across the analysis: clean_counts(), percent_of(), get_age_mid(), make_period(), covid_status_table(), cramers_v(), chisq_summary(), trend_summary(), cor_summary(), f_test_summary(), deviance_explained(), dispersion_ratio(), rmse(), r_squared(), and fmt_p(), plus the age_levels vector. Each function is commented with its inputs and outputs

#### 02_funct_Plots.R
Holds helper functions and functions to create specific plots like histograms, boxplots, side-by-side boxplots, side-by-side barplots, dotplots, and lineplots using ggplot2 package from tidyverse plus magrittr and gridExtra packages

#### 11_Data_Cleaning.Rmd
Reads the raw CSV, keeps national totals by sex and age group, converts counts to numbers, and saves 12_DataSaving.RData

#### 12_DataSaving.RData	
Cleans the dataset

#### 21_Data_Processing.Rmd	
Loads the cleaned data, creates percent variables and numeric age, orders age groups, and saves 22_DataSaving.RData

#### 22_DataSaving.RData
Processed dataset used for plots and the report

#### 31_Data_Visualization.Rmd (and .pdf)
Preliminary plots and interpretations

#### 41_Data_Analysis.Rmd (and .pdf)
Statistical tests and models. Includes chi-square tests of independence, a paired t-test comparing the COVID-19 and pneumonia shares of deaths, a chi-square test for trend across age, correlation tests, a logistic regression of the COVID-19 share on age, sex and month, and a linear regression tested on held-out data. Loads 22_DataSaving.RData

#### FinalReport.Rmd (and .pdf)
Half-way report including the abstract, introduction, executive summary, data, visualization, and analysis plan
For visualizations section: All 8 visualizations included from "figures" folder
- figures/Plot1.png: Histograms of Monthly COVID-19 and Pneumonia Deaths Distributions, from [31_Data_Visualization.Rmd] file
- figures/Plot2.png: Boxplot of Monthly COVID-19 and Pneumonia Deaths by Sex, from [31_Data_Visualization.Rmd] file
- figures/Plot3.png: Boxplot of Monthly COVID-19 and Pneumonia Deaths by Age Group, from [31_Data_Visualization.Rmd] file
- figures/Plot4.png: Boxplot of Monthly COVID-19 and Pneumonia Deaths by Sex and Age Group, from [31_Data_Visualization.Rmd] file
- figures/Plot5.png: Side-by-Side Bar Plots for Male vs. Female COVID-19, Pneumonia, & Total Deaths by Age Group, from [31_Data_Visualization.Rmd] file
- figures/Plot6.png: Side-by-Side Line Plots for COVID-19 vs. Pneumonia Share of Deaths by Age and Sex, from [31_Data_Visualization.Rmd] file
- figures/Plot7.png: Average % Overlap of Covid & Pneumonia based on Sex and Age Group, from [31_Data_Visualization.Rmd] file
- figures/Plot8.png: Monthly COVID-19 and Pneumonia Deaths by Age from 2020 - 2023 by Sex, from [31_Data_Visualization.Rmd] file 
- figures/Plot9.png: Monthly Overlap Share for COVID-19 and Pneumonia Deaths from 2020 - 2023 by Sex, from [31_Data_Visualization.Rmd] file 

#### RData and Rhistory
These files are saved automatically by R, and are not needed to reproduce the results

## How to reproduce the results
- Download or clone this repository and keep all files in the same folder.
- Open R or RStudio and set the working directory to that folder.
- Knit the files in this order:
    1. 11_Data_Cleaning.Rmd
    2. 21_Data_Processing.Rmd
    3. 31_Data_Visualization.Rmd
    4. 41_Data_Analysis.Rmd
    5. FinalReport.Rmd

## Source
National Center for Health Statistics. Provisional COVID-19 Deaths by Sex and Age. Date accessed December 6, 2026. Available from https://data.cdc.gov/d/9bhg-hcku.