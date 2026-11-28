# Local and hosted browser verification

Verified on 28 November 2026 using the combined `app.R` locally and on Posit Connect Cloud.

**Public website:** https://01a21f77-718f-3d54-2752-adce2203e5c0.share.connect.posit.cloud/

## Hosted verification

- Cloud build and startup succeeded from source commit `08cc7b797c6291927ad31252602e23715a78d851` on 28 November 2026.
- A separately launched 360 private/incognito browser loaded the public website without signing in. Its live course-load filter changed 52 respondents to 15; Graph 2 rendered the 15 complete pairs and correlation 0.434. This verifies an interactive server connection, not only the static page shell.
- The public app's four course-load selections were checked across the admin preview, standalone public tab and separate private browser: sample sizes 52, 19, 16 and 15.
- Graph 1's GPA selection updated the data, labels and explanation. Percentages, Purple colour, a horizontal lower limit of 1 and a vertical maximum of 100 rendered correctly.
- Graph 2 showed 19 complete pairs and correlation 0.389 for 1-2 courses, then 16 pairs and 0.361 for 3-4 courses. Forest colours and hiding count labels worked.
- The public About tab included voluntary sampling, missing answers, limitations, privacy and the non-causal interpretation.
- The 18 uploaded release files were compared by Git blob SHA with the locally tested files; all matched before deployment.

## Local verification

| Flow | Observed result |
| --- | --- |
| Initial page | 52 selected respondents; Graph 1 has 47 nonmissing interruption answers |
| Shared filter: 5+ courses | 15 selected; Graph 1 has 13 interruption answers and median 4 |
| Switch to Research Question 2 with that filter | 15 complete pairs; Spearman correlation displayed as 0.434 |
| Graph 2 controls | Forest palette changes chart colours; unchecking count labels removes the labels |
| Graph 1 controls | Study-hours variable changes the plot and interpretation; horizontal limit 60, percentages, vertical maximum 50 and purple colour work |
| About tab | Purpose, voluntary sampling, missingness, privacy and study limitations are present |
| Final subtitle fix | Long plot subtitles wrap; the zoom note identifies the three study-hour answers outside the visible 0-60 range for all respondents |

Automated tests separately cover all seven Graph 1 variables, all four shared-filter choices, both plotting modules, palettes, numeric summaries, missing/empty groups and integration. The final release was retested on 28 November 2026: all 104 checks passed, including the subtitle-wrapping change.

An additional browser check confirmed that setting the vertical maximum below the tallest bar shows a readable validation message rather than crashing; Reset axes clears that message and restores the plot. The ordinal-frequency chart and its labels render correctly, and switching to Graph 2 restores all-sample metrics (52 selected, 51 complete pairs, correlation 0.390).

## Deployment-file verification

- Runtime source/data files have checksums in `manifest.json`.
- All 42 R dependencies include their installed package name and version, with CRAN sources.
- Local tests ran under R 4.6.1. The manifest targets R 4.6.0; the hosted build and subsequent interactive operation succeeded.
- The release data contain 52 rows and eight columns. Direct respondent identifiers have been removed; the original substantive values have been preserved.

## Submission and remaining clarification

1. Publication of this specific release's code and respondent-level data was approved on 28 November 2026; the public source repository is `xubobcyuu/sta304-phone-focus-shiny`.
2. Posit sign-in, GitHub repository connection, cloud deployment and anonymous interactive verification are complete.
3. The verified public URL is recorded in README. The group confirmed that README is the submission entry and no separate course-platform step is required.
4. TA clarification is still needed on whether course-load grouping satisfies the demographic-filter criterion (0.75 marks). No demographic answers have been invented and no marks are guaranteed.
