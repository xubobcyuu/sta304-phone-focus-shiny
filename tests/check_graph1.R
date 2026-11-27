# Member 2: checks for Graph 1. Run from the repository folder:
#   source("tests/check_graph1.R")
library(shiny); library(ggplot2)
source("data_prep.R", local = TRUE)
source(file.path("R", "graph1_module.R"), local = TRUE)
ok <- 0L
check <- function(desc, cond) { if (!isTRUE(cond)) stop("FAILED: ", desc); ok <<- ok + 1L; cat("ok -", desc, "\n") }
draws <- function(expr) tryCatch({ force(expr); TRUE }, error = function(e) conditionMessage(e))

testServer(function(input, output, session) {
  filtered <- filterServer("resp")
  graph1Server("graph1", filtered_data = filtered)
}, {
  sel <- function(g) session$setInputs(`resp-group` = g)
  g1 <- function(...) { args <- list(...); names(args) <- paste0("graph1-", names(args)); do.call(session$setInputs, args) }
  n_of <- function() nrow(filtered())

  # 1. Filter: sample sizes match Member 1's numbers
  for (g in c("all", "1-2 courses", "3-4 courses", "5+ courses")) {
    sel(g); g1(var = "interruptions_per_hour", yscale = "count", xmin = 0, xmax = 20, binwidth = 1, ymax = NA)
    check(sprintf("filter %s -> n = %d", g, n_of()), n_of() == c(all = 52, `1-2 courses` = 19, `3-4 courses` = 16, `5+ courses` = 15)[[g]])
    check(sprintf("plot draws for %s", g), isTRUE(draws(output$`graph1-plot`)))
  }
  sel("1-2 courses"); s12 <- output$`graph1-summary`
  sel("all");         sall <- output$`graph1-summary`
  check("summary text changes with filter", !identical(s12, sall))
  check("summary for All mentions 47 answers", grepl("47 respondents answered", sall))

  # 2. Variable switching: every variable draws, summary changes
  for (v in g1_variables) {
    if (g1_type(v) == "numeric") { r <- g1_default_range(v); g1(var = v, xmin = r[1], xmax = r[2], binwidth = g1_binwidth[[v]]) }
    else g1(var = v, xcat = c(1, 7))
    check(paste("variable switch draws:", v), isTRUE(draws(output$`graph1-plot`)))
  }

  # 3. Axis adjustment: valid ranges draw, invalid ones give messages (no crash)
  g1(var = "study_hours_per_week", xmin = 0, xmax = 60, binwidth = 5, ymax = NA)
  check("zoomed range 0-60 draws", isTRUE(draws(output$`graph1-plot`)))
  g1(xmin = 50, xmax = 10)
  check("from > to gives a message", grepl("smaller than the upper", draws(output$`graph1-plot`)))
  g1(xmin = -10, xmax = 60)
  check("negative hours rejected", grepl("can only range", draws(output$`graph1-plot`)))
  g1(xmin = 0, xmax = 60, binwidth = 0)
  check("bar width 0 rejected", grepl("positive", draws(output$`graph1-plot`)))
  g1(binwidth = 5, xmin = 0, xmax = 1)
  check("range with no answers gives a message", grepl("No answers fall inside|larger than the whole", draws(output$`graph1-plot`)))
  g1(xmin = 0, xmax = 60, binwidth = 5, ymax = 3)
  check("y max below tallest bar rejected", grepl("at least", draws(output$`graph1-plot`)))
  g1(ymax = 30)
  check("valid y max draws", isTRUE(draws(output$`graph1-plot`)))
  g1(yscale = "percent", ymax = 150)
  check("percent y max > 100 rejected", grepl("100", draws(output$`graph1-plot`)))
  g1(ymax = NA)
  check("percent axis draws", isTRUE(draws(output$`graph1-plot`)))
  g1(var = "term_gpa", xmin = 0, xmax = 5, binwidth = 0.25)
  check("GPA above 4 rejected", grepl("0 to 4", draws(output$`graph1-plot`)))
  g1(var = "concentration_loss_frequency", xcat = c(4, 7), yscale = "count")
  check("ordinal category range draws", isTRUE(draws(output$`graph1-plot`)))
})

# 4. Empty selection does not crash (filter returns 0 rows)
testServer(function(input, output, session) {
  graph1Server("graph1", filtered_data = reactive(survey[0, ]))
}, {
  session$setInputs(`graph1-var` = "interruptions_per_hour", `graph1-xmin` = 0, `graph1-xmax` = 20, `graph1-binwidth` = 1, `graph1-yscale` = "count", `graph1-ymax` = NA)
  check("empty data -> 'No data for the current filter.'", grepl("No data for the current filter", draws(output$`graph1-plot`)))
  check("empty data summary", output$`graph1-summary` == "No data for the current filter.")
})

# 5. Bar heights add up to the number of answers shown
st <- g1_prepare(survey, "interruptions_per_hour", 0, 20)
check("histogram counts sum to 47", sum(g1_bar_heights(st, 0, 20, 1, FALSE)) == 47)
st <- g1_prepare(survey, "response_frequency", 1, 7)
check("bar chart counts sum to 51", sum(g1_bar_heights(st, 1, 7, NULL, FALSE)) == 51)
check("percents sum to 100", abs(sum(g1_bar_heights(st, 1, 7, NULL, TRUE)) - 100) < 1e-9)
cat("\nAll", ok, "Graph 1 checks passed.\n")
