# Member 2: Graph 1 - distribution of one survey variable at a time.
# Research question: How often are students interrupted by their phones during
# independent study, and how are the other study habits distributed?
#
# The module receives Member 1's reactive filtered data; it does not load a CSV.
# Requires (from data_prep.R): survey, codebook, var_label(), var_unit(),
# frequency_labels.

g1_accent <- "#247C84"
g1_colours <- c(ocean = "#247C84", purple = "#6D4AA2", orange = "#B85C00")

# Variables the user can switch between. Numeric -> histogram,
# ordinal 1-7 scale -> bar chart. Display names come from Member 1's codebook.
g1_variables <- c("interruptions_per_hour", "study_hours_per_week",
                  "term_gpa", "course_load", "alert_blocking_frequency",
                  "response_frequency", "concentration_loss_frequency")

# Unit without bracketed notes: "GPA points (0-4)" -> "GPA points".
g1_unit <- function(var) sub(" *\\(.*\\)$", "", var_unit(var))

g1_type <- function(var) codebook$type[match(var, codebook$variable)]

# Possible values of each numeric variable (used to reject impossible ranges).
g1_limits <- list(
  interruptions_per_hour = c(0, Inf),
  study_hours_per_week   = c(0, 168),
  term_gpa               = c(0, 4),
  course_load            = c(0, Inf)
)

# Default bin width for each numeric variable.
g1_binwidth <- c(interruptions_per_hour = 1, study_hours_per_week = 5,
                 term_gpa = 0.25, course_load = 1)

# Default x-axis range: the full observed range in the complete sample, so the
# axis does not jump around when the respondent filter changes.
g1_default_range <- function(var) {
  x <- survey[[var]]
  lo <- floor(min(x, na.rm = TRUE))
  hi <- ceiling(max(x, na.rm = TRUE))
  if (var == "term_gpa") c(0, 4) else c(min(0, lo), hi)
}

# Same rule as Graph 2 and the codebook: "No completed term" responses are
# excluded from substantive analyses (there are 0 of them in the current data).
g1_eligible <- function(data) {
  if (!"reference_term" %in% names(data)) return(data)
  bad <- !is.na(data$reference_term) &
    as.character(data$reference_term) %in% c("no_completed_term", "No completed term")
  data[!bad, , drop = FALSE]
}

# Histogram bar edges: from, from + width, ... up to the first edge >= to.
g1_breaks <- function(from, to, width) {
  from + (0:ceiling((to - from) / width - 1e-9)) * width
}

# ---- Input checks: return NULL if fine, otherwise a readable message --------
g1_check_xrange <- function(var, from, to) {
  if (is.null(from) || is.null(to) || is.na(from) || is.na(to)) {
    return("Please enter both a lower and an upper value for the horizontal axis.")
  }
  if (from >= to) {
    return("The lower value of the horizontal axis must be smaller than the upper value.")
  }
  lim <- g1_limits[[var]]
  if (!is.null(lim) && (from < lim[1] || to > lim[2])) {
    hi <- if (is.finite(lim[2])) lim[2] else "any positive number"
    return(sprintf("%s can only range from %s to %s. Please enter a range inside these limits.",
                   var_label(var), lim[1], hi))
  }
  NULL
}

g1_check_binwidth <- function(var, from, to, width) {
  if (is.null(width) || is.na(width) || width <= 0) {
    return("Bar width must be a positive number.")
  }
  if ((to - from) / width > 200) {
    return("Bar width is too small for this range (more than 200 bars). Please use a larger width.")
  }
  if (width > (to - from)) {
    return("Bar width is larger than the whole horizontal range. Please use a smaller width.")
  }
  NULL
}

# ---- Data summary for the current selection ---------------------------------
g1_prepare <- function(data, var, from = NULL, to = NULL) {
  data <- g1_eligible(data)
  x <- data[[var]]
  answered <- x[!is.na(x)]
  in_range <- if (is.null(from)) answered else answered[answered >= from & answered <= to]
  list(var = var, type = g1_type(var), n_selected = nrow(data),
       n_answered = length(answered), n_missing = sum(is.na(x)),
       n_shown = length(in_range), n_hidden = length(answered) - length(in_range),
       values = in_range, all_values = answered)
}

# Heights of the bars (needed to check a user-chosen y-axis maximum).
g1_bar_heights <- function(state, from, to, width, percent) {
  if (state$type == "numeric") {
    breaks <- g1_breaks(from, to, width)
    h <- graphics::hist(state$values, breaks = breaks, right = FALSE,
                        include.lowest = TRUE, plot = FALSE)$counts
  } else {
    h <- as.integer(table(factor(state$values, levels = from:to)))
  }
  if (percent) 100 * h / state$n_answered else h
}

