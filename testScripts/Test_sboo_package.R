# in script
remotes::install_github("rivm-syso/SBoo", ref = "verctorfunc", force = FALSE)
library(sboo)

# in initWorld
devtools::load_all("../SBoo/")

SBooDataLocation = "data"

SB <- sboo::SBcore$new(SBooDataLocation, SuBmode = "substance_data_nano.json", debugR = F)

SB$UpdateKaas()

objs <- ls("package:sboo")
