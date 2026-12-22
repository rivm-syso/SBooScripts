list_input_variables <- function(World = World, aspackage = TRUE){
  # Get list of functions
  functions <- list_functions()
  
  # Get formal args for each function
  arguments <- load_formal_args(functions)
    
  # Check for overlap between args and functions
  variable_type_list <- check_overlap(arguments, functions)
  
  # Fetch all data for the non-function variables and return in a list
  input_data <- fetch_data(variable_type_list$non_function_args, World)
  
  calculated_vars <- fetch_data(variable_type_list$function_args, World)
  
  return(list(input_data = input_data,
              calculated_vars = calculated_vars))
}

# Get list of functions
list_functions <- function(aspackage=TRUE){
  if(aspackage == TRUE){
      objs <- ls("package:sboo")
  } else {
    objs <- ls(envir = .GlobalEnv)
    objs <- objs[sapply(objs, function(x) is.function(get(x, envir = .GlobalEnv)))]
  }
  
  objs_filtered <- objs[
    grepl("^[A-Za-z]", objs) &            # starts with a letter
      !grepl("module", objs, ignore.case = TRUE) &  # does NOT contain 'module'
      !grepl("class",  objs, ignore.case = TRUE) &  # does NOT contain 'class'
      !grepl("\\.",  objs, ignore.case = TRUE) & 
      !grepl("solve",  objs, ignore.case = TRUE) & 
      !grepl("plot",  objs, ignore.case = TRUE) &
      !grepl("mass",  objs, ignore.case = TRUE) & 
      !grepl("make",  objs, ignore.case = TRUE) &
      !grepl("inv",  objs, ignore.case = TRUE) &
      !grepl("simplebox",  objs, ignore.case = TRUE) 
  ]
  
  excluded_functions <- c(
    "DiffKaas", "f_MutateHelper", "InstallSBoo", "ReactiveDAG",
    "SBcore", "subcompart_colors", "ReadRawData", "SBstates",
    "sym", "to_logical", "RowIdentifyers", "The3D", "Defs", 
    "ConstGrep", "getConst", "dframe2excel", "parent", "SubCompartName",
    "SpeciesName", "ScaleName", "SubcompartmentsMap", "ScalesMap", "SpeciesMap"
  )
  
  fun_names <- setdiff(objs_filtered, excluded_functions)
  
  return(fun_names)
}

# Get formal args for each function
load_formal_args <- function(fun_names) {
  args_list <- lapply(fun_names, function(fn) {
    f <- get(fn, envir = asNamespace("sboo"))
    formalArgs(f)
  })
  
  names(args_list) <- fun_names
  return(args_list)
}

# Check for overlap between args and functions
check_overlap <- function(args_list, funs) {
  # Alle argumentnamen in één vector
  all_args <- unique(unlist(args_list))
  
  # Remove the 3D and R6 objects
  excluded_args <- c("SubCompartName", "ScaleName", "SpeciesName",
                     "SubcompartmentsMap", "ScalesMap", "SpeciesMap",
                     "parent", "kaas")
  
  filtered_args <- setdiff(all_args, excluded_args)
  
  # welke argumentnamen zijn ook functienamen?
  overlapping <- intersect(filtered_args, funs)
  
  # welke argumentnamen zijn géén functienamen?
  non_function_args <- setdiff(filtered_args, funs)
  
  list(
    all_args          = all_args,
    function_args     = overlapping,
    non_function_args = non_function_args
  )
}

# Function to apply World$fetchData for each variable
fetch_data <- function(arguments, World){
  data_list   <- list()
  failed_vars <- character(0)
  
  for (arg in arguments) {
    res <- tryCatch(
      {
        World$fetchData(arg)
      },
      error = function(e) {
        failed_vars <<- c(failed_vars, arg)
        return(NULL)
      }
    )
    
    data_list[[arg]] <- res
  }
  
  # Print overzicht van mislukte variabelen
  if (length(failed_vars) > 0) {
    message("The following variables could not be fetched:\n  - ",
            paste(unique(failed_vars), collapse = "\n  - "))
  } else {
    message("All variables fetched successfully.")
  }
  
  invisible(list(
    data        = data_list,
    failed_vars = unique(failed_vars)
  ))
}

