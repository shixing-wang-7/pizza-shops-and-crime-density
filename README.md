# Pizza Shop & Crime in NYC

**Exploring the relationship between pizza shop density and crime density across NYC.**

---

### Introduction

Journalist and activist Jane Jacobs proposed a very interesting concept called “Eyes on the Street” in her book The Death and Life of Great American Cities in 1961. The idea suggests that normal people who are present in a public space every day create natural surveillance, as they observe and engage with their surroundings, which would help to create safer and more active neighborhoods. 
Building on this idea, this research explores whether this theory still applies to the world today. As an iconic part of NYC culture, pizza shops serve as the focus of this study, where we explore whether there is a relationship between pizza shop density and crime density across NYC neighborhoods.

H0 = There is no relationship between pizza shop density and crime density across NYC neighborhoods.

H1 = There is a positive or negative relationship between pizza shop density and crime density across NYC neighborhoods.

---

### Methodology

**Data Sources**

Data used in this research are from NYC Open Data and the U.S. Census Bureau, including NYPD Complaint Data Current (Year To Date) for crime records, DOHMH New York City Restaurant Inspection Results for pizza shop locations, Community Districts for geographic boundaries, and the American Community Survey (ACS) for population estimates.

**Study Area & Time Range**

•	71 NYC geographic areas (59 Community Districts and 12 Joint Interest Areas)

•	October 1, 2021 - September 30, 2026

**Data Cleaning & Preparation**

The datasets were first cleaned and filtered, leaving only the relevant crime records and pizza shop locations. We then converted each geographic coordinate (longitudes & latitudes) into data points and matched them to the NYC Community District boundaries. By doing so, we were able to analyze the data using a consistent unit. Crime records were categorized by offense level as well (felony, misdemeanor, violation). We then calculated pizza shop density and crime density per km2 of each community district.

**Statistical Analysis**

Scatterplots were used to visualize the relationship between pizza shop density and crime density first. After that, we conducted a series of correlation tests using Pearson’s method for total crime density and all three offense levels to check the strength and direction of the relationship. And a simple linear regression to understand how pizza shop density and crime density are associated. 

---

### Analysis & Findings

**Scatterplot**

The plot suggests a positive linear relationship. The overall distribution is relatively wide, with some areas slightly more clustered than the others, which indicates that some areas have high pizza shop density and high crime density, and some areas have high pizza shop density but low crime density (see maps for more details).

**Correlation Tests (Pearson’s Method)**

Between pizza shop density and total crime incident density, r = 0.417 and p-value = 0.0003, which suggests a moderate positive correlation between the two, and the relationship is statistically significant. 

The three crime categories (felony, misdemeanor, violation) all showed similar patterns. Between pizza shop density and felony density, r = 0.407 and p-value = 0.0004. Between pizza shop density and misdemeanor density, r = 0.422 and p-value = 0.0003. Between pizza shop density and violation density, r = 0.376 and p-value = 0.0012. All three showed positive and statistically significant correlations. 

**Simple Linear Regression**

The regression model is statistically significant with a p-value = 0.0003 and has a positive coefficient of 83.38, which means that for every additional pizza shop per squared kilometer, the crime density increases by approximately 83.38 incidents per squared kilometer. The t-value for pizza shop density is 3.808, which also suggests a positive and statistically significant relationship. The R² value of 0.1737 suggests that there’s a 17.37% variation in crime density. 

---

### Additional Analysis - Confounding Variable

Jane Jacobs’ theory suggests a negative relationship between pizza shop density and crime density. However, our findings suggest a positive relationship instead. Therefore, we think population density may be a potential confounding variable. A correlation test and simple linear regression were conducted again here.

**Correlation Test (Pearson’s Method)**

By using the adjusted population rates (per 100,000 residents), the correlation between pizza shop density and crime density was r = 0.635 and p-value < 0.001, which suggests a strong positive correlation between the two, and the relationship is statistically significant.

**Simple Linear Regression**

The regression model is statistically significant with a p-value < 0.001 and has a positive coefficient of 136.33, this means that for every additional pizza shop per 100,000 residents, the crime density increases by approximately 136.33. The t-value for pizza shop density is 6.206, which also suggests a positive and statistically significant relationship. The R² value of 0.4032 suggests that the model explains a 40.32 % of the variation in crime density.

---

### Conclusion & Limitations

**Conclusion**

The results of this research showed a positive and statistically significant relationship between pizza shop density and crime density across NYC neighborhoods. Therefore, we reject our null hypothesis. However, this is the opposite of our initial expectation based on the Eyes on the Street theory. Even after we included population as the confounding variable, we were still able to find a positive and significant relationship. This does not necessarily prove the theory wrong, as there may be other factors that could influence crime patterns.

**Limitations**

• Other confounding factors: socioeconomic conditions, commercial activities, traffic, etc. could all influence crime patterns.

• Street activities: pizza shop density does not provide us with information regarding pedestrian traffic, business hours, or customer volume.

• Policing intensity: differences in police presence may affect recorded crime levels.




