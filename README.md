# Phones, Focus & Study

Interactive R Shiny website for the STA304 group survey about phone interruptions and independent study.

**Deployment status:** prepared for Posit Connect Cloud; the public URL must be added here after deployment is verified.

## Explore

- **Research Question 1:** How are phone interruptions and other study habits distributed? Switch among seven variables, change bar colour, zoom the horizontal axis, set the vertical maximum, or display percentages.
- **Research Question 2:** How is checking/responding to phone interruptions associated with concentration loss? Explore an ordinal bubble chart, respondent counts, three colour palettes, and a subgroup-specific Spearman correlation with an explanation.
- **About the Survey:** purpose, target respondents, voluntary sampling, missing answers, limitations and privacy.
- A shared course-load filter updates both graphs and their current-selection summaries. Static full-sample findings are explicitly labelled.

## Run locally

Download the whole repository and preserve the `R/` folder. From the repository root in RStudio:

```r
install.packages(c("shiny", "ggplot2")) # first time only
shiny::runApp()
```

`app.R` is the application entrypoint. It reads `data_prep.R`, the three files in `R/`, and `STA304_Data_Cleaned.csv`. No user-specific local paths are required.

## Data

The website uses the group's 52 cleaned survey responses. The release CSV omits respondent identifiers and timestamps; the eight substantive/reference columns retain the original answers. Missing answers remain missing. There is no imputation, fabricated demographic data, or silent correction of extreme reported values.

There are 47 nonmissing phone-interruption answers and 51 complete checking/concentration pairs. The course-load groups contain 19, 16 and 15 respondents; two people missing course load appear only in All respondents.

The course-load filter is an academic-characteristic filter. Whether it meets the assignment's demographic-filter criterion remains subject to TA confirmation; the survey did not collect age, gender or year of study.

## Verification

From the repository root:

```r
source("tests/check_graph1.R")
source("tests/check_graph2.R")
source("tests/check_full_app.R")
```

The test suite covers data preparation, shared filtering, variable and palette changes, axes, interpretation, missing values, empty groups and the combined app. Recorded results are in `docs/test_results.txt`.

Local browser observations and remaining hosted checks are recorded in `docs/BROWSER_VERIFICATION.md`.

## Deployment

Publish on **Posit Connect Cloud**, select this repository and branch, choose **Shiny** and **app.R**, and use the included `manifest.json`. See `docs/DEPLOYMENT.md` and `docs/RUBRIC_CHECKLIST.md`.

After deployment, check every main control using the public URL without a signed-in Posit session, replace the deployment status above with that URL, and follow the course's actual submission instructions. A GitHub commit alone is not final course submission.

## Group contributions

- Member 1: cleaned-data interface, codebook and shared course-load filter.
- Member 2: Graph 1, variable and axis controls.
- Member 3: Graph 2, colour controls and reactive association explanation.
- Member 4: combined application, tabs and shared-filter integration.
- Member 5: survey overview and full-sample interpretations.
- Final preparation: deployment packaging, identifier removal, Graph 1 colour controls and variable explanations, sampling/missingness notes, browser verification and documentation.

This release builds on the group's repository version `e9e5cbc66be2d7f12bd6179d9b40536a86cc0772`.
