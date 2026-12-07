##02_funct_Plots.R
# Reusable ggplot2 visualization functions for CDC COVID-19 Monthly Data

library(magrittr)
library(tidyverse)
library(gridExtra)

#Ordering of Age for Plots Function
order_age <- function(df) {
  age_levels <- c("Under 1 year", "1-4 years", "5-14 years", "15-24 years","25-34 years", "35-44 years",
                  "45-54 years", "55-64 years", "65-74 years", "75-84 years", "85 years and over")
  df$Age.Group <- factor(df$Age.Group, levels = age_levels, ordered = TRUE)
  
  return(df)
}

#Creating Plot 1: Histogram of Monthly Deaths Function
plot_hist_monthly <- function(df, col_name, main_title, x_label, n_breaks = 15) {
  hist(df[[col_name]], breaks = n_breaks, col = "darkred", main = main_title, xlab = x_label)
}

#Creating Plot 2: Boxplot of Monthly Deaths by Sex
plot_box_sex <- function(df, col_name, main_title, y_label) {
  df$Counts <- df[[col_name]]
  bxp <- ggplot(df, aes(x = Sex, y = Counts, fill = Sex)) + geom_boxplot() + labs(title = main_title, x = "Sex", y = y_label)
  return(bxp)
}

#Creating Plot 3: Boxplot of Monthly Deaths by Age Group
plot_box_age <- function(df, col_name, main_title, x_label) {
  df <- order_age(df)
  df$Counts <- df[[col_name]]
  
  bxp <- ggplot(df, aes(x = Counts, y = Age.Group)) + geom_boxplot() + 
                labs(title = main_title, x = x_label, y = "Age Group")
  return(bxp)
}

#Creating Plot 4: Boxplot of Monthly Deaths by Age Group and Sex
plot_box_age_sex <- function(df, col_name, main_title, x_label) {
  df <- order_age(df)
  df$Counts <- df[[col_name]]
  
  bxp <- ggplot(df, aes(x = Counts, y = Age.Group, fill = Sex)) + geom_boxplot() +
    facet_grid(cols = vars(Sex)) + labs(title = main_title, x = x_label, y = "Age Group")
  
  return(bxp)
}

#Creating Plot 5: Side-by-Side Barplot by Age Group and Sex
plot_byside_age_sex <- function(df, col_name, main_title, y_label, label_offset = -7000) {
  df <- order_age(df)
  df$Counts <- df[[col_name]]
  
  agg_data <- df %>%
    group_by(Age.Group, Sex) %>%
    summarise(Total = sum(Counts, na.rm = TRUE), .groups = "drop")
  
  mat <- xtabs(Total ~ Age.Group + Sex, data = agg_data)
  
  brp <- barplot(t(mat), beside = TRUE, axisnames = FALSE, main = main_title, xlab = "Age Group", ylab = y_label,
                col = c("pink", "darkblue"), legend.text = TRUE, args.legend = list(x = "topleft"))
  
  axis(side = 1, labels = FALSE)
  text(x = colMeans(brp), y = label_offset, labels = levels(agg_data$Age.Group),
    srt = 45, adj = 1, xpd = TRUE, cex = 0.7)
}


#Creating Plot 6: Share of Total Deaths by Sex and Age
plot_share_by_sex_age <- function(df) {
  df <- order_age(df)

  agg_data <- df %>%
    group_by(Age.Group, Sex) %>%
    summarise(covid_pct = 100 * sum(COVID.19.Deaths, na.rm = TRUE) / sum(Total.Deaths, na.rm = TRUE),
              pneu_pct  = 100 * sum(Pneumonia.Deaths, na.rm = TRUE) / sum(Total.Deaths, na.rm = TRUE))
  
  male <- agg_data %>% filter(Sex == "Male")
  female <- agg_data %>% filter(Sex == "Female")
  
  par(mfrow = c(1, 2), mar = c(7, 4, 4, 1), oma = c(0, 0, 2, 0))
  
  plot(male$covid_pct, type = "b", pch = 19, ylim = c(0, 15), xaxt = "n",
       xlab = "", ylab = "% of All Deaths", main = "Male")
  lines(male$pneu_pct, type = "b", pch = 19, col = "blue")
  axis(1, at = 1:11, labels = male$Age.Group, las = 2, cex.axis = 0.7)
  legend("topleft", legend = c("COVID-19", "Pneumonia"), col = c("black", "blue"), lty = 1, pch = 19)
  
  plot(female$covid_pct, type = "b", pch = 19, ylim = c(0, 15), xaxt = "n",
       xlab = "", ylab = "% of All Deaths", main = "Female")
  lines(female$pneu_pct, type = "b", pch = 19, col = "blue")
  axis(1, at = 1:11, labels = female$Age.Group, las = 2, cex.axis = 0.7)
  legend("topleft", legend = c("COVID-19", "Pneumonia"), col = c("black", "blue"), lty = 1, pch = 19)
  
  mtext("COVID-19 and Pneumonia Share of Total Deaths by Sex and Age",
        outer = TRUE, side = 3, line = 0.5, cex = 1.1, font = 2)
  
  par(mfrow = c(1, 1))
}

