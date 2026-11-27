# data_prep.R
# Person 1: shared data + respondent filter for the STA304 Shiny website.
#
# How to use it in app.R:
#   source("data_prep.R")
#   UI:      filterUI("resp")                      # the dropdown + sample size
#   server:  filtered <- filterServer("resp")      # a reactive data frame
#   charts:  use filtered() instead of the full data, e.g.
#            output$plot1 <- renderPlot({
#              df <- filtered()
#              check_data(df, "study_hours_per_week")
#              hist(df$study_hours_per_week, ...)
#            })

library(shiny)

# ---- 1. Read the final cleaned data (same file analysis.R uses) -------------
numeric_columns <- c("term_gpa", "interruptions_per_hour", "study_hours_per_week",
                     "course_load", "alert_blocking_frequency", "response_frequency",
                     "concentration_loss_frequency")
survey <- read.csv("STA304_Data_Cleaned.csv", na.strings = "NA",
                   colClasses = c(reference_term = "character",
                                  setNames(rep("numeric", 7), numeric_columns)))
stopifnot(all(c("reference_term", numeric_columns) %in% names(survey)))

stopifnot(nrow(survey) == 52L)

# studentID is a self-chosen nickname; it is not needed on the website and one
# entry contains a URL, so it is removed before anything is displayed.
survey$studentID <- NULL

# Readable labels for the reference term (category variable).
survey$reference_term <- factor(
  survey$reference_term,
  levels = c("summer_2026", "winter_2026", "fall_2025",
             "earlier_than_fall_2025", "no_completed_term"),
  labels = c("Summer 2026", "Winter 2026", "Fall 2025",
             "Earlier than Fall 2025", "No completed term")
)

# ---- 2. Respondent groups used by the filter --------------------------------
# Course load in the reference term, cut into three groups:
#   (0,2] = 1-2 courses, (2,4] = 3-4 courses, (4,Inf) = 5+ courses.
# Respondents who did not report course load get NA: they are counted in
# "All respondents" but not in any course-load group.
group_levels <- c("1-2 courses", "3-4 courses", "5+ courses")
survey$course_group <- cut(survey$course_load,
                           breaks = c(0, 2, 4, Inf),
                           labels = group_levels)

# ---- 3. Variable codebook (code name -> display name, meaning, unit) --------
codebook <- data.frame(
  variable = c("term_gpa", "interruptions_per_hour", "study_hours_per_week",
               "course_load", "alert_blocking_frequency",
               "response_frequency", "concentration_loss_frequency",
               "reference_term", "course_group"),
  label = c("Term GPA",
            "Phone interruptions per study hour",
            "Independent study hours per week",
            "Number of courses",
            "Use of Do Not Disturb / Focus mode",
            "Checking or responding to interruptions",
            "Losing concentration",
            "Term the answers refer to",
            "Course load group"),
  meaning = c("Term GPA in the most recently completed UofT term",
              "Cellular interruptions in a typical hour of independent study",
              "Hours per week of independent study, excluding scheduled classes",
              "UofT courses taken in that term",
              "How often phone alerts were blocked while studying",
              "How often the respondent checked or responded before returning to work",
              "How often the respondent lost their place and had to refocus",
              "Most recently completed UofT term before Fall 2026",
              "Course load grouped as 1-2, 3-4 or 5+ courses"),
  unit = c("GPA points (0-4)", "interruptions per hour", "hours per week",
           "courses", "1 = Never ... 7 = Always", "1 = Never ... 7 = Always",
           "1 = Never ... 7 = Always", "category", "category"),
  type = c("numeric", "numeric", "numeric", "numeric",
           "ordinal", "ordinal", "ordinal", "categorical", "categorical"),
  stringsAsFactors = FALSE
)

# Wording of the 1-7 frequency scale (for bar-chart axis labels).
frequency_labels <- c("1" = "Never", "2" = "Very rarely", "3" = "Rarely",
                      "4" = "Sometimes", "5" = "Often", "6" = "Very often",
                      "7" = "Always")

# var_label("study_hours_per_week") -> "Independent study hours per week"
var_label <- function(var) codebook$label[match(var, codebook$variable)]
var_unit  <- function(var) codebook$unit[match(var, codebook$variable)]

# ---- 4. Filter: one dropdown, one shared reactive data frame ----------------
filter_choices <- c("All respondents" = "all",
                    setNames(group_levels, group_levels))

filterUI <- function(id) {
  ns <- NS(id)
  tagList(
    selectInput(ns("group"), "Show respondents taking:",
                choices = filter_choices, selected = "all"),
    textOutput(ns("n_text"))
  )
}

filterServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    filtered <- reactive({
      req(input$group)
      if (input$group == "all") {
        survey
      } else {
        survey[!is.na(survey$course_group) &
                 survey$course_group == input$group, , drop = FALSE]
      }
    })

    output$n_text <- renderText({
      n <- nrow(filtered())
      if (n == 0) {
        "No data for the current filter."
      } else {
        paste0("Sample size: n = ", n, " of ", nrow(survey), " respondents")
      }
    })

    filtered
  })
}

# ---- 5. Helper for chart owners: stop safely when there is nothing to plot --
# Put check_data(df, "variable") at the top of renderPlot(). If the current
# group has no usable values for that variable, the chart area shows a message
# instead of an R error.
check_data <- function(df, var) {
  validate(need(nrow(df) > 0, "No data for the current filter."))
  validate(need(sum(!is.na(df[[var]])) > 0,
                paste0("No responses for ", var_label(var),
                       " in the current filter.")))
  invisible(TRUE)
}
