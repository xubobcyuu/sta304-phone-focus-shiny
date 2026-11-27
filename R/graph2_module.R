# Member 3: Checking/responding frequency and concentration-loss frequency.
# The module receives Member 1's reactive filtered data; it does not load a CSV.

g2_frequency_labels <- c("Never", "Very rarely", "Rarely", "Sometimes",
                         "Often", "Very often", "Always")

g2_palettes <- list(
  ocean = c("#E3F1FA", "#88BEDA", "#347DA7", "#144464"),
  forest = c("#E5F2E8", "#A1D0AF", "#459B75", "#15513C"),
  viridis = c("#440154", "#3B528B", "#21918C", "#5EC962", "#FDE725")
)

# Pairwise complete cases only: missing GPA does NOT exclude a respondent.
g2_prepare <- function(data, x_col = "response_frequency",
                       y_col = "concentration_loss_frequency") {
  fail <- function(message) list(ok = FALSE, message = message)
  if (!is.data.frame(data)) return(fail("Please supply the filtered survey data as a data frame."))
  absent <- setdiff(c(x_col, y_col), names(data))
  if (length(absent)) {
    return(fail(paste("Required column(s) missing:", paste(absent, collapse = ", "))))
  }
  n_input <- nrow(data)
  n_ineligible <- 0L
  if ("reference_term" %in% names(data)) {
    # Member 1 converts the original code to the readable factor label.
    ineligible <- !is.na(data$reference_term) &
      as.character(data$reference_term) %in% c("no_completed_term", "No completed term")
    n_ineligible <- sum(ineligible)
    data <- data[!ineligible, , drop = FALSE]
  }
  parse_score <- function(v) {
    raw <- trimws(as.character(v))
    missing <- is.na(v) | raw %in% c("", "NA")
    value <- suppressWarnings(as.numeric(raw))
    bad <- !missing & (is.na(value) | !is.finite(value) | !(value %in% 1:7))
    value[missing] <- NA_real_
    list(value = value, bad = bad)
  }
  x <- parse_score(data[[x_col]])
  y <- parse_score(data[[y_col]])
  if (any(x$bad) || any(y$bad)) {
    return(fail("The two frequency columns must contain the documented integer codes 1-7 or NA. Check the variable coding before plotting."))
  }
  complete <- !is.na(x$value) & !is.na(y$value)
  pairs <- data.frame(x = x$value[complete], y = y$value[complete])
  counts <- as.data.frame(table(
    x = factor(pairs$x, levels = 1:7), y = factor(pairs$y, levels = 1:7)
  ), stringsAsFactors = FALSE)
  names(counts)[3] <- "n"
  counts$x <- as.integer(as.character(counts$x))
  counts$y <- as.integer(as.character(counts$y))
  counts <- counts[counts$n > 0, , drop = FALSE]
  n <- nrow(pairs)
  rho <- if (n >= 3L && length(unique(pairs$x)) > 1L &&
             length(unique(pairs$y)) > 1L) {
    unname(stats::cor(pairs$x, pairs$y, method = "spearman"))
  } else NA_real_
  list(ok = TRUE, n_input = n_input, n_ineligible = n_ineligible,
       n_eligible = nrow(data), n_complete = n, n_missing = sum(!complete),
       pairs = pairs, counts = counts, rho = rho,
       small_sample = n > 0L && n < 10L)
}

g2_interpretation <- function(state) {
  if (!state$ok) return(state$message)
  if (state$n_complete == 0L) {
    return("No complete answer pairs are available in this selection. Choose a different filter to explore the relationship.")
  }
  lead <- sprintf("This graph uses %d respondent%s who answered both questions in the current selection.",
                  state$n_complete, if (state$n_complete == 1L) "" else "s")
  if (state$n_complete < 3L) {
    finding <- "There are fewer than three complete pairs, so a rank correlation is not reported."
  } else if (is.na(state$rho)) {
    finding <- "At least one answer scale has no variation in this selection, so a rank correlation is undefined."
  } else {
    direction <- if (abs(state$rho) < 0.0005) {
      "The observed rank correlation is approximately zero."
    } else if (state$rho > 0) {
      "The positive value indicates that more frequent checking/responding tends to occur with more frequent concentration loss in these responses."
    } else {
      "The negative value indicates that more frequent checking/responding tends to occur with less frequent concentration loss in these responses."
    }
    finding <- paste(sprintf("Spearman's rank correlation is %.3f.", state$rho), direction)
  }
  paste(lead, finding,
        "This is a descriptive association between self-reported, ordered responses; it does not show that phone use causes concentration loss.")
}

