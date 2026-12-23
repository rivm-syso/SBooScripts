library(dplyr)
library(jsonlite)

na_or_value <- function(x) {
  if (is.na(x)) NULL else x
}

make_subcompart_list <- function(rows, value_name) {
  setNames(
    lapply(seq_len(nrow(rows)), function(i) {
      out <- list(
        SubCompart = rows$SubCompart[i],
        Species    = rows$Species[i]
      )
      out[[value_name]] <- rows$Waarde[i]
      out
    }),
    as.character(seq_len(nrow(rows)))
  )
}

make_compart_list <- function(rows, value_name) {
  setNames(
    lapply(seq_len(nrow(rows)), function(i) {
      out <- list(
        Compartment = rows$Compartment[i]
      )
      out[[value_name]] <- rows$Waarde[i]
      out
    }),
    as.character(seq_len(nrow(rows)))
  )
}

list_value_from_default <- function(default_list_entry, value_name) {
  df <- do.call(rbind, lapply(default_list_entry, as.data.frame))
  unique(df[[value_name]])
}

particulate_substance_to_json <- function(
    data,
    default_list = list(),
    bact_test_value = 40000
) {
  bact_test_value <- as.numeric(bact_test_value)

  substance_row <- data |>
    dplyr::filter(is.na(VarName)) |>
    dplyr::slice(1)
  
  alpha_rows <- data |>
    dplyr::filter(VarName == "alpha") |>
    dplyr::select(VarName, Waarde, SubCompart, Species)
  alpha_list <- make_subcompart_list(alpha_rows, "alpha")
  
  kdeag_rows <- data |>
    dplyr::filter(VarName == "kdeag") |>
    dplyr::select(VarName, Waarde, SubCompart, Species)
  kdeag_list <- make_subcompart_list(kdeag_rows, "kdeag")
  
  kdis_rows <- data |>
    dplyr::filter(VarName == "kdis") |>
    dplyr::select(VarName, Waarde, SubCompart, Species)
  kdis_list <- make_subcompart_list(kdis_rows, "kdis")
  
  kfrag_rows <- data |>
    dplyr::filter(VarName == "kfrag") |>
    dplyr::select(VarName, Waarde, SubCompart, Species)
  kfrag_list <- make_subcompart_list(kfrag_rows, "kfrag")
  
  kdeg_rows <- data |>
    dplyr::filter(VarName == "kdeg")
  
  if (all(is.na(kdeg_rows$SubCompart))) {
    kdeg_list <- make_compart_list(kdeg_rows, "kdeg")
  } else {
    kdeg_rows_sc <- kdeg_rows |>
      dplyr::select(VarName, Waarde, SubCompart, Species)
    kdeg_list <- make_subcompart_list(kdeg_rows_sc, "kdeg")
  }
  
  EF_rows <- data |>
    dplyr::filter(VarName == "EF")
  EF_list <- make_compart_list(EF_rows, "EF")
  
  default_list <- lapply(default_list, function(x) {
    if (is.null(x)) NA_real_ else x
  })
  
  default_variables <- names(default_list)

  for (var in default_variables) {
    in_substance <- var %in% colnames(substance_row)
    substance_has_value <- in_substance && !all(is.na(substance_row[[var]]))
    
    in_data <- var %in% data$VarName
    data_rows <- dplyr::filter(data, VarName == var)
    data_has_value <- in_data && nrow(data_rows) > 0 && !all(is.na(data_rows$Waarde))
    
    message_var <- NULL
    
    if (!substance_has_value && !data_has_value) {
      if (!inherits(default_list[[var]], "list")) {
        substance_row[[var]] <- default_list[[var]]
        message_var <- default_list[[var]]
      } else {
        if (var == "kdis") {
          kdis_list   <- default_list[[var]]
          message_var <- list_value_from_default(kdis_list, "kdis")
        } else if (var == "kdeg") {
          kdeg_list   <- default_list[[var]]
          message_var <- list_value_from_default(kdeg_list, "kdeg")
        } else if (var == "kdeag") {
          kdeag_list  <- default_list[[var]]
          message_var <- list_value_from_default(kdeag_list, "kdeag")
        } else if (var == "Kssdr") {
          Kssdr_list  <- default_list[[var]]
          message_var <- list_value_from_default(Kssdr_list, "Kssdr")
        } else if (var == "kfrag") {
          kfrag_list  <- default_list[[var]]
          message_var <- list_value_from_default(kfrag_list, "kfrag")
        } else if (var == "EF") {
          EF_list     <- default_list[[var]]
          message_var <- list_value_from_default(EF_list, "EF")
        } else if (var == "alpha") {
          alpha_list  <- default_list[[var]]
          message_var <- list_value_from_default(alpha_list, "alpha")
        }
      }
      
    } else if (!substance_has_value && data_has_value) {
      if (!inherits(default_list[[var]], "list")) {
        substance_row[[var]] <- data_rows$Waarde[1]
        message_var <- data_rows$Waarde[1]
      }
    }
    
    if (!is.null(message_var)) {
      message(
        paste0(
          "initWorld: For ",
          substance_row$Substance,
          " ",
          var,
          " is missing, to continue setting ",
          var,
          " to ",
          as.character(message_var)
        )
      )
    }
  }

  
  substance_list <- list(
    name              = substance_row$Substance,
    SBmode            = "Particulate",
    ChemClass         = substance_row$ChemClass,
    pKa               = substance_row$pKa,
    MW                = substance_row$MW,
    Tm                = substance_row$Tm,
    Pvap25            = substance_row$Pvap25,
    Sol25             = substance_row$Sol25,
    Kaw25             = substance_row$Kaw25,
    Kow               = substance_row$Kow,
    Ksw               = substance_row$Ksw,
    Kp.col            = substance_row$Kp.col,
    Kp.susp           = substance_row$Kp.susp,
    Kp.sed            = substance_row$Kp.sed,
    Kp.soil           = substance_row$Kp.soil,
    RhoS              = substance_row$RhoS,
    `hamakerSP.w`     = substance_row$hamakerSP.w,
    Koc               = substance_row$Koc,
    KocAlt            = substance_row$KocAlt,
    MinSettVel        = substance_row$MinSettVel,
    DegApproach       = substance_row$DegApproach,
    Kssdr             = substance_row$Kssdr,
    Shortest_side     = format(substance_row$Shortest_side, scientific = TRUE),
    Intermediate_side = substance_row$Intermediate_side,
    Longest_side      = substance_row$Longest_side,
    Shape             = substance_row$Shape,
    VelInput          = substance_row$VelInput,
    alpha             = alpha_list,
    kdeag             = kdeag_list,
    kdis              = kdis_list,
    kfrag             = kfrag_list,
    kdeg              = kdeg_list,
    EF                = EF_list
  )
  
  out <- list(
    CONST     = list(BACTtest = bact_test_value),
    Substance = substance_list
  )
  
  out$Substance$Shortest_side <- as.numeric(out$Substance$Shortest_side)
  
  jsonlite::toJSON(
    out,
    auto_unbox = TRUE,
    pretty     = TRUE,
    na         = "null",
    digits     = NA
  )
}

