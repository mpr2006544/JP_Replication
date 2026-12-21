# Research question:
# Are lower levels of expert-assessed high-court independence associated with a higher likelihood of procedural
# rejection in concrete-review cases before the Turkish Constitutional Court (AYM)?

# Hypothesis:
# Lower levels of expert-assessed high-court independence are associated with a higher probability of procedural
# rejection rather than a merits decision.

# Unit of Analysis: one AYM norm-review decision.

# Main Sample: concrete-review decisions coded as either:
# 1. procedural_rejection
# 2. merits_rejection
# 3. merits_annulment
# 4. merits_mixed

# Dependent Variable:
# 1 = procedural_rejection
# 0 = one of the three merits outcomes above

# Independent Variable:
# V-Dem v2juhcind, annual expert-coded High Court Independence (C).

# Load packages
library(here)
library(dplyr)
library(sandwich)
library(lmtest)
library(marginaleffects)
library(modelsummary)

# Define data and output directories
data_dir <- here("data")
output_dir <- here("outputs")
data_output_dir <- file.path(output_dir, "data")
tables_dir <- file.path(output_dir, "tables")
figures_dir <- file.path(output_dir, "figures")

# Create output folders
dir.create(tables_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(data_output_dir,
           recursive = TRUE,
           showWarnings = FALSE)

# Import datasets
court_data <- read.csv(file.path(data_dir, "nr_decisions_FINAL_v2.csv"))

vdem_data <- read.csv(file.path(data_dir, "V-Dem-CY-Full+Others-v16.csv"))

# Correct missing year using decision date (2025-11-06)
court_data[is.na(court_data$year), c("decision_id", "decision_date_iso", "source", "form")]
court_data$year[court_data$decision_id == "2025/220_2025/211"] <- 2025

# Select concrete-review cases and create DV
eligible_outcomes <- c("procedural_rejection",
                       "merits_rejection",
                       "merits_annulment",
                       "merits_mixed")
concrete_sample <- court_data[court_data$source == "concrete_review" &
                                court_data$form %in% eligible_outcomes, ]

# Check that the analytical sample has no missing years
sum(is.na(concrete_sample$year))

# 1 = procedural rejection
# 0 = one of the three merits outcomes
concrete_sample$procedural_rejection <- ifelse(concrete_sample$form == "procedural_rejection", 1, 0)

# Check the sample size, outcome categories and procedural rejection rate
nrow(concrete_sample)
table(concrete_sample$form)
table(concrete_sample$procedural_rejection)
prop.table(table(concrete_sample$procedural_rejection)) * 100
range(concrete_sample$year, na.rm = TRUE)

# Create and save a sample construction table
concrete_review <- court_data[court_data$source == "concrete_review", ]
sample_construction <- data.frame(
  stage = c(
    "Original norm-review dataset",
    "Concrete-review decisions",
    "Excluded: preliminary returns",
    "Excluded: no decision needed",
    "Excluded: unknown disposition",
    "Final analytical sample"
  ),
  number_of_decisions = c(
    nrow(court_data),
    nrow(concrete_review),
    sum(concrete_review$form == "preliminary_return", na.rm = TRUE),
    sum(concrete_review$form == "no_decision_needed", na.rm = TRUE),
    sum(concrete_review$form == "unknown", na.rm = TRUE),
    nrow(concrete_sample)
  )
)
print(sample_construction)

# Table A1: Construction of the analytical sample
write.csv(sample_construction,
          file.path(tables_dir, "TableA1.csv"),
          row.names = FALSE)

# Select Turkiye's V-Dem High Court Independence scores
vdem_turkiye <- vdem_data[vdem_data$country_text_id == "TUR", c("year", "v2juhcind")]
vdem_turkiye <- vdem_turkiye[!is.na(vdem_turkiye$v2juhcind), ] #keep years with independence score
sum(duplicated(vdem_turkiye$year)) #check for duplicated entries

# Inspect data
head(vdem_turkiye)
summary(vdem_turkiye$v2juhcind)

# Combine Court data with V-Dem data by year
analysis_data <- merge(concrete_sample,
                       vdem_turkiye,
                       by = "year",
                       all.x = TRUE)
# Inspect data
nrow(analysis_data)
sum(is.na(analysis_data$v2juhcind))
analysis_data[is.na(analysis_data$v2juhcind), "year"]
length(unique(analysis_data$year))
range(analysis_data$year)
summary(analysis_data$v2juhcind)

# Save dataset
write.csv(
  analysis_data,
  file.path(data_output_dir, "final_analysis_dataset.csv"),
  row.names = FALSE
)


# Descriptive Stats

## Number of decisions and years
nrow(analysis_data)
length(unique(analysis_data$year))

## Outcome counts and percentages
outcome_counts <- table(analysis_data$form)
outcome_percentages <- prop.table(outcome_counts) * 100
outcome_distribution <- data.frame(
  outcome = names(outcome_counts),
  number_of_decisions = as.numeric(outcome_counts),
  percentage = as.numeric(outcome_percentages)
)
print(outcome_distribution)

## Table 1: Distribution of decisions in the analytical sample
write.csv(outcome_distribution,
          file.path(tables_dir, "Table1.csv"),
          row.names = FALSE)

## Descriptive stats for IV and DV
descriptive_statistics <- data.frame(
  variable = c("Procedural rejection (1 = yes)", "V-Dem high-court independence"),
  N = c(sum(
    !is.na(analysis_data$procedural_rejection)
  ), sum(!is.na(
    analysis_data$v2juhcind
  ))),
  mean = c(
    mean(analysis_data$procedural_rejection, na.rm = TRUE),
    mean(analysis_data$v2juhcind, na.rm = TRUE)
  ),
  standard_deviation = c(
    sd(analysis_data$procedural_rejection, na.rm = TRUE),
    sd(analysis_data$v2juhcind, na.rm = TRUE)
  ),
  median = c(
    median(analysis_data$procedural_rejection, na.rm = TRUE),
    median(analysis_data$v2juhcind, na.rm = TRUE)
  ),
  minimum = c(
    min(analysis_data$procedural_rejection, na.rm = TRUE),
    min(analysis_data$v2juhcind, na.rm = TRUE)
  ),
  maximum = c(
    max(analysis_data$procedural_rejection, na.rm = TRUE),
    max(analysis_data$v2juhcind, na.rm = TRUE)
  )
)
print(descriptive_statistics)

# Table A2: Descriptive statistics
write.csv(descriptive_statistics,
          file.path(tables_dir, "TableA2.csv"),
          row.names = FALSE)

# Summarize data by year
annual_data <- analysis_data %>% group_by(year) %>% summarise(
  n_decisions = n(),
  n_procedural_rejections = sum(procedural_rejection),
  procedural_rejection_rate = mean(procedural_rejection),
  independence = mean(v2juhcind)
)
# Inspect data
nrow(annual_data)
head(annual_data)
summary(annual_data$procedural_rejection_rate)
summary(annual_data$n_decisions)

# Save dataset
write.csv(
  annual_data,
  file.path(data_output_dir, "annual_analysis_dataset.csv"),
  row.names = FALSE
)

# Correlation between year and high-court independence
year_independence_correlation <- cor(annual_data$year, annual_data$independence)
print(year_independence_correlation)

# Figure A1: Annual Independence and Procedural Rejection
pdf(file.path(figures_dir, "FigureA1.pdf"),
    width = 8,
    height = 6)
plot(
  annual_data$independence,
  annual_data$procedural_rejection_rate,
  xlab = "V-Dem High Court Independence",
  ylab = "Annual procedural rejection rate",
  pch = 19
)
abline(lm(procedural_rejection_rate ~ independence, data = annual_data),
       col = "blue")
dev.off()

# Figure 1: Procedural Rejection Over Time
pdf(file.path(figures_dir, "Figure1.pdf"),
    width = 8,
    height = 6)
plot(
  annual_data$year,
  annual_data$procedural_rejection_rate,
  type = "b",
  xlab = "Year",
  ylab = "Annual procedural rejection rate",
  ylim = c(0, 1),
  pch = 19
)
dev.off()

# Estimate Logistic Regression Models

## Model 1: High-court independence only.
model1 <- glm(procedural_rejection ~ v2juhcind,
              data = analysis_data,
              family = binomial(link = "logit"))

## Model 2: High-court independence plus a linear year trend.
model2 <- glm(
  procedural_rejection ~ v2juhcind + year,
  data = analysis_data,
  family = binomial(link = "logit")
)
summary(model1)
summary(model2)

# Cluster Standard Errors by Year
model1_clustered <- coeftest(model1, vcov = vcovCL(model1, cluster = analysis_data$year))
model2_clustered <- coeftest(model2, vcov = vcovCL(model2, cluster = analysis_data$year))
model1_clustered
model2_clustered

# Era-adjusted model
analysis_data$era <- cut(
  analysis_data$year,
  breaks = c(1961, 1981, 2009, 2017, 2025),
  labels = c("1962-1981", "1982-2009", "2010-2017", "2018-2025"),
  include.lowest = TRUE
)

# Add era indicators while retaining the linear year trend
model_era <- glm(
  procedural_rejection ~ v2juhcind + year + era,
  data = analysis_data,
  family = binomial(link = "logit")
)

# Cluster standard errors by year
model_era_clustered <- coeftest(model_era, vcov = vcovCL(model_era, cluster = analysis_data$year))
print(model_era_clustered)

# Save era-adjusted regression results
era_table <- data.frame(
  variable = rownames(model_era_clustered),
  coefficient = as.numeric(model_era_clustered[, 1]),
  standard_error_clustered_by_year = as.numeric(model_era_clustered[, 2]),
  p_value = as.numeric(model_era_clustered[, 4])
)
print(era_table)

# Table A3: Era-adjusted logistic regression estimates
write.csv(era_table, file.path(tables_dir, "TableA3.csv"), row.names = FALSE)

# Save model sample information
era_stats <- data.frame(
  statistic = c("Observations", "Year clusters"),
  value = c(nobs(model_era), length(unique(analysis_data$year)))
)
print(era_stats)
write.csv(era_stats,
          file.path(tables_dir, "era_adjusted_model_stats.csv"),
          row.names = FALSE)

# Average marginal effect of high-court independence
ame_model2 <- avg_slopes(model2,
                         variables = "v2juhcind",
                         type = "response",
                         vcov = ~ year)
# Display results
print(ame_model2)

# Express estimates and confidence intervals in percentage points
ame_percentage_points <- ame_model2
ame_percentage_points$estimate <- ame_model2$estimate * 100
ame_percentage_points$std.error <- ame_model2$std.error * 100
ame_percentage_points$conf.low <- ame_model2$conf.low * 100
ame_percentage_points$conf.high <- ame_model2$conf.high * 100
print(ame_percentage_points)

# Table A5: Average marginal effect of high-court independence in Model 2
write.csv(
  as.data.frame(ame_percentage_points),
  file.path(tables_dir, "TableA5.csv"),
  row.names = FALSE
)

# Save Regression Results
model1_table <- data.frame(
  variable = rownames(model1_clustered),
  coefficient = as.numeric(model1_clustered[, 1]),
  standard_error_clustered_by_year = as.numeric(model1_clustered[, 2]),
  p_value = as.numeric(model1_clustered[, 4])
)
model2_table <- data.frame(
  variable = rownames(model2_clustered),
  coefficient = as.numeric(model2_clustered[, 1]),
  standard_error_clustered_by_year = as.numeric(model2_clustered[, 2]),
  p_value = as.numeric(model2_clustered[, 4])
)
print(model1_table)
print(model2_table)
write.csv(model1_table,
          file.path(tables_dir, "model1_logistic_regression.csv"),
          row.names = FALSE)
write.csv(model2_table,
          file.path(tables_dir, "model2_logistic_regression.csv"),
          row.names = FALSE)

# Robustness check 1: excluding mixed merits decisions
robustness_data <- analysis_data[analysis_data$form != "merits_mixed", ]
nrow(robustness_data)
table(robustness_data$form)
## Estimate the same model using the reduced sample
model_robustness <- glm(
  procedural_rejection ~ v2juhcind + year,
  data = robustness_data,
  family = binomial(link = "logit")
)
## Calculate standard errors clustered by year
robustness_clustered <- coeftest(model_robustness,
                                 vcov = vcovCL(model_robustness, cluster = robustness_data$year))
robustness_clustered
# Save
robustness_table <- data.frame(
  variable = rownames(robustness_clustered),
  coefficient = as.numeric(robustness_clustered[, 1]),
  standard_error_clustered_by_year = as.numeric(robustness_clustered[, 2]),
  p_value = as.numeric(robustness_clustered[, 4])
)
print(robustness_table)
write.csv(
  robustness_table,
  file.path(tables_dir, "robustness_logistic_regression.csv"),
  row.names = FALSE
)

# Robustness check 2: include preliminary returns as non-merits outcomes
outcomes_with_returns <- c(eligible_outcomes, "preliminary_return")
return_sample <- court_data[court_data$source == "concrete_review" &
                              court_data$form %in% outcomes_with_returns, ]
return_sample$non_merits_outcome <- ifelse(return_sample$form %in% c("procedural_rejection", "preliminary_return"),
                                           1,
                                           0)
return_analysis <- merge(return_sample, vdem_turkiye, by = "year", all.x = TRUE)
model_returns <- glm(
  non_merits_outcome ~ v2juhcind + year,
  data = return_analysis,
  family = binomial(link = "logit")
)
return_clustered <- coeftest(model_returns,
                             vcov = vcovCL(model_returns, cluster = return_analysis$year))
print(return_clustered)
# Save
return_table <- data.frame(
  variable = rownames(return_clustered),
  coefficient = as.numeric(return_clustered[, 1]),
  standard_error = as.numeric(return_clustered[, 2]),
  p_value = as.numeric(return_clustered[, 4])
)
write.csv(
  return_table,
  file.path(tables_dir, "preliminary_returns_sensitivity.csv"),
  row.names = FALSE
)

# Robustness check 3: restrict to Concrete review referral labels
type_sample <- analysis_data[analysis_data$decision_type == "Concrete review referral", ]
model_type <- glm(
  procedural_rejection ~ v2juhcind + year,
  data = type_sample,
  family = binomial(link = "logit")
)
type_clustered <- coeftest(model_type, vcov = vcovCL(model_type, cluster = type_sample$year))
print(type_clustered)
type_table <- data.frame(
  variable = rownames(type_clustered),
  coefficient = as.numeric(type_clustered[, 1]),
  standard_error = as.numeric(type_clustered[, 2]),
  p_value = as.numeric(type_clustered[, 4])
)
write.csv(type_table,
          file.path(tables_dir, "decision_type_sensitivity.csv"),
          row.names = FALSE)

# Table 2: Main models and robustness model
msummary(
  list(
    "Model 1" = model1,
    "Model 2" = model2,
    "Robustness model" = model_robustness),
  vcov = ~ year,
  fmt = fmt_significant(3),
  stars = c("***" = .001),
  output = file.path(tables_dir, "Table2.csv"))

# Table A4: Robustness checks
msummary(
  list(
    "Model 2" = model2,
    "Excluding mixed merits" = model_robustness,
    "Including preliminary returns" = model_returns,
    "Concrete-review label only" = model_type
  ),
  vcov = ~ year,
  stars = c("***" = .001, "**" = .01, "*" = .05),
  output = file.path(tables_dir, "TableA4.csv")
)