g2_build_plot <- function(state, palette = "viridis", show_counts = TRUE) {
  stopifnot(isTRUE(state$ok), state$n_complete > 0L)
  if (!palette %in% names(g2_palettes)) palette <- "viridis"
  colours <- g2_palettes[[palette]]
  counts <- state$counts
  top <- max(counts$n)
  ramp <- grDevices::colorRampPalette(colours)(101)
  rgb <- grDevices::col2rgb(ramp[1L + floor(100 * counts$n / top)]) / 255
  luminance <- as.numeric(c(0.2126, 0.7152, 0.0722) %*% rgb)
  counts$text_colour <- ifelse(luminance > 0.52, "#102B3A", "#FFFFFF")
  breaks <- sort(unique(c(1L, pretty(c(1, top), n = 4L), top)))
  breaks <- breaks[breaks >= 1 & breaks <= top & breaks == floor(breaks)]
  p <- ggplot2::ggplot(counts, ggplot2::aes(x = x, y = y)) +
    ggplot2::geom_point(ggplot2::aes(size = n, fill = n), shape = 21,
                        colour = "#365568", stroke = 0.45) +
    ggplot2::scale_size_area(max_size = 12, limits = c(0, top), guide = "none") +
    ggplot2::scale_fill_gradientn(colours = colours, limits = c(0, top),
                                  breaks = breaks, name = "Respondents") +
    ggplot2::scale_x_continuous(breaks = 1:7,
      labels = paste(1:7, g2_frequency_labels, sep = "\n"),
      limits = c(0.45, 7.55), expand = c(0, 0)) +
    ggplot2::scale_y_continuous(breaks = 1:7,
      labels = paste(1:7, g2_frequency_labels),
      limits = c(0.45, 7.55), expand = c(0, 0)) +
    ggplot2::labs(
      title = "Checking/responding and concentration loss",
      subtitle = sprintf("Current selection: %d complete answer pairs", state$n_complete),
      x = "Checking or responding to phone interruptions",
      y = "Losing place / needing to refocus",
      caption = "Bubble area and colour show the number of respondents at each answer combination."
    ) +
    ggplot2::theme_minimal(base_size = 12, base_family = "sans") +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = 16, colour = "#153A56"),
      plot.subtitle = ggplot2::element_text(colour = "#526674", margin = ggplot2::margin(b = 16)),
      axis.title = ggplot2::element_text(face = "bold", colour = "#254658"),
      axis.title.x = ggplot2::element_text(margin = ggplot2::margin(t = 14)),
      axis.title.y = ggplot2::element_text(margin = ggplot2::margin(r = 12)),
      axis.text = ggplot2::element_text(colour = "#344C5B", size = 10),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = "#E4EBF0", linewidth = 0.4),
      legend.position = "bottom", legend.title = ggplot2::element_text(size = 10),
      plot.caption = ggplot2::element_text(colour = "#526674", size = 9, hjust = 0),
      plot.margin = ggplot2::margin(18, 20, 14, 12)
    )
  if (isTRUE(show_counts)) {
    p <- p + ggplot2::geom_text(ggplot2::aes(label = n, colour = text_colour),
                              size = 3.4, fontface = "bold") +
      ggplot2::scale_colour_identity()
  }
  p
}

