# Rubric verification

Based on STA304 Shiny Website Instructions, due 27 November 2026. This checklist records evidence; it does not award marks.

| Criterion | Marks | Evidence / status |
| --- | ---: | --- |
| Posit Connect Cloud public app loads and runs | 0.50 | Published successfully on 28 November 2026; loading, filtering and live plot rendering verified in a separate private/incognito browser without login |
| Correct URL submission and repository source | 0.25 | Public URL is prominently recorded in README and final source is committed in this repository; the group confirmed README is the required submission entry |
| Group's own cleaned survey data | 0.25 | Original 52 responses preserved; respondent IDs removed from release |
| Two reactive plots; at least one switches what is plotted | 1.00 | Two modules share the filter; Graph 1 switches among seven variables |
| Adjustable scales/axis limits | 0.75 | Graph 1 horizontal range, category range, vertical maximum and count/percent controls |
| Adjustable colours | 0.75 | Three colours for Graph 1 and three palettes for Graph 2 |
| Demographic filter, all outputs update | 0.75 | Course-load groups update both graphs. TA confirmation needed on whether this academic characteristic qualifies; no true demographic variable was collected |
| User chooses outputs | 0.75 | Research Question 1, Research Question 2 and About tabs |
| Understandable interpretation | 0.60 | Reactive summaries and variable explanations; Graph 2 correlation interpretation; static full-sample context clearly labelled |
| Readable names | 0.40 | Human-readable variables, units, 1-7 frequency labels, legends |
| Logical organization | 0.50 | Shared sidebar and three tabs |
| Labels and polish | 0.50 | Titles, axes, legends, missingness notes, consistent typography and wrapped plot subtitles |

## TA clarification to send manually

Our original survey collected course load but did not collect age, gender or year of study. Our shared filter compares respondents taking 1-2, 3-4, or 5+ courses, and both plots update together. Would this academic characteristic satisfy the demographic-filter requirement? We have retained the real survey data and have not invented demographic information.

## Final verification records

- Automated test log: `docs/test_results.txt`.
- Package/runtime information: `docs/sessionInfo.txt`.
- Local and public hosted browser controls verified, including anonymous access.
- Detailed browser evidence: `docs/BROWSER_VERIFICATION.md`.
