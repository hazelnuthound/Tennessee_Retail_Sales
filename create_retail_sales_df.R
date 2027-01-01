library(tidyverse)
library(readxl)

make_a_df <- function(file, date, sheet, skip_lines) {
  df <- readxl::read_excel(
    path = file,
    sheet = sheet,
    skip = skip_lines,
    col_types = "text",
    .name_repair = "universal"
  ) %>%
    mutate(
      year = date,
      month = sheet,
    ) %>%
    rename_with(
      ~ .x %>%
        stringi::stri_trans_general("Latin-ASCII") %>% ##### Issue with special character in "Decor"
        str_to_lower() %>%
        str_replace_all("[^a-z0-9]+", "_") %>%
        str_remove("_$") %>%
        str_replace("^apparel_accessor(y|ies)$", "apparel_accessories") %>%
        str_replace("^building_materials$", "building_materials")
    )
}

dat <- list.files("Data")

file_dates <- tibble(
  file = dat,
  date = dat %>%
    str_extract("\\d{4}")
)

######################## Trim input data frame to exclude future months of curent year
most_recent_year <- max(file_dates$date, na.rm = TRUE)

most_recent_quarter <- file_dates %>%
  filter(date == most_recent_year) %>%
  mutate(most_recent_quarter = str_extract(file, "Q\\d{1}")) %>%
  pull(most_recent_quarter)

Q1 <- setdiff(
  sheet,
  c(
    "January",
    "February",
    "March",
    "Table"
  )
)

Q2 <- setdiff(
  sheet,
  c(
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "Table"
  )
)

Q3 <- setdiff(
  sheet,
  c(
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "Table"
  )
)

Q4 <- character(0)

sheet <- c(month.name, "Table")

input <- file_dates %>%
  expand_grid(sheet) %>%
  filter(
    date != most_recent_year |
      !sheet %in% get(most_recent_quarter)
  ) %>%
  mutate(
    skip_lines = 3,
    file = file.path("Data", file),
    sheet = case_when(
      date == "1999" & sheet == "Table" ~ "Table (2)",
      date == "2000" & sheet == "Table" ~ "Total",
      date == "2001" & sheet == "Table" ~ "Total",

      TRUE ~ sheet
    )
  )

######################## Create data frames
r <- purrr::pmap(input, make_a_df)

eoy_ytd <- bind_rows(r) %>%
  filter(month %in% c("Table", "Table (2)", "Total")) %>%
  select(-month) %>%
  filter(county != "End of Worksheet") %>%
  pivot_longer(
    cols = -c(county, year),
    names_to = "measure",
    values_to = "value"
  ) %>%
  mutate(value = as.numeric(value)) %>%
  mutate(county = str_replace(county, "zTotal", "Statewide"))


revenue <- bind_rows(r) %>%
  filter(!month %in% c("Table", "Table (2)", "Total")) %>%
  mutate(
    date = lubridate::ymd(paste(year, match(month, month.name), 1, sep = "-"))
  ) %>%
  select(-year, -month) %>%
  filter(county != "End of Worksheet") %>%
  pivot_longer(
    cols = -c(county, date),
    names_to = "measure",
    values_to = "value"
  ) %>%
  mutate(value = as.numeric(value)) %>%
  mutate(county = str_replace(county, "zTotal", "Statewide"))

rm(list = ls(pattern = "^input|^dat|^file|^sheet|^Q"))

######################## Save data frames
write_csv(eoy_ytd, "Output/tn_revenue_eoy_ytd.csv")
write_csv(revenue, "Output/tn_revenue.csv")
