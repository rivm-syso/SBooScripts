# If you do not want to use the standard function to initialize SBoo, you can use the commented-out code below: 

# devtools::load_all("../SBoo/")
# 
# SBooDataLocation = "data"
# 
# SB <- sboo::SBcore$new(SBooDataLocation, SuBmode = "substance_data_nano.json", debugR = T)
# 
# SB$UpdateKaas()

initWorld <- function(substance   = "default substance",
                      SBooDataLocation = "data",
                      overwriteJson = FALSE) {
  
  source("baseScripts/csv_to_json.R")
  
  message("Initializing World for ", substance)
  
  # Read substances table
  substances <- read.csv(file.path(SBooDataLocation, "Substances.csv"))
  
  # Check presence of substance in substances table
  if (!substance %in% substances$Substance) {
    stop(paste("Substance", substance, "not in Substances.csv"))
  }
  
  # Retrieve chemclass
  chem_class <- substances |>
    dplyr::filter(Substance == substance) |>
    dplyr::pull(ChemClass)
  
  # Set type (particle or molecule)
  type <- if (chem_class == "particle") {
    "particle"
  } else {
    "molecule"
  }
  
  # Set shape if shape is not present in substances.csv
  
  # Select a set of default values based on chemclass
  if(chem_class == "particle"){
    defaults <- jsonlite::read_json(paste0(SBooDataLocation, "/default_values/defaults_particles.json"))
  } else if(chem_class == "metal"){
    defaults <- jsonlite::read_json(paste0(SBooDataLocation, "/default_values/defaults_metal.json"))
  } else {
    defaults <- jsonlite::read_json(paste0(SBooDataLocation, "/default_values/defaults_molecular.json"))
  }
  
  #Filename for JSON
  json_file_name <- paste0("substance_data_", substance, ".json")
  json_folder    <- file.path(SBooDataLocation, "custom_jsons")
  json_file_path <- file.path(json_folder, json_file_name)

  # Create folder if it does not exist
  if (!dir.exists(json_folder)) {
    dir.create(json_folder, recursive = TRUE)
  }
  
  # Check if JSON exists for substance
   if (file.exists(json_file_path) & overwriteJson == FALSE) {
     message("JSON for ", substance, " already exists: ", json_file_path)
   } else {
    message("JSON for ", substance, " does not exist, generating...")
    csv_to_json(
      substance      = substance,
      data_path      = SBooDataLocation,
      type           = type, 
      default_list   = defaults
      )
    message("JSON generated: ", json_file_path)
  }
  
  devtools::load_all("../SBoo/")
  
  World <- sboo::SBcore$new(SBooDataLocation, SuBmode = paste0("custom_jsons/",json_file_name), debugR = F)
  
  AllF <- ls("package:sboo") %>% sapply(FUN = get)
  
  World$UpdateKaas()
  return(World)
}

