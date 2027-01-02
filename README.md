# Tennessee Retail Sales Data
Creates long time-series panel data frames from Tennessee Department of Revenue retail sales data.

## Background and Data Sources
The [Tennessee Department of Revenue](https://www.tn.gov/revenue.html) "TNDOR" provides [data on retail sales](https://www.tn.gov/revenue/tax-resources/tax-collections-information/retail-sales.html).  The data is distributed in Excel spreadsheets via quarterly releases.  Data are available from 1999 to the most recent quarterly release.  At the time this repository was created, the most recent data released covers 2Q2026.

Retail sales for the following types of retail establishments are included in the TNDOR data: 
1. Building Materials 
2. General Merchandise 
3. Food Stores
4. Autos Boats, & Aircraft dealers
5. Service Stations
6. Apparel & Accessories 
7. Furniture & Home Decor
8. Eating & Drinking 
9. Other Retail
Total retail sales are also reported.  Spreadsheets contain monthly data and year-to-date data.  Data is reported for all counties with a statewide total provided.

## Scripts, Outputs, & Variables
The script create_retail_sales_df.R  produces two output files - tn_revenue.csv & tn_revenue_eoy_ytd.csv.  The former contains monthly data.  The last is comprised of end-of-year observations and the most recent year-to-date data. The output is structured as follows:     
<ins>Variables</ins>
1. county - The statewide total is stored as "Statewide"
2. date - presented in yyyy-mm-dd format in tn_revenue_eoy_ytd.csv and yyyy format in tn_revenue.csv.  
3. measure - contains the sales from the following groups:  
    a. total.  
    b. building_materials. 
    c. general_merchandise.  
    d. food_stores. 
    e. autos_boats_aircraft. 
    f. service_stations.      
    g. apparel_accessories.  
    h. furniture_home_decor.  
    i. eating_drinking.       
    j. other_retail. 
4. value - reported in nominal dollars   

