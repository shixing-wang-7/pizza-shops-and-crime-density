#CRIME RATES & PIZZA SHOPS IN NYC-----------------------------------------------

#This project explores if there's any relationship between pizza shop density and crime density

#Data used in this project are from NYC Open Data
  #NYPD Complaint Data Current (Year to Date): https://data.cityofnewyork.us/Public-Safety/NYPD-Complaint-Data-Current-Year-To-Date-/5uac-w243/about_data
  #DOHMH New York City Restaurant Inspection Results: https://data.cityofnewyork.us/Health/DOHMH-New-York-City-Restaurant-Inspection-Results/43nn-pn8j/about_data
  #Community Districts: https://data.cityofnewyork.us/City-Government/Community-Districts/5crt-au7u/about_data

#Research Time Range: October 1, 2021 – September 30, 2026

#Libraries----------------------------------------------------------------------
library(sf) #Spatial Data Analysis
library(dplyr) #Data Management
library(ggplot2) #Data Visualization

#Work directory-----------------------------------------------------------------
setwd("C:/your-own-file-location")
getwd()

#Import data files--------------------------------------------------------------
crime <- read.csv("NYPD_Complaint_Data_Current.csv")
shops <- read.csv("DOHMH_New_York_City_Restaurant_Inspection.csv")
districts <- st_read("Community_Districts.shp")

head(crime)
head(shops)
head(districts)

ls(crime)
ls(shops)
ls(districts)

#Data cleaning------------------------------------------------------------------
#Selecting the columns I need
  #CMPLNT_NUM - Complaint ID
  #CMPLNY_FR_DT - Complaint occurrence date
  #CAMIS - Restaurant ID
crime <- crime %>%
  select(c(CMPLNT_NUM, CMPLNT_FR_DT, LAW_CAT_CD, Latitude, Longitude))

shops <- shops %>%
  select(c(CAMIS, CUISINE.DESCRIPTION, Latitude, Longitude))

#Removing missing values
crime <- na.omit(crime)
shops <- na.omit(shops)

ls(crime)
ls(shops)

#Filtering out pizza shops
pizza_raw <- shops %>%
  filter(CUISINE.DESCRIPTION == "Pizza")

#Removing duplicated pizza shops
  #NYC DOHMH conducts inspections at least once a year so there would be duplicates since this research covers a 5-year period
pizza <- pizza_raw %>%
  distinct(CAMIS, .keep_all = TRUE)

head(pizza)

#Checking crime categories
unique(crime$LAW_CAT_CD)
table(crime$LAW_CAT_CD)

#Converting & matching data to each other---------------------------------------
#Checking the map's structure
st_crs(districts)
class(districts)
st_geometry_type(districts)

#Convert crime records into data points
crime_points <- st_as_sf(x = crime,
                         coords = c("Longitude", "Latitude"),
                         crs = 4326)

#Convert pizza shops into data points
pizza_points <- st_as_sf(x = pizza,
                         coords = c("Longitude", "Latitude"),
                         crs = 4326)

class(crime_points)
class(pizza_points)

st_geometry_type(crime_points)
st_geometry_type(pizza_points)

st_crs(crime_points)
st_crs(pizza_points)

#Creating separate groups for different crime level
felony <- crime_points %>%
  filter(LAW_CAT_CD == "FELONY")

misdemeanor <- crime_points %>%
  filter(LAW_CAT_CD == "MISDEMEANOR")

violation <- crime_points %>%
  filter(LAW_CAT_CD == "VIOLATION")

#Matching crime data points
#Because the dataset is relatively large, I'm splitting it into smaller batches to reduce processing time
#Felony
felony_batches <- split(felony,
                        ceiling(seq_len(nrow(felony)) / 50000))

length(felony_batches) #Checking how many batches I have

felony1 <- st_intersects(districts, felony_batches[[1]])
felony2 <- st_intersects(districts, felony_batches[[2]])
felony3 <- st_intersects(districts, felony_batches[[3]])

