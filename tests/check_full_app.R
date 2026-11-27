# Run from the website root after installing shiny and ggplot2.
app <- source("app.R")$value
stopifnot(inherits(app, "shiny.appobj"), nrow(survey) == 52L,
          !"studentID" %in% names(survey))
app_checks <- 0L
verify <- function(label, condition) {
  if (!isTRUE(condition)) stop("FAILED: ", label)
  app_checks <<- app_checks + 1L
  cat("PASS APP", app_checks, ": ", label, "\n", sep = "")
}
html <- htmltools::renderTags(ui)$html
verify("Shared filter, both plots and all tabs exist", all(vapply(
  c("resp-group", "graph1-plot", "graph2-plot", "Research Question 1", "Research Question 2", "About the Survey"),
  function(x) grepl(x, html, fixed=TRUE), logical(1))))
verify("About explains sampling, missingness and privacy", all(vapply(
  c("non-probability", "not randomly selected", "No missing answers are imputed", "Names, respondent IDs"),
  function(x) grepl(x, html, fixed=TRUE), logical(1))))
testServer(server, {
  session$setInputs(`graph1-var`="interruptions_per_hour", `graph1-xmin`=0,
    `graph1-xmax`=20, `graph1-binwidth`=1, `graph1-ymax`=NA,
    `graph1-yscale`="count", `graph1-palette`="ocean",
    `graph2-palette`="viridis", `graph2-show_counts`=TRUE)
  groups <- c("all", "1-2 courses", "3-4 courses", "5+ courses")
  for (i in seq_along(groups)) {
    session$setInputs(`resp-group`=groups[i])
    verify(paste(groups[i], "shared selection"), nrow(filtered()) == c(52,19,16,15)[i])
    verify(paste(groups[i], "Graph 1 valid n"), grepl(paste(c(47,19,14,13)[i], "respondents answered"), output$`graph1-summary`, fixed=TRUE))
    verify(paste(groups[i], "Graph 2 complete n"), grepl(as.character(c(51,19,16,15)[i]), output$`graph2-interpretation`, fixed=TRUE))
    verify(paste(groups[i], "both graphs render"), !is.null(output$`graph1-plot`$src) && !is.null(output$`graph2-plot`$src))
  }
  session$setInputs(`resp-group`="all")
  for (p in names(g1_colours)) {
    session$setInputs(`graph1-palette`=p)
    verify(paste("Graph 1 palette",p), !is.null(output$`graph1-plot`$src))
    st <- g1_prepare(survey,"interruptions_per_hour",0,20)
    layer <- ggplot2::ggplot_build(g1_build_plot(st,0,20,1,palette=p))$data[[1]]
    verify(paste("Graph 1 rendered fill",p), all(layer$fill == unname(g1_colours[p])))
  }
  for (p in c("viridis","ocean","forest")) {
    session$setInputs(`graph2-palette`=p, `graph2-show_counts`=FALSE)
    verify(paste("Graph 2 palette",p), !is.null(output$`graph2-plot`$src))
  }
  readings <- character()
  for (v in g1_variables) {
    if (g1_type(v) == "numeric") {
      r <- g1_default_range(v)
      session$setInputs(`graph1-var`=v, `graph1-xmin`=r[1], `graph1-xmax`=r[2], `graph1-binwidth`=g1_binwidth[[v]])
    } else session$setInputs(`graph1-var`=v, `graph1-xcat`=c(1,7))
    readings <- c(readings,output$`graph1-reading`)
    verify(paste("Full app variable",v), !is.null(output$`graph1-plot`$src) && nzchar(tail(readings,1)))
  }
  verify("All seven variables receive distinct explanations", length(unique(readings)) == 7L)
})
verify("Published CSV excludes identifiers", !any(grepl("studentID|email|name|timestamp", names(read.csv("STA304_Data_Cleaned.csv")), ignore.case=TRUE)))
cat("All", app_checks, "full-app checks passed.\n")
