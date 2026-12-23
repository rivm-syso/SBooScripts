library(jsonlite)

#### Create default list for molecular substances ####
defaults_molecular <- list(
  ChemClass                         = "neutral",
  kdis                              = NA_real_,
  Kssdr                             = 0,
  Kow                               = 18,
  Koc                               = NA_real_,
  pKa                               = 7,
  KocAlt                            = NA_real_,
  DragMethod                        = "Original",
  Test                              = "FALSE",
  bact_test_value                   = 40000
)

#### Create default list for metal substances ####
defaults_metal <- list(
  kdis                              = NA_real_,
  Pvap25                            = 4,
  Kssdr                             = 0,
  Kow                               = 18,
  Koc                               = NA_real_,
  pKa                               = 7,
  KocAlt                            = NA_real_,
  DragMethod                        = "Original",
  Test                              = "FALSE",
  bact_test_value                   = 40000
)

#### Create default list for particle substances ####
Kssdr <- 0
alpha <- 0.1
kdis  <- 0
kdeg  <- 1e-20
kfrag <- 0
kdeag <- 0
EF    <- 1/3

substancecompartments <- read.csv("data/SubstanceCompartments.csv") |>
  select(VarName, Compartment) |>
  distinct()

compartcombis <- substancecompartments |>
  select(-VarName) |>
  distinct()

EF_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      Compartment = compartcombis$Compartment[i],
      EF          = EF
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

kdeg_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      Compartment = compartcombis$Compartment[i],
      kdeg        = kdeg
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

Kssdr_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      Compartment = compartcombis$Compartment[i],
      Kssdr       = Kssdr
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

substancesubcompartments <- read.csv("data/SubstanceSubCompartSpeciesData.csv") |>
  select(VarName, SubCompart, Species) |>
  distinct() |>
  filter(VarName != "kdeg")

compartcombis <- substancesubcompartments |>
  select(-VarName) |>
  distinct()

alpha_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      SubCompart = compartcombis$SubCompart[i],
      Species    = compartcombis$Species[i],
      alpha      = alpha
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

kdeag_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      SubCompart = compartcombis$SubCompart[i],
      Species    = compartcombis$Species[i],
      kdeag      = kdeag
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

kdis_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      SubCompart = compartcombis$SubCompart[i],
      Species    = compartcombis$Species[i],
      kdis       = kdis
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

kfrag_list <- setNames(
  lapply(seq_len(nrow(compartcombis)), function(i) {
    list(
      SubCompart = compartcombis$SubCompart[i],
      Species    = compartcombis$Species[i],
      kfrag      = kfrag
    )
  }),
  as.character(seq_len(nrow(compartcombis)))
)

defaults_particles <- list(
  kdis                              = kdis_list,
  kfrag                             = kfrag_list,
  kdeag                             = kdeag_list,
  EF                                = EF_list,
  MinSettVel                        = 0,
  VelInput                          = NA_real_,
  DegApproach                       = "Default",
  kdeg                              = kdeg_list,
  Koc                               = NA_real_,
  KocAlt                            = NA_real_,
  Kssdr                             = Kssdr_list,
  alpha                             = alpha_list,
  DragMethod                        = "Original",
  Shortest_side                     = 10/1e-6,
  Shape                             = "Sphere",
  Test                              = "FALSE",
  bact_test_value                   = 40000
)

#### Write the default Json files ####
write_json(
  defaults_molecular,
  "data/default_values/defaults_molecular.json",
  auto_unbox = TRUE,
  pretty     = TRUE,
  na         = "null"
)

write_json(
  defaults_metal,
  "data/default_values/defaults_metal.json",
  auto_unbox = TRUE,
  pretty     = TRUE,
  na         = "null"
)

write_json(
  defaults_particles,
  "data/default_values/defaults_particles.json",
  auto_unbox = TRUE,
  pretty     = TRUE,
  na         = "null"
)