felony_district <- districts %>%
  mutate(felony_count = lengths(felony1) +
           lengths(felony2) +
           lengths(felony3))

head(felony_district)

#Misdemeanor
misdem_batches <- split(misdemeanor,
                             ceiling(seq_len(nrow(misdemeanor)) / 50000))

length(misdem_batches)

misdem1 <- st_intersects(districts, misdem_batches[[1]])
misdem2 <- st_intersects(districts, misdem_batches[[2]])
misdem3 <- st_intersects(districts, misdem_batches[[3]])
misdem4 <- st_intersects(districts, misdem_batches[[4]])
misdem5 <- st_intersects(districts, misdem_batches[[5]])

misdem_district <- districts %>%
  mutate(misdemeanor_count = lengths(misdem1) +
           lengths(misdem2) +
           lengths(misdem3) +
           lengths(misdem4) +
           lengths(misdem5))

head(misdem_district)

#Violation
violat_batches <- split(violation,
                           ceiling(seq_len(nrow(violation)) / 50000))

length(violat_batches)

violat1 <- st_intersects(districts, violat_batches[[1]])
violat2 <- st_intersects(districts, violat_batches[[2]])

violat_district <- districts %>%
  mutate(violation_count = lengths(violat1) +
           lengths(violat2))

head(violat_district)

#Matching pizza shop data points
pizza_district <- districts %>%
  st_join(y = pizza_points, join = st_intersects) %>%
  group_by(boro_cd) %>%
  summarize(pizza_count = n_distinct(CAMIS))

head(pizza_district)

#Combining all
district_all <- felony_district %>%
  mutate(
    misdemeanor_count = misdem_district$misdemeanor_count,
    violation_count = violat_district$violation_count,
    pizza_count = pizza_district$pizza_count) 

head(district_all)
nrow(district_all)

#Total crimes
district_all <- district_all %>%
  mutate(total_crime = felony_count +
           misdemeanor_count +
           violation_count)

#Calculating density------------------------------------------------------------
#District area (originally in meter)
districts$area <- st_area(districts) 
district_all$area <- as.numeric(districts$area)
district_all$area_km <- district_all$area / 1000000 #Convert to km

#Pizza shop density (per km^2)
district_all$pizza_density <- district_all$pizza_count / district_all$area_km

#Total crime density (per km^2)
district_all$total_crime_density <- district_all$total_crime / district_all$area_km

#Crime density by category (per km^2)
district_all$felony_density <- district_all$felony_count / district_all$area_km
district_all$misdem_density <- district_all$misdemeanor_count / district_all$area_km
district_all$violat_density <- district_all$violation_count / district_all$area_km

print(district_all[, c("area_km", "pizza_density", "total_crime_density",
                       "felony_density", "misdem_density", "violat_density")])

map_crime <- ggplot(district_all) +
  geom_sf(aes(fill = total_crime_density), color = "#377a4e") +
  scale_fill_gradient(low = "#fff4da", high = "#377a4e", name = "Crime Incidents per km²") +
  labs(title = "Crime Density Across NYC") +
  coord_sf(datum = NA) +
  theme_void() +
  theme(text = element_text(family = "Roboto Slab", color = "#377a4e"),
        plot.title = element_text(size = 20,face = "bold",hjust = 0.5),
        legend.title = element_text(size = 12),
        legend.text = element_text(size = 10),
        plot.background = element_rect(fill = "#fff4da",color = NA))
map_crime

map_pizza <- ggplot(district_all) +
  geom_sf(aes(fill = pizza_density), color = "#377a4e") +
  scale_fill_gradient(low = "#fff4da", high = "#377a4e", name = "Pizza Shops per km²") +
  labs(title = "Pizza Shop Density Across NYC") +
  coord_sf(datum = NA) +
  theme_void() +
  theme(text = element_text(family = "Roboto Slab", color = "#377a4e"),
        plot.title = element_text(size = 20,face = "bold",hjust = 0.5),
        legend.title = element_text(size = 12),
        legend.text = element_text(size = 10),
        plot.background = element_rect(fill = "#fff4da",color = NA))