g1_check_ymax <- function(ymax, heights, percent) {
  if (is.null(ymax) || is.na(ymax)) return(NULL)   # blank = automatic
  if (ymax <= 0) return("The vertical-axis maximum must be a positive number (or leave it blank).")
  if (percent && ymax > 100) return("A percentage axis cannot go above 100.")
  tallest <- if (length(heights)) max(heights) else 0
  if (ymax < tallest) {
    return(sprintf("The vertical-axis maximum must be at least %s, otherwise the tallest bar would be cut off.",
                   format(round(tallest, 1), nsmall = if (percent) 1 else 0)))
  }
  NULL
}

# ---- Plot -------------------------------------------------------------------
g1_build_plot <- function(state, from, to, width = NULL, percent = FALSE,
                          ymax = NULL, palette = "ocean") {
  if (is.null(palette) || !palette %in% names(g1_colours)) palette <- "ocean"
  accent <- unname(g1_colours[[palette]])
  var <- state$var
  unit <- g1_unit(var)
  y_lab <- if (percent) "Percent of respondents who answered (%)" else "Number of respondents"
  df <- data.frame(x = state$values)

  if (state$type == "numeric") {
    breaks <- g1_breaks(from, to, width)
    p <- ggplot2::ggplot(df, ggplot2::aes(x = x))
    p <- if (percent) {
      p + ggplot2::geom_histogram(
        ggplot2::aes(y = ggplot2::after_stat(100 * count / state$n_answered)),
        breaks = breaks, closed = "left", fill = accent, colour = "white")
    } else {
      p + ggplot2::geom_histogram(breaks = breaks, closed = "left",
                                  fill = accent, colour = "white")
    }
    p <- p + ggplot2::coord_cartesian(xlim = c(from, max(breaks)),
                                      ylim = if (!is.null(ymax) && !is.na(ymax)) c(0, ymax))
    x_lab <- sprintf("%s (%s)", var_label(var), unit)
    caption <- sprintf("Bar width: %s (%s). Each bar includes its left edge.", format(width), unit)
  } else {
    levels <- from:to
    tab <- as.integer(table(factor(df$x, levels = levels)))
    bars <- data.frame(code = factor(levels, levels = levels),
                       n = if (percent) 100 * tab / state$n_answered else tab)
    p <- ggplot2::ggplot(bars, ggplot2::aes(x = code, y = n)) +
      ggplot2::geom_col(fill = accent, width = 0.7) +
      ggplot2::scale_x_discrete(labels = paste(levels, frequency_labels[as.character(levels)], sep = "\n"),
                                drop = FALSE) +
      ggplot2::coord_cartesian(ylim = if (!is.null(ymax) && !is.na(ymax)) c(0, ymax))
    x_lab <- sprintf("%s (%s)", var_label(var), "answer on a 1-7 scale")
    caption <- "Answer scale: 1 = Never, 2 = Very rarely, 3 = Rarely, 4 = Sometimes, 5 = Often, 6 = Very often, 7 = Always."
  }

  subtitle <- sprintf("Current selection: %d of %d respondents answered this question",
                      state$n_answered, state$n_selected)
  if (state$n_hidden > 0) {
    subtitle <- paste0(subtitle, sprintf("; %d answer%s outside the chosen axis range %s not shown",
                                         state$n_hidden, if (state$n_hidden == 1) "" else "s",
                                         if (state$n_hidden == 1) "is" else "are"))
  }
  subtitle <- paste(strwrap(subtitle, width = 70), collapse = "\n")

  whole <- function(lim) { b <- pretty(lim); b[b == floor(b)] }   # no "2.5 respondents"
  p + ggplot2::scale_y_continuous(breaks = if (percent) ggplot2::waiver() else whole,
                                  expand = ggplot2::expansion(mult = c(0, 0.05))) +
    ggplot2::labs(title = paste("Distribution:", var_label(var)),
                  subtitle = subtitle, x = x_lab, y = y_lab, caption = caption) +
    ggplot2::theme_minimal(base_size = 12, base_family = "sans") +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = 16, colour = "#153A56"),
      plot.subtitle = ggplot2::element_text(colour = "#526674", margin = ggplot2::margin(b = 14)),
      axis.title = ggplot2::element_text(face = "bold", colour = "#254658"),
      axis.title.x = ggplot2::element_text(margin = ggplot2::margin(t = 12)),
      axis.title.y = ggplot2::element_text(margin = ggplot2::margin(r = 10)),
      axis.text = ggplot2::element_text(colour = "#344C5B", size = 10),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_line(colour = "#E4EBF0", linewidth = 0.4),
      plot.caption = ggplot2::element_text(colour = "#526674", size = 9, hjust = 0),
      plot.margin = ggplot2::margin(18, 20, 14, 12)
    )
}

