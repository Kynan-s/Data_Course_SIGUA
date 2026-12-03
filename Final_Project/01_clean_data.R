
library(tidyverse)
library(janitor)
library(skimr)


## read the raw data using a relative path
df_raw = read.csv('places_county_2025.csv')

## examine the data (rows, cols, col names)
dim(df_raw)
names(df_raw)


## clean the column names, keep only the columns I need, and rename them
## crude = actual % of adults, adj = age-adjusted % (used in the report)
df_clean = df_raw %>%
  clean_names() %>%
  select(state = state_abbr,
         county = county_name,
         fips = county_fips,
         adult_pop = total_pop18plus,
         geolocation,
         diabetes_crude = diabetes_crude_prev,
         diabetes_adj = diabetes_adj_prev,
         obesity_crude = obesity_crude_prev,
         obesity_adj = obesity_adj_prev,
         inactivity_crude = lpa_crude_prev,     
         inactivity_adj = lpa_adj_prev,
         high_bp_crude = bphigh_crude_prev,
         high_bp_adj = bphigh_adj_prev,
         smoking_crude = csmoking_crude_prev,
         smoking_adj = csmoking_adj_prev,
         uninsured_crude = access2_crude_prev,  
         uninsured_adj = access2_adj_prev,
         checkup_crude = checkup_crude_prev,    
         checkup_adj = checkup_adj_prev)


## adult population is saved as text with commas ("1,185,813")
## remove the commas and turn it into a number
df_clean = df_clean %>%
  mutate(adult_pop = as.numeric(str_remove_all(adult_pop, ',')))


## remove "POINT (" and ")" then separate into longitude and latitude
df_clean = df_clean %>%
  mutate(geolocation = str_remove(geolocation, 'POINT \\('),
         geolocation = str_remove(geolocation, '\\)')) %>%
  separate(geolocation, into = c('lon', 'lat'), sep = ' ', convert = T)


## add new columns to use for filtering later
df_clean = df_clean %>%
  mutate(utah = state == 'UT',
         # KY and PA are missing most measures in the 2025 data
         has_core = !is.na(diabetes_adj) & !is.na(obesity_adj) &
                    !is.na(inactivity_adj) & !is.na(high_bp_adj) &
                    !is.na(smoking_adj) & !is.na(uninsured_adj) &
                    !is.na(checkup_adj),
         # rates are unstable in very small counties
         small_county = adult_pop < 1000,
         # estimated number of adults with diabetes
         diabetes_adults = round(diabetes_crude / 100 * adult_pop))


## check the cleaned data
skim(df_clean)

nrow(df_clean)                                     # all counties
sum(df_clean$has_core == FALSE)                    # missing data (KY and PA)
sum(df_clean$has_core & df_clean$small_county)     # small counties
sum(df_clean$utah)                                 # Utah counties


## save the cleaned data
write.csv(df_clean, 'cleaned_places.csv', row.names = F)