graph2UI <- function(id) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::tags$style(shiny::HTML("\n.g2-panel{color:#16384c}.g2-controls{display:flex;gap:28px;align-items:center;flex-wrap:wrap;margin:8px 0 14px}.g2-controls .form-group{margin-bottom:0}.g2-metrics{display:flex;gap:14px;flex-wrap:wrap;margin:16px 0}.g2-metric{flex:1;min-width:165px;background:#f0f5f8;border:1px solid #dfe9ef;border-radius:10px;padding:15px 18px}.g2-number{display:block;font-size:28px;font-weight:700;line-height:1.2}.g2-label{display:block;color:#536a79;margin-top:6px;font-size:13px}.g2-note{background:#f3f8fa;border-left:4px solid #247c84;padding:16px 20px;margin:18px 0;border-radius:4px}.g2-warning{background:#fff8e6;border-left:4px solid #b9861b;padding:12px 16px;margin:12px 0}.g2-scroll{overflow-x:auto}.g2-plot{min-width:700px}.g2-context{color:#536a79;margin-top:10px}.g2-panel .shiny-output-error-validation{color:#536a79;padding:30px 15px}.g2-method{font-size:13px;color:#536a79;line-height:1.65}\n")),
    shiny::div(class = "g2-panel",
      shiny::h3("When students check their phones, do they lose focus more often?"),
      shiny::p("Explore the relationship between checking/responding to phone interruptions and losing your place during independent study."),
      shiny::div(class = "g2-controls",
        shiny::selectInput(ns("palette"), "Graph colours",
          choices = c("Colour-blind friendly (Viridis)" = "viridis", "Ocean blue" = "ocean", "Forest green" = "forest"),
          selected = "viridis", width = "270px"),
        shiny::checkboxInput(ns("show_counts"), "Show respondent counts on bubbles", TRUE)
      ),
      shiny::uiOutput(ns("metrics")),
      shiny::uiOutput(ns("warning")),
      shiny::div(class = "g2-scroll",
        shiny::div(class = "g2-plot", shiny::plotOutput(ns("plot"), height = "620px"))),
      shiny::div(class = "g2-note", shiny::h4("What does this show?"),
        shiny::textOutput(ns("interpretation"))),
      shiny::p(class = "g2-method",
        "Both questions use an ordered 1-7 frequency scale: Never, Very rarely, Rarely, Sometimes, Often, Very often, Always. The concentration-loss question covers any reason for losing focus, not only phones."),
      shiny::p(class = "g2-method",
        "Only respondents who answered both questions are plotted. These self-reported findings describe the selected respondents.")
    )
  )
}

graph2Server <- function(id, filtered_data,
                         x_col = "response_frequency",
                         y_col = "concentration_loss_frequency") {
  stopifnot(is.function(filtered_data))
  shiny::moduleServer(id, function(input, output, session) {
    state <- shiny::reactive(g2_prepare(filtered_data(), x_col, y_col))
    palette <- shiny::reactive({
      value <- input$palette
      if (is.null(value) || !value %in% names(g2_palettes)) "viridis" else value
    })
    current_plot <- shiny::reactive({
      s <- state()
      shiny::validate(shiny::need(s$ok, s$message))
      shiny::validate(shiny::need(s$n_complete > 0,
        "No complete answer pairs are available. Please choose another filter."))
      show <- if (is.null(input$show_counts)) TRUE else isTRUE(input$show_counts)
      g2_build_plot(s, palette(), show)
    })
    output$plot <- shiny::renderPlot({ print(current_plot()) }, res = 110)
    output$metrics <- shiny::renderUI({
      s <- state()
      shiny::validate(shiny::need(s$ok, s$message))
      card <- function(value, label) shiny::div(class = "g2-metric",
        shiny::span(class = "g2-number", value), shiny::span(class = "g2-label", label))
      shiny::div(class = "g2-metrics",
        card(s$n_eligible, "Eligible responses in selection"),
        card(s$n_complete, "Complete answer pairs plotted"),
        card(s$n_missing, "Missing one or both answers"))
    })
    output$warning <- shiny::renderUI({
      s <- state()
      if (!s$ok) return(NULL)
      notes <- character()
      if (s$n_ineligible > 0L) notes <- c(notes, sprintf(
        "%d response(s) with no completed reference term were excluded, following the survey codebook.", s$n_ineligible))
      if (s$small_sample) notes <- c(notes,
        "This selection contains fewer than 10 complete answer pairs. Treat patterns as especially unstable.")
      if (!length(notes)) return(NULL)
      shiny::div(class = "g2-warning", paste(notes, collapse = " "))
    })
    output$interpretation <- shiny::renderText(g2_interpretation(state()))
    list(summary = state, plot = current_plot, interpretation =
           shiny::reactive(g2_interpretation(state())))
  })
}