molecular_substance_to_json <- function(
    data,
    default_list = list(),
    bact_test_value = 40000
) {
  bact_test_value <- as.numeric(bact_test_value)
  
  substance_row <- data |>
    dplyr::filter(is.na(VarName)) |>
    dplyr::slice(1)
  
  kdeg_rows <- data |>
    dplyr::filter(VarName == "kdeg")
  
  kdeg_rows$Waarde <- as.numeric(kdeg_rows$Waarde)
  
  kdeg_numeric       <- kdeg_rows$Waarde
  kdeg_numeric_short <- as.numeric(format(kdeg_numeric, scientific = TRUE))
  kdeg_rows$Waarde   <- kdeg_numeric_short
  
  kdeg_list <- make_compart_list(kdeg_rows, "kdeg")
  
  default_list <- lapply(default_list, function(x) {
    if (is.null(x)) NA_real_ else x
  })
  
  default_variables <- names(default_list)
  
  for (var in default_variables) {
    if (!var %in% colnames(substance_row) ||
        all(is.na(substance_row[[var]]))) {
      substance_row[[var]] <- default_list[[var]]
    }
  }
  
  substance_list <- list(
    name                               = substance_row$Substance,
    SBmode                             = "Molecular",
    ChemClass                          = substance_row$ChemClass,
    pKa                                = substance_row$pKa,
    MW                                 = substance_row$MW,
    Tm                                 = substance_row$Tm,
    Pvap25                             = substance_row$Pvap25,
    Sol25                              = substance_row$Sol25,
    Kaw25                              = substance_row$Kaw25,
    Kow                                = substance_row$Kow,
    Ksw                                = substance_row$Ksw,
    Kp.col                             = substance_row$Kp.col,
    Kp.susp                            = substance_row$Kp.susp,
    Kp.sed                             = substance_row$Kp.sed,
    Kp.soil                            = substance_row$Kp.soil,
    RadS                               = substance_row$RadS,
    RhoS                               = substance_row$RhoS,
    `hamakerSP.w`                      = substance_row$hamakerSP.w,
    Koc                                = substance_row$Koc,
    KocAlt                             = substance_row$KocAlt,
    kdis                               = substance_row$kdis,
    Kssdr                              = substance_row$Kssdr,
    DragMethod                         = substance_row$DragMethod,
    Test                               = substance_row$Test,
    Regional_and_Continental_deepocean = substance_row$Regional_and_Continental_deepocean,
    Remove_global                      = substance_row$Remove_global,
    kdeg                               = kdeg_list
  )
  
  out <- list(
    CONST     = list(BACTtest = bact_test_value),
    Substance = substance_list
  )
  
  jsonlite::toJSON(out, auto_unbox = TRUE, pretty = TRUE, na = "null")
}

csv_to_json <- function(
    substance_name = "default substance",
    data_path      = "data",
    type           = "molecule",
    default_list   = list()
) {
  substance_csvs <- grep("Substance.*\\.csv$", list.files(data_path), value = TRUE)
  
  data <- data.frame()
  
  for (file in substance_csvs) {
    substance_data <- read.csv(file.path(data_path, file)) |>
      dplyr::filter(Substance == substance_name)
    
    data <- dplyr::bind_rows(data, substance_data)
  }
  
  if (nrow(data) == 0) {
    stop("No data found for substance_name = ", substance_name)
  }
  
  bact_test_value <- read.csv(file.path(data_path, "CONSTANTS.csv")) |>
    dplyr::filter(VarName == "BACTtest") |>
    dplyr::pull(Waarde)
  
  if (type == "molecule") {
    json_str <- molecular_substance_to_json(data, default_list, bact_test_value)
  } else if (type == "particle") {
    json_str <- particulate_substance_to_json(data, default_list, bact_test_value)
  }
  
  out_dir <- file.path(data_path, "custom_jsons")
  
  if (!dir.exists(out_dir)) {
    dir.create(out_dir, recursive = TRUE)
  }
  
  file_out <- file.path(out_dir, paste0("substance_data_", substance_name, ".json"))
  
  writeLines(json_str, file_out)
  
  invisible(json_str)
}