#Creating Plot 7: Overlap Share of Covid & Pneumonia Deaths by Age Group ans Sex
plot_overlap_by_age <- function(df) {
  df <- order_age(df)
  
  agg_data <- df %>%
    group_by(Age.Group, Sex) %>%
    summarise(avg_pneu_of_covid = mean(pneu_pct_of_covid, na.rm = TRUE),
              avg_covid_of_pneu = mean(covid_pct_of_pneu, na.rm = TRUE),
              .groups = "drop")
  
  p1 <- ggplot(agg_data, aes(x = avg_pneu_of_covid, y = Age.Group, col = Sex, group = Sex)) + geom_point(size = 2.5) +
    labs(title = "Avg % of COVID-19 Deaths That Also Had Pneumonia", x = "Mean % of COVID-19 Deaths", y = "Age Group")
  
  p2 <- ggplot(agg_data, aes(x = avg_covid_of_pneu, y = Age.Group, col = Sex, group = Sex)) + geom_point(size = 2.5) +
    labs(title = "Avg % of Pneumonia Deaths That Also Had COVID-19", x = "Mean % of Pneumonia Deaths", y = "Age Group")
  
  grid.arrange(p1, p2, nrow = 2)
}

#Creating Plot 8: Accounting for Month + Year Differences/Trends (2020 - 2023)
## Convert year + month into year in decimals for time on y-axis
plot_monthly_trends <- function(df) {
  monthly_agg_data <- df %>%
    mutate(Time = Year + (Month - 1) / 12) %>%
    group_by(Time, Sex) %>%
    summarise(COVID_Total = sum(COVID.19.Deaths, na.rm = TRUE),
              Pneu_Total  = sum(Pneumonia.Deaths, na.rm = TRUE))
  
  p1 <- ggplot(monthly_agg_data, aes(x = Time, y = COVID_Total, col = Sex)) + geom_line() + geom_point() + 
              labs(title = "Monthly COVID-19 Deaths (2020–2023)", x = "Year", y = "Deaths")
  
  p2 <- ggplot(monthly_agg_data, aes(x = Time, y = Pneu_Total, col = Sex)) + geom_line() + geom_point() + 
              labs(title = "Monthly Pneumonia Deaths (2020–2023)", x = "Year", y = "Deaths")
  
  grid.arrange(p1, p2, nrow = 2)
}

#Creating Plot 9: Monthly Overlap Share Over Time (2020 - 2023)
## Convert year + month into year in decimals for time on y-axis
plot_overlap_trends <- function(df) {
  monthly_overlap <- df %>%
    mutate(Time = Year + (Month - 1) / 12) %>%
    group_by(Time, Sex) %>%
    summarise(avg_pneu_of_covid = mean(pneu_pct_of_covid, na.rm = TRUE),
              avg_covid_of_pneu = mean(covid_pct_of_pneu, na.rm = TRUE),
              .groups = "drop")
  
  p1 <- ggplot(monthly_overlap, aes(x = Time, y = avg_pneu_of_covid, col = Sex)) + geom_line() + geom_point() +
              labs(title = "Monthly Avg % of COVID-19 Deaths With Pneumonia (2020–2023)", x = "Year", y = "Mean %")
  
  p2 <- ggplot(monthly_overlap, aes(x = Time, y = avg_covid_of_pneu, col = Sex)) + geom_line() + geom_point() +
              labs(title = "Monthly Avg % of Pneumonia Deaths With COVID-19 (2020–2023)", x = "Year", y = "Mean %")
  
  grid.arrange(p1, p2, nrow = 2)
}