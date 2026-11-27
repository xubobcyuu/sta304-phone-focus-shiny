# STA304 website - Person 4 integration: shared filter + both graphs
# Open this file in RStudio and click Run App.
# If needed, run install.packages(c("shiny", "ggplot2")) in the Console first.
# Both graphs use the shared survey data. Member 5 content is loaded below.

library(shiny)
library(ggplot2)
source("data_prep.R")
source("R/graph1_module.R")
source("R/graph2_module.R")
source("R/survey_overview.R")

# data_prep.R must define or load filterUI() and filterServer().

# TEAM INTEGRATION AGREEMENT
# Person 1: data_prep.R defines filterUI() and filterServer(), and reads the CSV.
# Create the shared filter only once; its return value is reactive.
# Person 2: graph1UI("graph1") and graph1Server("graph1", filtered_data = filtered).
# Person 3: graph2UI("graph2") and graph2Server("graph2", filtered_data = filtered).
# Person 5: survey_overview.R supplies full-sample interpretations and background.
# Fixed interpretations are labelled and kept separate from reactive summaries.
# Keep ONE ui, ONE server and ONE shinyApp() in the combined website.

ui <- fluidPage(
  title = "Phones, Focus & Study | STA304",
  tags$head(tags$meta(name = "description", content = "Explore 52 survey responses about phone interruptions and study habits through interactive graphs and course-load filters."),
    tags$style(HTML("
    body { background: #f5f7fb; color: #243247; font-size: 16px; }
    .container-fluid { max-width: 1280px; margin: auto; }
    .page-header { padding: 22px 0 10px; }
    .eyebrow { color: #247c84; font-size: 14px; font-weight: 700; letter-spacing: 0.08em; }
    h1 { font-size: 30px; font-weight: 700; }
    h3 { font-size: 23px; }
    h4 { font-size: 18px; font-weight: 600; }
    .well { background: white; border-color: #dce3ed; border-radius: 12px; }
    .tab-content { background: white; padding: 24px; border: 1px solid #dce3ed;
      border-top: 0; border-radius: 0 0 12px 12px; }
    .placeholder { border: 2px dashed #c8d3e2; border-radius: 10px;
      background: #f8faff; padding: 26px; margin: 18px 0; }
    .plot-placeholder { min-height: 300px; display: flex;
      flex-direction: column; justify-content: center; text-align: center; }
    .interpretation { border-left: 4px solid #456c9e; padding: 8px 18px;
      background: #f5f8fd; margin-top: 22px; overflow-wrap: anywhere; }
    .help-block, .muted { color: #59697e; }
    .footer { padding: 24px 0; color: #59697e; font-size: 14px; }
    @media (max-width: 767px) {
      .tab-content { padding: 16px; }
      h1 { font-size: 25px; }
      .nav-tabs > li > a { padding: 10px 8px; font-size: 14px; }
    }
  "))),

  div(class = "page-header",
      p(class = "eyebrow", "STA304  |  SURVEY EXPLORER"),
      h1("Phones, Focus & Study"),
      p("52 responses. Two questions about interruptions and independent study."),
      p(class = "muted", "Use the filters and graph controls to explore the responses. Current-group summaries update automatically.")
  ),

  sidebarLayout(
    sidebarPanel(
      width = 3,
      h4("Filter respondents"),
      filterUI("resp"),
      hr(),
      h4("Using this website"),
      p("Select a course-load group to update both graphs. Use the tabs to choose a research question and the controls to explore its results."),
      p(class = "muted", "Respondents without a reported course load appear only in All respondents.")
    ),

    mainPanel(
      width = 9,
      tabsetPanel(
        id = "main_tab",
        tabPanel("Research Question 1", value = "q1",
          graph1UI("graph1"),
          conditionalPanel(
            condition = "!input['graph1-var'] || input['graph1-var'] === 'interruptions_per_hour'",
            div(class = "interpretation",
              h4("Full-sample context: phone interruptions"),
              p(class = "muted", "The following fixed findings describe the full sample and comparisons between course-load groups. They do not change when you filter respondents or adjust the graph. See the summary above for the current selection."),
              p(graph1_text)
            )
          )
        ),
        tabPanel("Research Question 2", value = "q2",
          graph2UI("graph2"),
          div(class = "interpretation",
            h4("Full-sample context and group comparisons"),
            p(class = "muted", "These fixed findings describe the full sample and comparisons between groups. The interpretation directly above the graph's method notes updates with the current selection."),
            p(graph2_text)
          )
        ),
        tabPanel("About the Survey", value = "about",
          h3("About the Survey"),
          h4("Research purpose"),
          p(research_purpose),
          h4("Target respondents"),
          p(target_respondents),
          h4("How responses were collected"),
          p(sampling_method),
          h4("Sample size and missing answers"),
          p(sample_size),
          p(missing_answers),
          h4("Limitations"),
          p(limitations),
          h4("Privacy"),
          p(privacy_note),
          h4("Reading the results"),
          p("The graphs and current-group summaries update with the course-load filter. Sections labelled Full-sample context report fixed findings across the full sample. Responses without a reported course load appear in All respondents only."),
          p("These results describe the respondents. An association in this survey does not establish a causal relationship.")
        )
      )
    )
  ),
  div(class = "footer", "STA304 group project | Survey results")
)

server <- function(input, output, session) {
  filtered <- filterServer("resp")
  graph1Server("graph1", filtered_data = filtered)
  graph2Server("graph2", filtered_data = filtered)


}

shinyApp(ui = ui, server = server)