organize_values <- function(fetched_var_list){
  #fetched_var_list = fetched_var_list_main
  
  df_numeric <- data.frame()
  df_character <- data.frame()
  numeric_values <- data.frame()
  character_values <- data.frame()
  logical_values <- data.frame()
  
  var = names(fetched_var_list)[2]
  
  var = "OtherkAir"
  for(var in names(fetched_var_list)){
    #print(var)
    var_data <- fetched_var_list[[var]]
    var_type <- class(var_data)
    
    if ("data.frame" %in% var_type) {
      if(var == "OtherkAir" & !"OtherkAir" %in% colnames(var_data)){
        var_data <- var_data |>
          mutate(varName = var) |>                  
          pivot_longer(
            cols = all_of("k"),                     
            names_to = NULL,                        
            values_to = "value"
          ) |>
          select(-SubCompart)
      } else if (startsWith(var, "x_")) {
        var_data <- var_data |>
          mutate(varName = var) |>                  
          pivot_longer(
            cols = all_of("flow"),                     
            names_to = NULL,                        
            values_to = "value"                     
          )
      } else {
        var_data <- var_data |>
          mutate(varName = var) |>                  
          pivot_longer(
            cols = all_of(var),                     
            names_to = NULL,                        
            values_to = "value"                     
          )
      }
      
      if(class(var_data$value) == "character"){
        df_character <- bind_rows(df_character, var_data)
      } else if(class(var_data$value) == "numeric"){
        df_numeric <- bind_rows(df_numeric, var_data)
      }
      
    } else if(var_type == "numeric"){
      if (length(var_data) == 0) {
        var_data <- data.frame(varName = var,
                               value = NA_real_)
        
        numeric_values <- bind_rows(numeric_values, var_data)
      } else {
      var_data <- data.frame(varName = var,
                             value = var_data)
      
      numeric_values <- bind_rows(numeric_values, var_data)
      }

    } else if(var_type == "character"){
      var_data <- data.frame(varName = var,
                             value = var_data)
      
      character_values <- bind_rows(character_values, var_data)
    } else if(var_type == "logical"){
      var_data <- data.frame(varName = var,
                             value = var_data)
      
      logical_values <- bind_rows(logical_values, var_data)
    }
  }
  
  organized_values <- list(numeric_dataframes = df_numeric,
                           character_dataframes = df_character,
                           numeric_values = numeric_values,
                           character_values = character_values,
                           logical_values = logical_values
                           )
  
  return(organized_values)
}

compare_values <- function(fetched_var_list_test, fetched_var_list_main, aspackage=TRUE) {
  organized_values_test  <- organize_values(fetched_var_list_test)
  organized_values_main  <- organize_values(fetched_var_list_main)
  
  comparison_list <- list()
  
  for (df_name in names(organized_values_test)) {
    df1 <- organized_values_test[[df_name]]
    df2 <- organized_values_main[[df_name]]
    
    if(nrow(df1) == 0 | nrow(df2) == 0){
      next
    }
    
    common_cols <- intersect(colnames(df1), colnames(df2))
    common_cols <- setdiff(common_cols, "value")
    
    df_joined <- dplyr::full_join(
      df1, df2,
      by     = common_cols,
      suffix = c("_test", "_main")
    )
    
    df_joined_diff <- df_joined |>
      dplyr::mutate(
        is_diff = dplyr::if_else(
          value_test != value_main |
            (is.na(value_test) != is.na(value_main)),
          TRUE, FALSE
        )
      )

    diff_rows <- df_joined_diff |>
      dplyr::filter(is_diff == TRUE)
    
    if (nrow(diff_rows) == 0) {
      message("No different values found in ", paste0(df_name, "_comparison"))
    } else {
      
      diff_vars <- diff_rows |>
        dplyr::pull(varName) |>
        unique()
      
      message(
        "In ", paste0(df_name, "_comparison"),
        " these varName(s) have different values: ",
        paste(diff_vars, collapse = ", ")
      )
      
      args_to_find <- diff_vars
      
      fun_per_arg = var_occurs_in_functions(World=World, aspackage, args_to_find = args_to_find)
      
      fun_per_arg
    }

    comparison_list[[paste0(df_name, "_comparison")]] <- df_joined_diff
  }
  
  return(comparison_list)
}

var_occurs_in_functions <- function(World=World, aspackage=TRUE, args_to_find){
  
  fun_names <- list_functions(aspackage = FALSE)
  args_and_funs <- load_formal_args(fun_names)
  
  fun_per_arg <- lapply(args_to_find, function(a) {
    names(args_and_funs)[vapply(args_and_funs, function(args) a %in% args, logical(1))]
  })
  names(fun_per_arg) <- args_to_find
  
  fun_per_arg
}
