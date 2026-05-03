#NEED TO INSTALL THE ARROW PACKAGE

library(tidyverse)
library(reshape2)
library(tidyr)
library(dplyr)
library(openxlsx)
library(arrow)

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))

#####################PARQUET THE LARGE DATASET##############################################################
####################################################################################################################
####################################################################################################################
#CHANGE THE PATHS SO THAT THEY IDENTIFY THE LOCATION OF LS CHILDHOOD SIMULATION
path0 <- "I:/.shortcut-targets-by-id/1-PZ2ScgrqYtM9G9zdLH2oBzHpVuWJbnI/TeenSim_UKRI_AMHW/UKMOD Tax-Benefit WP/wrkcp_nu100int0.csv"
path1 <- "I:/.shortcut-targets-by-id/1-PZ2ScgrqYtM9G9zdLH2oBzHpVuWJbnI/TeenSim_UKRI_AMHW/UKMOD Tax-Benefit WP/wrkcp_nu100int1.csv"
path2 <- "I:/.shortcut-targets-by-id/1-PZ2ScgrqYtM9G9zdLH2oBzHpVuWJbnI/TeenSim_UKRI_AMHW/UKMOD Tax-Benefit WP/wrkcp_nu100int2.csv"
path3 <- "I:/.shortcut-targets-by-id/1-PZ2ScgrqYtM9G9zdLH2oBzHpVuWJbnI/TeenSim_UKRI_AMHW/UKMOD Tax-Benefit WP/wrkcp_nu100int3.csv"
path4 <- "I:/.shortcut-targets-by-id/1-PZ2ScgrqYtM9G9zdLH2oBzHpVuWJbnI/TeenSim_UKRI_AMHW/UKMOD Tax-Benefit WP/wrkcp_nu100int4.csv"

#
parq_path0<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/ukmod_parquet"
parq_path1<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/ukmod_parquet1"
parq_path2<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/ukmod_parquet2"
parq_path3<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/ukmod_parquet3"
parq_path4<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/ukmod_parquet4"

#######BASELINE

# 1) Peek the header row from the CSV
hdr <- readLines(path0, n = 1L)
fields <- strsplit(hdr, ",", fixed = TRUE)[[1]]

# 2) Replace blanks and make names unique
fields[fields == "" | is.na(fields)] <- paste0("col", which(fields == "" | is.na(fields)))
fields <- make.unique(fields, sep = "_")

ds <- open_dataset(
  path0 ,
  format = "csv",
  column_names = fields,
  skip_rows = 1
)

# Convert once, partitioned by 'simulation'
write_dataset(
  dataset=ds,
  path  = parq_path0,
  format   = "parquet",
  partitioning = "simulation",
  compression = "zstd"   # smaller + fast
)

# Later: query fast without loading all rows
# ds_p <- open_dataset(parq_path, format="parquet")
####################################################################################################################
#######SCENARIO 1
# 1) Peek the header row from the CSV
hdr <- readLines(path1, n = 1L)
fields <- strsplit(hdr, ",", fixed = TRUE)[[1]]

# 2) Replace blanks and make names unique
fields[fields == "" | is.na(fields)] <- paste0("col", which(fields == "" | is.na(fields)))
fields <- make.unique(fields, sep = "_")

ds <- open_dataset(
  path1 ,
  format = "csv",
  column_names = fields,
  skip_rows = 1
)


# Convert once, partitioned by 'simulation'
write_dataset(
  dataset=ds,
  path  = parq_path1,
  format   = "parquet",
  partitioning = "simulation",
  compression = "zstd"   # smaller + fast
)

####################################################################################################################
#######SCENARIO 2
# 1) Peek the header row from the CSV
hdr <- readLines(path2, n = 1L)
fields <- strsplit(hdr, ",", fixed = TRUE)[[1]]

# 2) Replace blanks and make names unique
fields[fields == "" | is.na(fields)] <- paste0("col", which(fields == "" | is.na(fields)))
fields <- make.unique(fields, sep = "_")

ds <- open_dataset(
  path2 ,
  format = "csv",
  column_names = fields,
  skip_rows = 1
)


# Convert once, partitioned by 'simulation'
write_dataset(
  dataset=ds,
  path  = parq_path2,
  format   = "parquet",
  partitioning = "simulation",
  compression = "zstd"   # smaller + fast
)

####################################################################################################################
#######SCENARIO 3
# 1) Peek the header row from the CSV
hdr <- readLines(path3, n = 1L)
fields <- strsplit(hdr, ",", fixed = TRUE)[[1]]

# 2) Replace blanks and make names unique
fields[fields == "" | is.na(fields)] <- paste0("col", which(fields == "" | is.na(fields)))
fields <- make.unique(fields, sep = "_")

ds <- open_dataset(
  path3 ,
  format = "csv",
  column_names = fields,
  skip_rows = 1
)


# Convert once, partitioned by 'simulation'
write_dataset(
  dataset=ds,
  path  = parq_path3,
  format   = "parquet",
  partitioning = "simulation",
  compression = "zstd"   # smaller + fast
)

####################################################################################################################
#######SCENARIO 4
# 1) Peek the header row from the CSV
hdr <- readLines(path4, n = 1L)
fields <- strsplit(hdr, ",", fixed = TRUE)[[1]]

# 2) Replace blanks and make names unique
fields[fields == "" | is.na(fields)] <- paste0("col", which(fields == "" | is.na(fields)))
fields <- make.unique(fields, sep = "_")

ds <- open_dataset(
  path4 ,
  format = "csv",
  column_names = fields,
  skip_rows = 1
)


# Convert once, partitioned by 'simulation'
write_dataset(
  dataset=ds,
  path  = parq_path4,
  format   = "parquet",
  partitioning = "simulation",
  compression = "zstd"   # smaller + fast
)

####################################################################################################################
####################################################################################################################
####################################################################################################################
####################################################################################################################
# Later: query fast without loading all rows

ds_p <- open_dataset(parq_path, format="parquet")

res <- ds_p %>%
  filter(simulation==99) %>%
  collect()
 