map_pizza

#Analysis-----------------------------------------------------------------------
#Scatterplot
#Total crime density & pizza shop density
ggplot(district_all,
       aes(x = pizza_density,
           y = total_crime_density)) +
  geom_point(colour = "#377a4e",
             size = 5,
             alpha = 0.7) +
  geom_smooth(method = "lm",
              color = "#ae2324",
              linewidth = 1,
              se = FALSE) +
  labs(title = "Pizza Shop Density & Crime Density in NYC",
       x = "Pizza Shops per km²",
       y = "Crime Incidents per km²") +
  theme_minimal() +
  theme(text = element_text(family = "Roboto Slab", color = "#377a4e"),
        plot.title = element_text(size = 20,face = "bold", hjust = 0.5, margin = margin(b = 5)),
        axis.text.x = element_text(family = "Roboto Slab", size = 12,hjust = 1,color = "#377a4e"),
        axis.text.y = element_text(family = "Roboto Slab", size = 12, color = "#377a4e"),
        axis.title = element_text(family = "Roboto Slab", face = "plain",size = 12),
        panel.grid = element_line(color = "#acc09d", linewidth = 0.1),
        panel.border = element_rect(color = "#377a4e",linewidth = 0.5),
        plot.background = element_rect(fill = "#fff4da", color = NA),
        panel.background = element_rect(fill = "#fff4da",color = NA))

#Correlation tests
cor.test(district_all$pizza_density, district_all$total_crime_density, method = "pearson")
cor.test(district_all$pizza_density, district_all$felony_density, method = "pearson")                                                                                              
cor.test(district_all$pizza_density, district_all$misdem_density, method = "pearson")
cor.test(district_all$pizza_density, district_all$violat_density,method = "pearson")

#Simple linear regression
model <- lm(district_all$total_crime_density ~ district_all$pizza_density)
summary(model)

#Population - possible confounding factor---------------------------------------
#Because my results are showing that with higher pizza shop density, there's a higher crime density in all neighborhoods
#So we are going to test whether if population a underlying confounding factor
  #Data used here is from the United States Census Bureau: https://data.census.gov/

library(tidycensus) #Census API

#Getting population data
#American Community Survey - 5 years - 2024
census_api_key("your_own_api_key")

variablelist <- load_variables(2024, "acs5", cache = TRUE)

population <- c(Population = "B01003_001")

population <- get_acs(geography = "tract",
                      variables = population,
                      output = "wide",
                      year = 2024,
                      state = "NY",
                      county = c("Bronx", "Kings", "New York", "Queens", "Richmond"))

ls(population)
str(population)

#Removing unnecessary variables and null values
population <- population %>%
  select(-PopulationM) %>%
  na.omit()

#Connecting census tracts to community districts
#The population data from ACS uses census tracts, instead of community district
#I will use the 2020 Census Tracts to 2020 NTAs and CDTAs Equivalency dataset to connect them: https://data.cityofnewyork.us/City-Government/2020-Census-Tracts-to-2020-NTAs-and-CDTAs-Equivale/hm78-6dwm/about_data
tract_district <- read.csv("Census_Tracts_To_Community_Districts.csv")

head(tract_district)
str(tract_district)

#Converting GEOID to "character" (was identified as "numeric")
tract_district$GEOID <- as.character(tract_district$GEOID)

str(tract_district)

#Filtering out unnecessary variables
table(tract_district$CDTAType)

tract_district <- tract_district %>%
  filter(CDTAType == "CD") %>%
  select(GEOID, CDTACode, CDTAName)

