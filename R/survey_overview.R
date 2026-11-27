# Survey Overview and Interpretation

library(shiny)

# Graph 1 interpretation

graph1_text <- "The distribution of phone interruptions suggests that most respondents experience approximately 2-5 interruptions per hour of independent study, with a median of three interruptions. However, responses vary considerably, with a smaller number of respondents reporting particularly high frequencies. Six respondents reported experiencing 10 or more interruptions per hour, with the maximum reaching 20. When comparing course loads, respondents taking five or more courses reported a higher median number of interruptions (4) than those taking one to two courses (3) or three to four courses (2). Although this may suggest a relationship between course load and phone interruptions, the relatively small subgroup sizes mean that these differences should be interpreted cautiously."

# 2. Graph 2 interpretation

graph2_text <- "The results indicate a positive association between the frequency of checking or responding to phone interruptions and the frequency of concentration loss during independent study. Across all 51 respondents who answered both questions, Spearman's rank correlation was 0.390, suggesting that students who check their phones more frequently also tend to experience concentration loss more frequently. This positive association was observed across all course-load groups, with the strongest correlation occurring among respondents taking five or more courses (0.434). However, these findings represent an association rather than a causal relationship."

# 3. Survey methodology

research_purpose <- "This survey investigates the relationship between students' phone usage habits and their experiences with independent studying. It examines phone interruptions, checking and responding behaviours, concentration loss, and other study habits such as weekly study hours and course load."

target_respondents <- "The target respondents are students taking STA304H5 F who engage in independent studying."

sample_size <- "The survey collected responses from 52 participants. The number of valid responses varies across questions due to some participants not answering every question."

sampling_method <- "Responses were collected voluntarily in the course survey setting from 29 September to 11 October 2026. This is a non-probability sample: respondents were not randomly selected from all University of Toronto students."

limitations <- "The survey relies on self-reported responses, which may not perfectly reflect actual phone usage or study habits. Voluntary participation can introduce selection bias, and the results should not be generalized to all students. Missing responses result in varying sample sizes across analyses. Small subgroup sizes make comparisons uncertain. Reported extreme values are retained rather than silently changed. These observational results do not establish causation."

missing_answers <- "Blank and Not applicable / Unsure answers are treated as missing, not as zero. Graph 1 uses respondents who answered its selected question. Graph 2 uses respondents who answered both frequency questions. No missing answers are imputed. The two respondents missing course load appear only in All respondents."

privacy_note <- "Names, respondent IDs, contact details and timestamps are not included in the website data. Results are presented as distributions, counts and summary statistics."

# 4. Survey overview UI

surveyOverviewUI <- function() {
  
  tagList(
    
    h2("Survey Overview"),
    
    p(research_purpose),
    
    h3("Target Respondents"),
    p(target_respondents),
    
    h3("Sample Size"),
    p(sample_size),

    
    h3("Limitations"),
    p(limitations),
    
    hr(),
    
    h2("Interpretation of Findings"),
    
    h3("Graph 1: Distribution of Survey Responses"),
    p(graph1_text),
    
    h3("Graph 2: Phone Checking and Concentration Loss"),
    p(graph2_text)
    
  )
}
