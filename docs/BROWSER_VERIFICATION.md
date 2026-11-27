# Local browser verification

Verified on 28 November 2026 using the combined `app.R` at a local Shiny URL.
This record is not evidence that the public hosted site has been deployed.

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
- Local tests ran under R 4.6.1. The manifest targets R 4.6.0, a documented Connect Cloud runtime; successful hosted installation and operation still need verification.
- The release data contain 52 rows and eight columns. Direct respondent identifiers have been removed; the original substantive values have been preserved.

## Remaining acceptance checks

1. Publication of this specific release's code and respondent-level data was approved on 28 November 2026; the public source repository is `xubobcyuu/sta304-phone-focus-shiny`.
2. Complete Posit sign-in and publish the application.
3. Verify the actual public URL without a signed-in Posit session.
4. Add that verified URL to README and complete the course's submission step.
5. Obtain TA clarification on whether course-load grouping satisfies the demographic-filter criterion.