# Short factual summary under the graph (no interpretation, no causal claims).
g1_summary_text <- function(state) {
  if (state$n_answered == 0) return("No respondent in the current selection answered this question.")
  v <- state$all_values
  base <- sprintf("In the current selection, %d respondent%s answered this question (%d did not).",
                  state$n_answered, if (state$n_answered == 1) "" else "s", state$n_missing)
  if (state$type == "numeric") {
    paste(base, sprintf("Median: %s %s. Middle half of answers: %s to %s. Range: %s to %s.",
                        format(round(stats::median(v), 2)), g1_unit(state$var),
                        format(round(stats::quantile(v, 0.25, type = 7), 2)),
                        format(round(stats::quantile(v, 0.75, type = 7), 2)),
                        format(min(v)), format(max(v))))
  } else {
    med <- stats::median(v)
    med_txt <- if (med == floor(med)) sprintf("%d (%s)", as.integer(med), frequency_labels[as.character(med)])
               else sprintf("%s (between %s and %s)", format(med),
                            frequency_labels[as.character(floor(med))],
                            frequency_labels[as.character(ceiling(med))])
    top <- as.integer(names(which.max(table(v))))
    paste(base, sprintf("Median answer: %s. Most common answer: %d (%s), given by %d respondent%s.",
                        med_txt, top, frequency_labels[as.character(top)],
                        sum(v == top), if (sum(v == top) == 1) "" else "s"))
  }
}

g1_reading_text <- function(state) {
  if (!state$n_answered) return("")
  context <- switch(state$var,
    interruptions_per_hour = "Higher values mean more phone interruptions in a typical hour of independent study.",
    study_hours_per_week = "These are reported weekly hours of independent study, excluding scheduled classes. A few large answers can stretch the horizontal axis; changing the axis range does not change the full-selection summary.",
    term_gpa = "GPA refers to the respondent's most recently completed term, on a 0-4 scale. This distribution alone does not show how phone habits relate to grades.",
    course_load = "Course load is the reported number of courses in the reference term. The sidebar selects groups defined from this same variable.",
    alert_blocking_frequency = "Higher answer categories mean more frequent use of Do Not Disturb or Focus mode while studying.",
    response_frequency = "Higher answer categories mean checking or responding to phone interruptions more often before returning to work.",
    concentration_loss_frequency = "Higher answer categories mean losing one's place and needing to refocus more often. This question includes all reasons for losing concentration, not only phones.")
  caution <- if (state$n_answered < 10) "Fewer than 10 respondents answered in this selection, so the pattern is especially unstable." else "These patterns describe the selected respondents, not all students."
  paste(context, caution)
}

