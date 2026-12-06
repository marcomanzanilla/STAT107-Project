# Input: character vector of counts
# Output: numeric vector, and blank strings become NA
clean_counts <- function(x) {
  x <- gsub(",", "", x)
  x <- as.numeric(x)
  return(x)
}

# Input: part and whole
# Output: part as a percent of whole, useful for future graphs/plots
percent_of <- function(part, whole) {
  return(part / whole * 100)
}

# Input: one age group label
# Output: midpoint of that age group to assist with graphing/plotting
get_age_mid <- function(age_group) {
  if (age_group == "Under 1 year") {
    mid <- 0.5
  } else if (age_group == "1-4 years") {
    mid <- 2.5
  } else if (age_group == "5-14 years") {
    mid <- 10
  } else if (age_group == "15-24 years") {
    mid <- 20
  } else if (age_group == "25-34 years") {
    mid <- 30
  } else if (age_group == "35-44 years") {
    mid <- 40
  } else if (age_group == "45-54 years") {
    mid <- 50
  } else if (age_group == "55-64 years") {
    mid <- 60
  } else if (age_group == "65-74 years") {
    mid <- 70
  } else if (age_group == "75-84 years") {
    mid <- 80
  } else {
    mid <- 90
  }
  return(mid)
}

# The 11 non-overlapping age groups, youngest to oldest.
# Used anywhere age groups need a fixed order (factors, tables, plots).
age_levels <- c("Under 1 year", "1-4 years", "5-14 years", "15-24 years",
                "25-34 years", "35-44 years", "45-54 years", "55-64 years",
                "65-74 years", "75-84 years", "85 years and over")

# Input: numeric year and month vectors (e.g. 2021, 3)
# Output: "YYYY-MM" labels (e.g. "2021-03"); they sort in time order
make_period <- function(year, month) {
  return(sprintf("%d-%02d", as.integer(year), as.integer(month)))
}

# Input: data frame, name of a grouping column, and the two count columns
# Output: matrix with one row per group and two columns:
#         COVID deaths and non-COVID deaths (all other deaths)
covid_status_table <- function(data, group_var,
                               covid_col = "COVID.19.Deaths",
                               total_col = "Total.Deaths") {
  covid <- tapply(data[, covid_col], data[, group_var], sum)
  total <- tapply(data[, total_col], data[, group_var], sum)
  tab <- cbind(COVID = covid, Non.COVID = total - covid)
  return(tab)
}

# Input: a contingency table (matrix of counts)
# Output: Cramer's V, an effect size from 0 (no association) to 1 (perfect)
cramers_v <- function(tab) {
  chi <- suppressWarnings(chisq.test(tab, correct = FALSE))
  v <- sqrt(unname(chi$statistic) / (sum(tab) * (min(dim(tab)) - 1)))
  return(v)
}

# Input: a contingency table and a short label
# Output: one-row data frame with the chi-square statistic, df, p-value,
#         Cramer's V, and the smallest expected count (assumption check: >= 5)
chisq_summary <- function(tab, label) {
  chi <- chisq.test(tab, correct = FALSE)
  out <- data.frame(Comparison = label,
                    Chi.Square = unname(chi$statistic),
                    df = unname(chi$parameter),
                    p.value = chi$p.value,
                    Cramers.V = cramers_v(tab),
                    Min.Expected = min(chi$expected))
  return(out)
}

# Input: data frame with one row per age group (any order), covid and total columns
# Output: one-row data frame with the chi-square test for trend in the COVID share
#         across age groups (scores = age midpoints), plus youngest/oldest shares
trend_summary <- function(data, label) {
  covid <- tapply(data$COVID.19.Deaths, data$Age.Group, sum)
  total <- tapply(data$Total.Deaths, data$Age.Group, sum)
  covid <- covid[age_levels]
  total <- total[age_levels]
  scores <- sapply(age_levels, get_age_mid)
  test <- prop.trend.test(covid, total, score = scores)
  out <- data.frame(Group = label,
                    Chi.Square = unname(test$statistic),
                    p.value = test$p.value,
                    Pct.Under1 = 100 * covid[1] / total[1],
                    Pct.85plus = 100 * covid[11] / total[11],
                    row.names = NULL)
  return(out)
}

# Input: two numeric vectors and a label
# Output: one-row data frame with Pearson r and Spearman rho and their p-values
cor_summary <- function(x, y, label) {
  pear <- cor.test(x, y, method = "pearson")
  spear <- cor.test(x, y, method = "spearman", exact = FALSE)
  out <- data.frame(Comparison = label,
                    n = length(x),
                    Pearson.r = unname(pear$estimate),
                    Pearson.p = pear$p.value,
                    Spearman.rho = unname(spear$estimate),
                    Spearman.p = spear$p.value)
  return(out)
}

# Input: a smaller (reduced) glm nested inside a bigger (full) glm, and a label
# Output: one-row data frame with the F test of whether the extra terms help.
#         The F test is used because the models are quasibinomial (overdispersed).
f_test_summary <- function(reduced, full, label) {
  a <- anova(reduced, full, test = "F")
  out <- data.frame(Question = label,
                    Extra.df = a$Df[2],
                    Deviance.Drop = a$Deviance[2],
                    F = a$F[2],
                    p.value = a$"Pr(>F)"[2])
  return(out)
}

# Input: a fitted glm
# Output: percent of the null deviance explained by the model
#         (a pseudo R-squared for logistic regression)
deviance_explained <- function(model) {
  return(100 * (1 - model$deviance / model$null.deviance))
}

# Input: a fitted glm
# Output: estimated dispersion (sum of squared Pearson residuals / residual df).
#         Near 1 = binomial assumption OK; much bigger than 1 = overdispersion.
dispersion_ratio <- function(model) {
  return(sum(residuals(model, type = "pearson")^2) / model$df.residual)
}

# Input: actual and predicted values
# Output: root mean squared error (same units as the outcome)
rmse <- function(actual, predicted) {
  return(sqrt(mean((actual - predicted)^2)))
}

# Input: actual and predicted values, and the mean used as the baseline guess
# Output: R-squared on that data (1 = perfect, 0 = no better than the baseline)
r_squared <- function(actual, predicted, baseline) {
  return(1 - sum((actual - predicted)^2) / sum((actual - baseline)^2))
}

# Input: numeric vector of p-values
# Output: character p-values for tables; very small ones show as "< 2.2e-16"
#         instead of being rounded to 0
fmt_p <- function(p) {
  return(format.pval(p, digits = 3, eps = 2.2e-16))
}