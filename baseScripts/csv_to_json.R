library(dplyr)
library(jsonlite)

na_or_value <- function(x) {
  if (is.na(x)) NULL else x
}

particulate_substance_to_json <- function(data, 
                                          default_list = list(),
                                          bact_test_value = 40000 
                                           ) {
  bact_test_value = as.numeric(bact_test_value)
  
  substance_row <- data |>
    dplyr::filter(is.na(VarName)) |>
    dplyr::slice(1)
  
  # alpha rows
  alpha_rows <- data |>
    dplyr::filter(VarName == "alpha") |>
    select(VarName, Waarde, SubCompart, Species)
  
  alpha_list <- setNames(
    lapply(seq_len(nrow(alpha_rows)), function(i) {
      list(
        SubCompart = alpha_rows$SubCompart[i],
        Species    = alpha_rows$Species[i],
        alpha       = alpha_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(alpha_rows)))
  )
  
  # kdeag rows
  kdeag_rows <- data |>
    dplyr::filter(VarName == "kdeag") |>
    select(VarName, Waarde, SubCompart, Species)
  
  kdeag_list <- setNames(
    lapply(seq_len(nrow(kdeag_rows)), function(i) {
      list(
        SubCompart = kdeag_rows$SubCompart[i],
        Species    = kdeag_rows$Species[i],
        kdeag       = kdeag_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(kdeag_rows)))
  )
  
  # kdis rows
  kdis_rows <- data |>
    dplyr::filter(VarName == "kdis") |>
    select(VarName, Waarde, SubCompart, Species)
  
  kdis_list <- setNames(
    lapply(seq_len(nrow(kdis_rows)), function(i) {
      list(
        SubCompart = kdis_rows$SubCompart[i],
        Species    = kdis_rows$Species[i],
        kdis       = kdis_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(kdis_rows)))
  )
  
  # kfrag rows
  kfrag_rows <- data |>
    dplyr::filter(VarName == "kfrag") |>
    select(VarName, Waarde, SubCompart, Species)
  
  kfrag_list <- setNames(
    lapply(seq_len(nrow(kfrag_rows)), function(i) {
      list(
        SubCompart = kfrag_rows$SubCompart[i],
        Species    = kfrag_rows$Species[i],
        kfrag       = kfrag_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(kfrag_rows)))
  )
  
  # kdeg rows
  kdeg_rows <- data |>
    dplyr::filter(VarName == "kdeg")
  
  if (all(is.na(kdeg_rows$SubCompart))) {
    kdeg_list <- setNames(
      lapply(seq_len(nrow(kdeg_rows)), function(i) {
        list(
          Compartment = kdeg_rows$Compartment[i],
          kdeg        = kdeg_rows$Waarde[i]
        )
      }),
      as.character(seq_len(nrow(kdeg_rows)))
    )
  } else {
    kdeg_list <- setNames(
      lapply(seq_len(nrow(kdeg_rows)), function(i) {
        list(
          SubCompart = kdeg_rows$SubCompart[i],
          Species    = kdeg_rows$Species[i],
          kdeg        = kdeg_rows$Waarde[i]
        )
      }),
      as.character(seq_len(nrow(kdeg_rows)))
    )
  }
  
  # EF rows
  EF_rows <- data |>
    dplyr::filter(VarName == "EF")
  
  EF_list <- setNames(
    lapply(seq_len(nrow(EF_rows)), function(i) {
      list(
        Compartment = EF_rows$Compartment[i],
        EF          = EF_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(EF_rows)))
  )
  
  # Replace all NULL values with NA_real_
  default_list <- lapply(default_list, function(x) {
    if (is.null(x)) NA_real_ else x
  })
  
  default_variables <- names(default_list)
  
  # Set default values for relevant variables
  for (var in default_variables) {
    if (!var %in% colnames(substance_row) || 
        all(is.na(substance_row[[var]]))) {
      
      substance_row[[var]] <- default_list[[var]]
    }
  }
  
  # 3. Build substance list
  substance_list <- list(
    name       = substance_row$Substance,
    SBmode     = "Particulate",
    ChemClass  = substance_row$ChemClass,
    pKa        = substance_row$pKa,
    MW         = substance_row$MW,
    Tm         = substance_row$Tm,
    Pvap25     = substance_row$Pvap25,
    Sol25      = substance_row$Sol25,
    Kaw25      = substance_row$Kaw25,
    Kow        = substance_row$Kow,
    Ksw        = substance_row$Ksw,
    Kp.col     = substance_row$Kp.col,
    Kp.susp    = substance_row$Kp.susp,
    Kp.sed     = substance_row$Kp.sed,
    Kp.soil    = substance_row$Kp.soil,
    #RadS       = substance_row$RadS,
    RhoS       = substance_row$RhoS,
    `hamakerSP.w` = substance_row$hamakerSP.w,
    Koc        = substance_row$Koc,
    KocAlt     = substance_row$KocAlt,
    MinSettVel = substance_row$MinSettVel,
    DegApproach= substance_row$DegApproach,
    Kssdr      = substance_row$Kssdr,
    Shortest_side = substance_row$Shortest_side,
    Intermediate_side = substance_row$Intermediate_side,
    Longest_side = substance_row$Longest_side,
    Shape      = substance_row$Shape,
    VelInput   = substance_row$VelInput,
    alpha      = alpha_list,
    kdeag      = kdeag_list,
    kdis       = kdis_list,
    kfrag      = kfrag_list,
    kdeg       = kdeg_list,
    EF         = EF_list
  )
  
  out <- list(
    CONST     = list(BACTtest = bact_test_value),
    Substance = substance_list
  )
  
  jsonlite::toJSON(out, auto_unbox = TRUE, pretty = TRUE, na = "null")
}

molecular_substance_to_json <- function(data,
                                        default_list = list(),
                                        bact_test_value = 40000
                                        ) {
  bact_test_value <- as.numeric(bact_test_value)
  
  # 1. Basisrij voor de stof
  substance_row <- data |>
    dplyr::filter(is.na(VarName)) |>
    dplyr::slice(1)
  
  # 2. kdeg-rijen
  kdeg_rows <- data |>
    dplyr::filter(VarName == "kdeg")
  
  # Zorg dat Waarde numeric is (anders krijg je strings in JSON)
  kdeg_rows$Waarde <- as.numeric(kdeg_rows$Waarde)
  
  # Forceer korte wetenschappelijke notatie (e-7 i.p.v. e-07) via format()
  kdeg_numeric <- kdeg_rows$Waarde
  # format geeft een character, dus weer naar numeric:
  kdeg_numeric_short <- as.numeric(format(kdeg_numeric, scientific = TRUE))
  
  # vul die terug in
  kdeg_rows$Waarde <- kdeg_numeric_short
  
  # 3. Bouw kdeg_list exact zoals in je werkende JSON
  kdeg_list <- setNames(
    lapply(seq_len(nrow(kdeg_rows)), function(i) {
      list(
        Compartment = kdeg_rows$Compartment[i],
        kdeg        = kdeg_rows$Waarde[i]
      )
    }),
    as.character(seq_len(nrow(kdeg_rows)))
  )
  
  # Replace all NULL values with NA_real_
  default_list <- lapply(default_list, function(x) {
    if (is.null(x)) NA_real_ else x
  })
  
  default_variables <- names(default_list)
  
  # Set default values for relevant variables
  for (var in default_variables) {
    if (!var %in% colnames(substance_row) || 
        all(is.na(substance_row[[var]]))) {
      
      substance_row[[var]] <- default_list[[var]]
    }
  }
  
  # 4. Bouw Substance-lijst: zelfde velden als in je werkende JSON
  substance_list <- list(
    name       = substance_row$Substance,
    SBmode     = "Molecular",
    ChemClass  = substance_row$ChemClass,
    pKa        = substance_row$pKa,
    MW         = substance_row$MW,
    Tm         = substance_row$Tm,
    Pvap25     = substance_row$Pvap25,
    Sol25      = substance_row$Sol25,
    Kaw25      = substance_row$Kaw25,
    Kow        = substance_row$Kow,
    Ksw        = substance_row$Ksw,
    Kp.col     = substance_row$Kp.col,
    Kp.susp    = substance_row$Kp.susp,
    Kp.sed     = substance_row$Kp.sed,
    Kp.soil    = substance_row$Kp.soil,
    RadS       = substance_row$RadS,
    RhoS       = substance_row$RhoS,
    `hamakerSP.w` = substance_row$hamakerSP.w,
    Koc        = substance_row$Koc,
    KocAlt     = substance_row$KocAlt,
    kdis       = substance_row$kdis,
    Kssdr      = substance_row$Kssdr,
    DragMethod = substance_row$DragMethod,
    Test       = substance_row$Test,
    Regional_and_Continental_deepocean = substance_row$Regional_and_Continental_deepocean,
    Remove_global = substance_row$Remove_global,
    kdeg       = kdeg_list
  )
  
  out <- list(
    CONST     = list(BACTtest = bact_test_value),
    Substance = substance_list
  )
  
  jsonlite::toJSON(out, auto_unbox = TRUE, pretty = TRUE, na = "null")
}

csv_to_json <- function(
    substance_name  = "default substance",
    data_path       = "data",
    type            = "molecule", # Options are: molecule, particle or microplastic
    default_list    = list()
) {
  substance_csvs <- grep("Substance.*\\.csv$", list.files(data_path), value = TRUE)
  
  data <- data.frame()
  
  for (file in substance_csvs) {
    substance_data <- read.csv(file.path(data_path, file)) |>
      filter(Substance == substance_name)
    
    data <- bind_rows(data, substance_data)
  }
  
  if (nrow(data) == 0) {
    stop("No data found for substance_name = ", substance_name)
  }

  bact_test_value = read.csv(file.path(data_path, "CONSTANTS.csv")) |>
    filter(VarName == "BACTtest") |>
    pull(Waarde)
  
  # Make json string  
  if(type == "molecule"){
    json_str <- molecular_substance_to_json(data, default_list)
  } else if(type == "particle"){
    json_str <- particulate_substance_to_json(data, default_list)
  } 
  # else if(type == "microplastic"){
  #   json_str <- nanoparticle_substance_to_json(data, bact_test_value = bact_test_value)
  # }
  # 
  # map voor output
  out_dir <- file.path(data_path, "custom_jsons")
  
  if (!dir.exists(out_dir)) {
    dir.create(out_dir, recursive = TRUE)
  }

  file_out  <- file.path(out_dir, paste0("substance_data_", substance_name, ".json"))
  
  writeLines(json_str, file_out)
  
  invisible(json_str)
}

# # Aanroep:
# csv_to_json(substance_name  = "microplastic", 
#             data_path = "data", 
#             type = "particle" ) 