# ---- UI ---------------------------------------------------------------------
graph1UI <- function(id) {
  ns <- shiny::NS(id)
  choices <- stats::setNames(g1_variables, var_label(g1_variables))
  shiny::tagList(
    shiny::tags$style(shiny::HTML("
.g1-panel{color:#16384c}
.g1-controls{display:flex;gap:24px;align-items:flex-start;flex-wrap:wrap;background:#f0f5f8;border:1px solid #dfe9ef;border-radius:10px;padding:14px 18px;margin:10px 0 14px}
.g1-controls .form-group{margin-bottom:6px}
.g1-xbox{display:flex;gap:12px;align-items:flex-end;flex-wrap:wrap}
.g1-hint{font-size:12px;color:#536a79;margin:2px 0 0}
.g1-summary{background:#f3f8fa;border-left:4px solid #247c84;padding:14px 18px;margin:14px 0;border-radius:4px}
.g1-panel .shiny-output-error-validation{color:#8a5a00;background:#fff8e6;border-left:4px solid #b9861b;padding:16px;margin:10px 0}
.g1-scroll{overflow-x:auto}.g1-plot{min-width:640px}
.g1-method{font-size:13px;color:#536a79;line-height:1.65}
")),
    shiny::div(class = "g1-panel",
      shiny::h3("How often are students interrupted by their phones while studying?"),
      shiny::p("Choose a survey question to see how respondents answered it. Start with phone interruptions per study hour, then compare it with study time, GPA, course load and the three frequency questions."),
      shiny::div(class = "g1-controls",
        shiny::div(
          shiny::selectInput(ns("var"), "Variable to show", choices = choices,
                             selected = "interruptions_per_hour", width = "300px"),
          shiny::radioButtons(ns("yscale"), "Vertical axis shows",
                              c("Number of respondents" = "count",
                                "Percent of respondents" = "percent"),
                              selected = "count", inline = TRUE),
          shiny::selectInput(ns("palette"), "Bar colour",
            choices = c("Ocean" = "ocean", "Purple" = "purple", "Orange" = "orange"),
            selected = "ocean", width = "180px")
        ),
        shiny::div(
          shiny::uiOutput(ns("x_controls")),
          shiny::div(class = "g1-xbox",
            shiny::numericInput(ns("ymax"), "Vertical-axis maximum", value = NA,
                                min = 0, width = "170px"),
            shiny::actionButton(ns("reset"), "Reset axes")
          ),
          shiny::p(class = "g1-hint", "Leave the vertical-axis maximum blank for automatic scaling.")
        )
      ),
      shiny::div(class = "g1-scroll",
        shiny::div(class = "g1-plot", shiny::plotOutput(ns("plot"), height = "480px"))),
      shiny::div(class = "g1-summary", shiny::textOutput(ns("summary"))),
      shiny::p(shiny::textOutput(ns("reading"))),
      shiny::p(class = "g1-method",
        "Numeric questions are shown as histograms; the three frequency questions use an ordered 1-7 scale and are shown as bar charts. Respondents who left a question blank or chose Not applicable / Unsure are not counted for that question. Percentages are out of the respondents in the current selection who answered the question.")
    )
  )
}

# ---- Server -----------------------------------------------------------------
graph1Server <- function(id, filtered_data) {
  stopifnot(is.function(filtered_data))
  shiny::moduleServer(id, function(input, output, session) {
    ns <- session$ns
    var <- shiny::reactive({
      v <- input$var
      if (is.null(v) || !v %in% g1_variables) "interruptions_per_hour" else v
    })

    # Horizontal-axis controls are rebuilt whenever the variable (or reset) changes.
    output$x_controls <- shiny::renderUI({
      input$reset
      v <- var()
      if (g1_type(v) == "numeric") {
        r <- g1_default_range(v)
        step <- if (v == "term_gpa") 0.25 else 1
        shiny::div(class = "g1-xbox",
          shiny::numericInput(ns("xmin"), "Horizontal axis from", r[1], step = step, width = "150px"),
          shiny::numericInput(ns("xmax"), "to", r[2], step = step, width = "110px"),
          shiny::numericInput(ns("binwidth"), "Bar width", g1_binwidth[[v]],
                              min = 0, step = step, width = "110px"))
      } else {
        shiny::sliderInput(ns("xcat"), "Answer categories shown (1 = Never, 7 = Always)",
                           min = 1, max = 7, value = c(1, 7), step = 1, ticks = FALSE,
                           width = "330px")
      }
    })

    shiny::observeEvent(list(input$reset, input$var), {
      shiny::updateNumericInput(session, "ymax", value = NA)
    }, ignoreInit = TRUE)

    # Current horizontal range; NULL until the matching controls exist.
    xrange <- shiny::reactive({
      v <- var()
      if (g1_type(v) == "numeric") {
        shiny::req(!is.null(input$binwidth))
        list(from = input$xmin, to = input$xmax, width = input$binwidth)
      } else {
        shiny::req(input$xcat)
        list(from = as.integer(input$xcat[1]), to = as.integer(input$xcat[2]), width = NULL)
      }
    })

    output$plot <- shiny::renderPlot({
      v <- var()
      df <- filtered_data()
      check_data(df, v)                      # Member 1's helper: empty filter -> message
      r <- xrange()
      percent <- identical(input$yscale, "percent")
      if (g1_type(v) == "numeric") {
        msg <- g1_check_xrange(v, r$from, r$to)
        shiny::validate(shiny::need(is.null(msg), msg))
        msg <- g1_check_binwidth(v, r$from, r$to, r$width)
        shiny::validate(shiny::need(is.null(msg), msg))
      }
      state <- g1_prepare(df, v, r$from, r$to)
      shiny::validate(shiny::need(state$n_answered > 0,
        paste0("No responses for ", var_label(v), " in the current filter.")))
      shiny::validate(shiny::need(state$n_shown > 0,
        "No answers fall inside the chosen horizontal range. Widen the range or press Reset axes."))
      ymax <- input$ymax
      msg <- g1_check_ymax(ymax, g1_bar_heights(state, r$from, r$to, r$width, percent), percent)
      shiny::validate(shiny::need(is.null(msg), msg))
      print(g1_build_plot(state, r$from, r$to, r$width, percent, ymax, input$palette))
    }, res = 110)

    output$summary <- shiny::renderText({
      df <- filtered_data()
      if (nrow(df) == 0) return("No data for the current filter.")
      g1_summary_text(g1_prepare(df, var()))
    })
    output$reading <- shiny::renderText({
      g1_reading_text(g1_prepare(filtered_data(), var()))
    })
  })
}
