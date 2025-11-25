if (!require("pacman")) install.packages("pacman")
pacman::p_load(
  knitr, DiagrammeR, lmtest, Statamarkdown, fs, ggplot2,
  ComplexUpset, tidyverse, magrittr, clock, lubridate, RStata,
  vtable, openxlsx, skimr, dplyr, flextable, ftExtra, scales, officer,
  janitor, kableExtra, sjlabelled, readxl, rio, hrbrthemes, viridis,
  haven, here, labelled, Hmisc, assertr, psych, ggrepel, forcats, reshape2,
  purrr, data.table, performance, lme4, consort, gt, modelsummary, sjmisc,
  assertthat, glue, ggtext, gtExtras, ggridges, officer, reactable, emo, reactable, htmltools, ggExtra, ggside, rvg
)

options("RStata.StataPath" = "/Applications/Stata/StataMP.app/Contents/MacOS/stata-mp")
options(
  "RStata.StataVersion" = 19,
  echo = TRUE
)

# Defining paths and source files names
root <- here() # User home directory

nm_pptx <- "test_ppt.pptx"
nm_new_pptx <- "test_ppt_with_image.pptx"

home <- here(root, "/testing_stata_ppt/") # Project folder
path_src <- here(home, "src")
path_pptx <- here(home, "ppt")
path_imgs <- here(home, "imgs")
path_functions <- here(home, "_rfunctions")
