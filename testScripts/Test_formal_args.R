# Test - the new branch to test
setwd("/rivm/n/hidsa/Documents/GitHub/SimpleBox/SBooScripts")

source("baseScripts/initWorldNew.R")

World <- initWorld(substance = "nAg_10nm")

source("baseScripts/formal_args.R")

list_vars_test <- list_input_variables(World, aspackage = TRUE)

# Main - the current main branch
setwd("SimpleBox/SBmain/SBooScripts")

substance = "nAg_10nm"

source("baseScripts/initWorld.R")

list_vars_main <- list_input_variables(World, aspackage = FALSE)

# Compare the variable values
input_comparison <- compare_values(fetched_var_list_test = list_vars_test$input_data$data, fetched_var_list_main = list_vars_main$input_data$data)

input_diff <- input_comparison$numeric_dataframes_comparison |>
  filter(is_diff == TRUE)

calculated_variable_comparison <- compare_values(fetched_var_list_test = list_vars_test$calculated_vars$data, fetched_var_list_main = list_vars_main$calculated_vars$data)






diff_df <- calculated_variable_comparison$numeric_dataframes_comparison |>
  filter(is_diff == TRUE)

diff_otherkair <- diff_df |>
  filter(varName == "OtherkAir")

diff_kdegdorc <- diff_df |>
  filter(varName == "KdegDorC")

diff_frac <- diff_df |>
  filter(varName == "FracROWatComp") 

diff_Volume <- diff_df |>
  filter(varName == "Volume") 

diff_area <- diff_df |>
  filter(varName == "Area") 

diff_temp <- diff_df |>
  filter(varName == "Tempfactor") 

diff_FRinw <- diff_df |>
  filter(varName == "FRinw") 

diff_riverdischarge <- diff_df |>
  filter(varName == "x_RiverDischarge") 

diff_x <- diff_df |>
  filter(startsWith(varName, "x"))

unique(diff_df$varName)

diff_kdegdorc <- calculated_variable_comparison$numeric_dataframes_comparison |>
  filter(varName == "KdegDorC")

diff_setvel <- diff_df |>
  filter(varName == "SettlingVelocity")

diff_setvel <- calculated_variable_comparison$numeric_dataframes_comparison |>
  filter(varName == "SettlingVelocity")


# Differences: 
# rhoMatrix: in the new version rhoMatrix is defined per compartment instead of per subcompartment >> not a problem
# OtherkAir: subcompart is in de nieuwe versie wel ingevuld, in de oude versie niet >> fixed
# FracROWatComp: mismatch in join, species is present for the new version but not the old version. values are the same. 
# Volume/Area: cloudwater does not have a volume/area in the new version. Doesn't seem to be a problem
# Tempfactor: in the new version Tempfactors are only calculated for relevant compartments and species instead of for all compartments
# FRinw: FRinw is not calculated for river at global scale, but also not needed
# x_ flows: are all slightly different, still to fix
# rad_species: in the new version rad_species is calculated for subcompart-scale combinations that don't exist
# rho_species: same problem as rad_species
# KdegDorC: in the old version of SB KdegDorC is calculated for compartment-scale combinations that don't exist
# SettlingVelocity: No different values, but in the new version settlingvelocity is calculated for water compartment-scale combinations that don't exist. 