#Joining the datasets together
population_district <- population %>%
  left_join(tract_district, by = "GEOID")

head(population_district)
str(population_district)

district_population <- population_district %>%
  filter(!is.na(CDTACode)) %>%
  group_by(CDTACode, CDTAName) %>%
  summarise(population = sum(PopulationE, na.rm = TRUE))

head(district_population)

#Converting to Borough-District Codes
library(stringr) #Text Extraction

boro <- c("MN" = 100, "BK" = 300, "BX" = 200, "QN" = 400, "SI" = 500)
prefix <- str_extract(district_population$CDTACode, "^[A-Z]+")

district <- as.numeric(str_extract(district_population$CDTACode, "\\d+$"))
district_population$boro_cd <- boro[prefix] + district
district_population <- ungroup(district_population)

district_all <- district_all %>%
  left_join(district_population %>% 
              select(boro_cd, population),
            by = "boro_cd")

nrow(district_all)
sum(is.na(district_all$population))

#Rates per 100000 residents
district_all$pizza_rate <- district_all$pizza_count / district_all$population * 100000
district_all$crime_rate <- district_all$total_crime / district_all$population * 100000

#Analysis-----------------------------------------------------------------------
#Correlation test
cor.test(district_all$pizza_rate, district_all$crime_rate)

#Simple linear regression
model_population <- lm(crime_rate ~ pizza_rate, data = district_all)
summary(model_population)

#Visualization------------------------------------------------------------------
#Correlation matrix
library(tidyr)
library(tibble)

cor_all <- district_all[, c("pizza_density","total_crime_density",
                            "felony_density","misdem_density","violat_density")]

cor_all <- st_drop_geometry(cor_all)

cor_matrix <- cor(cor_all, use = "complete.obs")
print(cor_matrix)

long_matrix <- cor_matrix %>%
  as.data.frame() %>%
  rownames_to_column("Var1") %>%
  pivot_longer(cols = -Var1,
               names_to = "Var2",
               values_to = "Correlation")

new_names <- c("violat_density" = "Violation",
               "total_crime_density" = "Total Crime",
               "pizza_density" = "Pizza",
               "misdem_density" = "Misdemeanor",
               "felony_density" = "Felony")
long_matrix$Var1 <- factor(long_matrix$Var1,levels = names(new_names),labels = new_names)
long_matrix$Var2 <- factor(long_matrix$Var2,levels = names(new_names),labels = new_names)

long_matrix <- long_matrix %>%
  filter(as.numeric(Var1) <= as.numeric(Var2))

library(showtext)
font_add_google("Roboto Slab", "Roboto Slab")
showtext_auto()

ggplot(long_matrix, 
       aes(x = Var1, y = Var2, fill = Correlation)) +
  geom_tile(color = "#fff4da") +
  scale_fill_gradient(low = "#ae2324", high = "#377a4e",
                       limits = c(0, 1)) +
  geom_text(aes(label = round(Correlation, 2)), size = 5, family = "Roboto Slab", color = "#fff4da") +
  labs(title = "How Are the Variables Related?",
       x = NULL, y = NULL) +
  theme_minimal() +
  theme(
    text = element_text(family = "Roboto Slab", color = "#377a4e"),
    plot.title = element_text(size = 18,face = "bold", hjust = 0.5, margin = margin(b = 5)),
    axis.text.x = element_text(family = "Roboto Slab", size = 12, angle = 45,hjust = 1,color = "#377a4e"),
    axis.text.y = element_text(family = "Roboto Slab", size = 12, color = "#377a4e"),
    panel.grid = element_blank(),
    panel.border = element_rect(color = "#377a4e",linewidth = 0.5),
    plot.background = element_rect(fill = "#fff4da", color = NA),
    panel.background = element_rect(fill = "#fff4da",color = NA),
    legend.title = element_text(face = "bold", size = 12),
    legend.text = element_text(size = 10))

