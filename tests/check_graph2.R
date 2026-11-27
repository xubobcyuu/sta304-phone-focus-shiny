# Run from the folder containing graph2_demo.R: Rscript tests/check_graph2.R
library(shiny)
library(ggplot2)
source(file.path("R", "graph2_module.R"))
d <- read.csv(file.path("tests", "graph2_fixture.csv"), na.strings = "NA")
checks <- 0L
check <- function(condition, description) {
  if (!isTRUE(condition)) stop(description, call. = FALSE)
  checks <<- checks + 1L
  cat(sprintf("PASS %02d: %s\n", checks, description))
}
s <- g2_prepare(d)
check(s$ok && s$n_eligible == 52L && s$n_complete == 51L && s$n_missing == 1L,
      "Verified dataset: 52 respondents, 51 complete pairs, 1 missing pair")
check(abs(s$rho - 0.3902898) < 1e-7, "Rank correlation matches the EDA result")
check(sum(s$counts$n) == 51L && nrow(s$counts) == 19L,
      "Bubble counts sum to complete pairs, with 19 occupied combinations")
check(s$counts$n[s$counts$x == 4 & s$counts$y == 4] == 8L,
      "Sometimes/Sometimes combination contains 8 respondents")
check(identical(d, read.csv(file.path("tests", "graph2_fixture.csv"), na.strings = "NA")),
      "Preparation leaves the source data unchanged")

for (term in unique(d$reference_term)) {
  z <- d[d$reference_term == term, , drop = FALSE]
  q <- g2_prepare(z)
  expected_n <- sum(complete.cases(z[c("response_frequency", "concentration_loss_frequency")]))
  check(q$ok && q$n_complete == expected_n && sum(q$counts$n) == expected_n,
        paste("Filtered counts agree with raw data:", term))
  if (expected_n > 0L) {
    built <- ggplot_build(g2_build_plot(q))
    check(nrow(built$data[[1]]) == nrow(q$counts), paste("Filtered plot builds:", term))
  }
}
empty <- g2_prepare(d[FALSE, , drop = FALSE])
check(empty$ok && empty$n_complete == 0L && nrow(empty$counts) == 0L,
      "Empty selection is handled without a data-processing error")
check(grepl("No complete answer pairs", g2_interpretation(empty)),
      "Empty selection receives an accurate explanation")
missing <- d
missing$response_frequency <- NA_real_
q <- g2_prepare(missing)
check(q$ok && q$n_complete == 0L && q$n_missing == 52L,
      "All-missing answers produce zero pairs, not artificial zero scores")
one <- g2_prepare(d[which(complete.cases(d))[1], , drop = FALSE])
check(one$ok && one$n_complete == 1L && is.na(one$rho) && one$small_sample,
      "One respondent produces a small-sample state with no correlation")
constant <- d[complete.cases(d), , drop = FALSE]
constant$response_frequency <- 4L
q <- g2_prepare(constant)
check(q$n_complete == 51L && is.na(q$rho) && grepl("no variation", g2_interpretation(q)),
      "Constant answers do not generate a misleading correlation")
bad <- d
bad$response_frequency[1] <- 8L
check(!g2_prepare(bad)$ok, "Out-of-range answer codes are rejected")
bad$response_frequency[1] <- 1.5
check(!g2_prepare(bad)$ok, "Non-integer ordinal codes are rejected")
bad$response_frequency[1] <- "4 - Sometimes"
check(!g2_prepare(bad)$ok, "Uncleaned text labels produce an explicit coding message")
check(!g2_prepare(d[setdiff(names(d), "response_frequency")])$ok,
      "Missing columns produce an explicit integration message")
with_factor <- d
with_factor$response_frequency <- factor(with_factor$response_frequency)
check(identical(g2_prepare(with_factor)$pairs, s$pairs), "Numeric factor levels retain their actual codes")
ineligible <- d
ineligible$reference_term[1] <- "no_completed_term"
q <- g2_prepare(ineligible)
check(q$n_ineligible == 1L && q$n_eligible == 51L,
      "No-completed-term responses follow the codebook exclusion")
with_ids <- d
with_ids$studentID <- paste0("not-for-display-", seq_len(nrow(d)))
check(identical(g2_prepare(with_ids)$pairs, s$pairs),
      "Extra administrative columns are ignored")
check(!"studentID" %in% names(d), "Preview dataset contains no student ID column")

builds <- lapply(names(g2_palettes), function(palette) ggplot_build(g2_build_plot(s, palette)))
check(length(unique(vapply(builds, function(b) paste(b$data[[1]]$fill, collapse = ","), character(1)))) == 3L,
      "All three palette choices produce different graph colours")
check(all(vapply(builds, function(b) nrow(b$data[[1]]) == 19L, logical(1))),
      "Changing colours preserves all answer combinations")
check(length(ggplot_build(g2_build_plot(s, show_counts = FALSE))$data) == 1L &&
      length(ggplot_build(g2_build_plot(s, show_counts = TRUE))$data) == 2L,
      "Count-label toggle controls the text layer")

# Shiny's testServer uses the app's actual reactive module, not a reimplementation.
shiny::testServer(graph2Server, args = list(filtered_data = shiny::reactiveVal(d)), {
  session$setInputs(palette = "viridis", show_counts = TRUE)
  check(state()$n_complete == 51L, "Reactive module starts with all complete pairs")
  before <- ggplot_build(current_plot())$data[[1]]$fill
  session$setInputs(palette = "ocean")
  after <- ggplot_build(current_plot())$data[[1]]$fill
  check(!identical(before, after), "Changing the live palette input updates the plot")
  filtered_data(d[d$reference_term == "winter_2026", , drop = FALSE])
  session$flushReact()
  check(state()$n_complete == 18L && grepl("18 respondents", output$interpretation),
        "Parent filter updates plot counts and interpretation together")
  filtered_data(d[FALSE, , drop = FALSE])
  session$flushReact()
  check(state()$n_complete == 0L && grepl("No complete", output$interpretation),
        "Empty reactive filter updates the explanation")
  validation <- tryCatch(current_plot(), error = function(e) e)
  check(inherits(validation, "shiny.silent.error"),
        "Empty reactive filter shows a Shiny validation message instead of crashing")
  filtered_data(d)
  session$flushReact()
  check(state()$n_complete == 51L && inherits(current_plot(), "ggplot"),
        "Plot recovers after clearing an empty filter")
})
cat(sprintf("\nAll %d checks passed.\n", checks))
