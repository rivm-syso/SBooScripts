library(jsonlite)

defaults_molecular <- list(
  ChemClass = "neutral",
  kdis = NA_real_,
  Kssdr = 0,
  Kow = 18,
  Koc = NA_real_,
  pKa = 7,
  KocAlt = NA_real_,
  DragMethod = "Original",
  Test = "FALSE",
  Regional_and_Continental_deepocean = "FALSE",
  Remove_global = "FALSE",
  bact_test_value = 40000
)

defaults_metal <- list(
  kdis = NA_real_,
  Pvap25 = 4,
  Kssdr = 0,
  Kow = 18,
  Koc = NA_real_,
  pKa = 7,
  KocAlt = NA_real_,
  DragMethod = "Original",
  Test = "FALSE",
  Regional_and_Continental_deepocean = "FALSE",
  Remove_global = "FALSE",
  bact_test_value = 40000
)

defaults_particles <- list(
  kdis = 0,
  kfrag = 0,
  kdeag = 0,
  MinSettVel = 0,
  VelInput = NA_real_,
  DegApproach = "Default",
  #kdeg = 1e-20,
  Koc = NA_real_,
  KocAlt = NA_real_,
  Kssdr = NA_real_,
  #alpha = 0.1,
  DragMethod = "Original",
  Shortest_side = 10/1e-6, # 10 um
  Shape = "Sphere",
  Test = "FALSE",
  Regional_and_Continental_deepocean = "FALSE",
  Remove_global = "FALSE",
  bact_test_value = 40000
)

write_json(
  defaults_molecular,
  "data/default_values/defaults_molecular.json",
  auto_unbox = TRUE,
  pretty = TRUE,
  na = "null"
)

write_json(
  defaults_metal,
  "data/default_values/defaults_metal.json",
  auto_unbox = TRUE,
  pretty = TRUE,
  na = "null"
)

write_json(
  defaults_particles,
  "data/default_values/defaults_particles.json",
  auto_unbox = TRUE,
  pretty = TRUE,
  na = "null"
)
