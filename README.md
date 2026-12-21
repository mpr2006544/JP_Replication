# README — JP_Replication

## 1. Files and folders
The replication folder contains the following materials:

- JP_Replication.Rproj — RStudio project file.
- JP_ANALYSIS_FINAL.r — main analysis script.
- data/ — contains the input dataset:
  - nr_decisions_FINAL_v2.csv
  - NOTE: The V-Dem Country-Year Dataset V16 (V-Dem-CY-Full+Others-v16.csv) is not included in the repository because it exceeds GitHub's
  100 MB individual file size limit. Instructions for downloading this dataset are provided in Section 6 (Data provenance).
- outputs/ — contains all generated output files:
  - The outputs/data/ folder contains:
    - final_analysis_dataset.csv
    - annual_analysis_dataset.csv
  - The outputs/tables/ folder contains:
    - Table1.csv
    - Table2.csv
    - TableA1.csv
    - TableA2.csv
    - TableA3.csv
    - TableA4.csv
    - TableA5.csv
    - era_adjusted_model_stats.csv
    - model1_logistic_regression.csv
    - model2_logistic_regression.csv
    - robustness_logistic_regression.csv
    - preliminary_returns_sensitivity.csv
    - decision_type_sensitivity.csv
  - The outputs/figures/ folder contains:
    - Figure1.pdf
    - FigureA1.pdf


## 2. Hardware
The analysis was run on:

- Computer: MacBook Air M1, 2020
- Memory (RAM): 16 GB
- Operating system: macOS 13.4.1 (22F82)


## 3. Software and packages
The analysis was conducted using:

- R version: 4.5.1 (2025-06-13)
- RStudio version: 2025.9.0.387
The R script uses the following packages:
- here — version 1.0.2
- dplyr — version 1.2.1   
- sandwich — version 3.1-3 
- lmtest — version 0.9-40
- marginaleffects — version 1.0.0
- modelsummary — version 2.6.0



## 4. Code files and instructions
The main analysis is conducted using JP_ANALYSIS_FINAL.r.
To run the analysis:

- 1. Open JP_Replication.Rproj in RStudio.
- 2. Open the main  JP_ANALYSIS_FINAL.r analysis script.
- 3. Run the script using the Source button in RStudio.
- 4. The script imports the two datasets from the data/ folder, conducts the analysis, and saves all generated output files in the appropriate subfolders of outputs/ (data/, tables/, and figures/).


## 5. Approximate running time
The main analysis script takes approximately 29 seconds to run on the hardware listed above.


## 6. Data provenance

The analysis uses two publicly available datasets:

- Turkish Constitutional Court Database

   File: nr_decisions_FINAL_v2.csv

   Source: Demirtaş, Erdem. 2026a. "The Turkish Constitutional Court Database: Norm Review and Individual Application Decisions, 1962–2025." Harvard Dataverse.

   DOI and download location:
   https://doi.org/10.7910/DVN/VF9YGU

- V-Dem Country-Year Dataset V16

   File: V-Dem-CY-Full+Others-v16.csv

   Source: Coppedge, Michael, John Gerring, Carl Henrik Knutsen, et al. 2026b. "V-Dem Country-Year Dataset V16." Varieties of Democracy (V-Dem) Project.

   DOI:
   https://doi.org/10.23696/vdemds26

   Official download location:
   https://www.v-dem.net/data/the-v-dem-dataset/

   Dataset version: 16

   Download date: 16/12/2026

   The V-Dem dataset is not included in this GitHub repository because it exceeds GitHub's 100 MB individual file size limit.

   To reproduce the analysis, download the Country-Year:
   V-Dem Full+Others dataset, version 16, in CSV format from the V-Dem website.

   Save the downloaded file in the data/ folder using the exact filename:

   V-Dem-CY-Full+Others-v16.csv

   The analysis uses the Turkey (TUR) observations and the high-court independence indicator (v2juhcind).

   

