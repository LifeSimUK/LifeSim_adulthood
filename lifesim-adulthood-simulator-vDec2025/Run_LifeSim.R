options(cli.unicode = FALSE)   # use ASCII instead of Unicode
options(cli.num_colors = 1)    # simpler output (optional)
Sys.setenv("CLI_NO_UTF8" = "1")# alternative switch
#LOAD PACKAGES
library(tidyverse)
library(arrow)
 
#SET n EQUAL TO THE NUMBER OF INDIVIDUALS THAT YOU WISH TO SIMULATE (IN EACH CORE OF THE CLUSTER, IF USING A HPC CLUSTER; IN TOTAL -- IF USING A STANDARD PC FOR A TEST RUN)
#THIS CODE IS TAYLORED TO SETTING n=1000 IF RUNNING ON A CLUSTER
n=1000
#CLUSTER OR A STANDARD PC? 
#COMMENT THE NEXT LINE OUT IF USING A HPC CLUSTER, OTHERWISE MAKE SURE IT IS IN THE CODE
    rs_ext=1
#COMMENT THE NEXT TWO LINES OUT IF USING A STANDARD PC AND NOT A HPC CLUSTER, OTHERWISE MAKE SURE THEY ARE IN THE CODE
# args = commandArgs(trailingOnly=TRUE)
# rs_ext =  as.integer(args[1])

#MANNUALLY CREATE A LOCAL FOLDER(S) "/res" WHERE THE RESULTS WILL BE SAVED OR USE THE LINE BELOW
# dir.create("res")

#SET SEED
numbergen=123456
s=numbergen
#####################################################################################################################
####################################################################################################################
#FUNCTION FOR LOADING THE CORRECT SIMULATION GIVEN THE CLUSTER YOU ARE USING (THIS IS TAYLORED TO THE SPECIFIC CASE OF 2000 CLUSTERS EACH RUNNING n=1000)
get_sim <- function(rs_ext) { #this generates a variable sim -- to know which simulation needs to be loaded depending on rs_ext
  if (rs_ext < 1 || rs_ext > 2000) {
    stop("rs_ext must be between 1 and 2000")
  }
  sim <- ceiling(rs_ext / 20)
  return(sim)
}

 f <- ((rs_ext - 1) %% 20) * 1000 + 1
 ####################################################################################################################
####################################################################################################################
# #LOAD LIFESIM CHILDHOOD OUPUT PARQUET in memory (SIMULATION FOR AGE 0 TO 17, FOR THE BASELINE AND 4 POLICY SCENARIOS)
parq_path<-"ukmod_parquet"
parq_path1<-"ukmod_parquet1"
parq_path2<-"ukmod_parquet2"
parq_path3<-"ukmod_parquet3"
parq_path4<-"ukmod_parquet4"

ds_p <- open_dataset(parq_path, format="parquet")
ds_p1 <- open_dataset(parq_path1, format="parquet")
ds_p2 <- open_dataset(parq_path2, format="parquet")
ds_p3 <- open_dataset(parq_path3, format="parquet")
ds_p4 <- open_dataset(parq_path4, format="parquet")

##LOAD THE CORRECT UNIVERSE##
universe=get_sim(rs_ext)
##LOAD TEENSIM OUTPUT FOR THE CORESPONDING UNIVERSE
#baseline scenario
teensim <- ds_p %>%
  filter(simulation==universe-1) %>%
  collect()
#policy scenarios 1 to 4
 teensim_sc1 <- ds_p1 %>%
  filter(simulation==universe-1 & ((ils_dispy_uk_2327_1_std_ne_wt-ils_origy_2327_1_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt) ) >1) %>%
  collect()
teensim_sc2 <- ds_p2 %>%
  filter(simulation==universe-1 &( (ils_dispy_uk_2327_2_std_ne_wt-ils_origy_2327_2_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt) )>1) %>%
  collect()
teensim_sc3 <- ds_p3 %>%
  filter(simulation==universe-1 &((ils_dispy_uk_2327_3_std_ne_wt-ils_origy_2327_3_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt) )>1) %>%
  collect()
teensim_sc4 <- ds_p4 %>%
  filter(simulation==universe-1 & ((ils_dispy_uk_2327_4_std_ne_wt-ils_origy_2327_4_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt) )>1) %>%
  collect()
 ## ADD SOME VARIABLES IN TEENSIM OUTPUT WHICH YOU NEED TO RUN THE SIMULATION
####################################################################################################################
####################################################################################################################
data_list <- list(teensim, teensim_sc1, teensim_sc2, teensim_sc3, teensim_sc4)
#ADD IMPUTN (REMOVE LATER) -- THIS IS JUST DONE AS A TEMPORARY MEASURE BECAUSE IMPUTN IS MISSING IN LATES SV'S DATA BUT IS REQUIRED IN LS ADULTHOOD SMULATION, LATER CAN LOAD IMPUTN FROM THE LIFESIM CHILDHOOD DATASET - THIS DOES NOT AFFECT THE RESULTS
 data_list <- lapply(data_list, function(df) {  #ADD IMPUTN
  df %>% mutate(imputn=1) 
})
 data_list <- lapply(data_list, function(df) {  #ADD RECIP STATUS ID
  df %>% mutate(  recip1= ifelse((ils_dispy_uk_2327_1_std_ne_wt-ils_origy_2327_1_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt) >1, 1, 0),
                  recip2= ifelse((ils_dispy_uk_2327_2_std_ne_wt-ils_origy_2327_2_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt)>1, 1, 0), 
                  recip3= ifelse((ils_dispy_uk_2327_3_std_ne_wt-ils_origy_2327_3_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt)>1, 1, 0),
                  recip4= ifelse((ils_dispy_uk_2327_4_std_ne_wt-ils_origy_2327_4_std_ne_wt)-(ils_dispy_uk_2327_std_ne_wt-ils_origy_2327_std_ne_wt)>1, 1, 0) )
})
 
 data_list <- lapply(data_list, function(df) { #SORT SUCH THAT RECIPIENTS ARE ALWAYS AT THE START OF OF THE DATASET  
   df %>%arrange(desc(recip4), desc(recip3), desc(recip2), desc(recip1))
 })
 
 data_list <- lapply(data_list, function(df) { #ADD IMD QUINTILES
  df %>%
    mutate(imdquint6 = case_when(
      imddec6 %in% c(1, 2) ~ 1,
      imddec6 %in% c(3, 4) ~ 2,
      imddec6 %in% c(5, 6) ~ 3,
      imddec6 %in% c(7, 8) ~ 4,
      imddec6 %in% c(9, 10) ~ 5
    ))
  })
 
 data_list <- lapply(data_list, function(df) { #ADD rs_ext and row_number 
   df %>%
     mutate(rsext=rs_ext,
            rsext_rowid = row_number())
 })
 
names(data_list) <- c("teensim", "teensim_sc1", "teensim_sc2", "teensim_sc3", "teensim_sc4")   # Assign names back
list2env(data_list, envir = .GlobalEnv)  # Make them back as separate objects

teensim <- teensim[f:(n+f-1), ]
teensim_sc1 <- teensim_sc1[f:(n+f-1), ]
teensim_sc1 <- teensim_sc1[rowSums(is.na(teensim_sc1)) != ncol(teensim_sc1), ]

teensim_sc2 <- teensim_sc2[f:(n+f-1), ]
teensim_sc2 <- teensim_sc2[rowSums(is.na(teensim_sc2)) != ncol(teensim_sc2), ]

teensim_sc3 <- teensim_sc3[f:(n+f-1), ]
teensim_sc3 <- teensim_sc3[rowSums(is.na(teensim_sc3)) != ncol(teensim_sc3), ]

teensim_sc4 <- teensim_sc4[f:(n+f-1), ]
teensim_sc4 <- teensim_sc4[rowSums(is.na(teensim_sc4)) != ncol(teensim_sc4), ]


####################################################################################################################
 ####################################################################################################################
####################################################################################################################
#LOAD THE CODE FOR SIMULATING THE DESIRED SCENARIOS
#load the code for simulating the baseline scenario
source("scenarios/no_policy/version_12Sep25/Person.R")
#load the code for simulating the policy scenario, if applicable (not applicable for the tax benefit paper, as policy scenarios do not require a different LifeSim Adulthood model)
# source("scenarios/policy/version_11feb21/Person_pol.R")
####################################################################################################################
####################################################################################################################
#LOAD THE TARGET DATASETS
load("target_data/initialdata.RData")
load("target_data/mortality_data.RData")
load("target_data/targetdata_sexsepage.RData")
load("target_data/targetdata_sexage.RData")
load("target_data/targetdata_trends.RData")
load("target_data/average_data_total.RData")
load("target_data/hcosts.RData")
load("target_data/eq5d.RData")
####################################################################################################################
####################################################################################################################
#SETTING SEED - this resets seed for each of the 100 universes of 20,000 individuals
RNGversion("3.5.1")
set.seed((rs_ext)*123)
####################################################################################################################
####################################################################################################################
#THE FOLLOWING LINES SPECIFY THE FUNCTION TO RUN MODEL ASSUMING THE SCENARIO WITHOUT POLICY (THE BASELINE SCENARIO)
run_model = function( teensim_dat, mortality_data, life_expectancy, number_of_patients, targetdata_mort,targetdata_sex,  targetdata_tot, targetdata_tre, eq5d_data, hcosts_data, numbergenerator ){
  teensim_da=teensim_dat
  mortality = filter(mortality_data)%>%select(AGE,PROB_MORT, SEP, MALE)
  le = life_expectancy=filter(life_expectancy)$le
  targetdata_m=targetdata_mort
  targetdata_se=targetdata_sex
  targetdata_to= targetdata_tot
  targetdata_tr= targetdata_tre
  eq5d_dat=filter(eq5d_data)%>%select(AGE, EQ5D, SEP, MALE, sex)
  hcosts_dat=filter(hcosts_data)%>%select(AGE, HCOSTS, SEP, MALE, sex)
  results = list()
  for(i in 1:number_of_patients){
RNGversion("3.5.1")
    set.seed((rs_ext)*numbergen+i)
    results[[i]] = Person$new(teensim_da, mortality,le, i, targetdata_m,targetdata_se, targetdata_to,  targetdata_tr, eq5d_dat, hcosts_dat, numbergen  )$live_life()$get_life_history()
  }

  return(results)
}

####################################################################################################################
####################################################################################################################
#THE FOLLOWING LINES TELL TO RUN THE SIMULATION FOR NONRECIPIENT GROUP AND RECIPIENT GROUP  (WITH POLICY AND WITHOUT POLICY) AND SAVE THE DATA

RNGversion("3.5.1")


nr=sum(complete.cases(teensim))[[1]] 

  if (!file.exists(paste("res/norecip-", rs_ext, ".RData", sep=""))){    
set.seed(rs_ext*s)
norecips = run_model(teensim_dat=teensim, mortality_data=mortality_probs, life_expectancy=life_expectancy, number_of_patients=nr, targetdata_mort=targetdata_sexsepage, targetdata_sex=targetdata_sexage, targetdata_tot=average_data_total, targetdata_tre=targetdata_trends, eq5d_data=eq5d, hcosts_data=hcosts, numbergenerator=s )
save(norecips , file = paste("res/norecip-", rs_ext, ".RData", sep="")) 
  } else {
  print("File exists") 
}

#  RECIPIENT GROUP WITH POLICY1
 nr=sum(complete.cases(teensim_sc1))[[1]] 
if(nr!=0  & !file.exists(paste("res/recip_sc1-", rs_ext, ".RData", sep=""))){
  set.seed(rs_ext*s)
  teensim=teensim_sc1
recips_sc1 = run_model(teensim_dat=teensim, mortality_data=mortality_probs, life_expectancy=life_expectancy, number_of_patients=nr, targetdata_mort=targetdata_sexsepage, targetdata_sex=targetdata_sexage, targetdata_tot=average_data_total, targetdata_tre=targetdata_trends, eq5d_data=eq5d, hcosts_data=hcosts, numbergenerator=s )
save(recips_sc1 , file = paste("res/recip_sc1-", rs_ext, ".RData", sep=""))}else{print('NULL or file exists')}
 
  #  RECIPIENT GROUP WITH POLICY2
 nr=sum(complete.cases(teensim_sc2))[[1]] 
 if(nr!=0 & !file.exists(paste("res/recip_sc2-", rs_ext, ".RData", sep=""))){
   set.seed(rs_ext*s)
   teensim=teensim_sc2
   recips_sc2 = run_model(teensim_dat=teensim, mortality_data=mortality_probs, life_expectancy=life_expectancy, number_of_patients=nr, targetdata_mort=targetdata_sexsepage, targetdata_sex=targetdata_sexage, targetdata_tot=average_data_total, targetdata_tre=targetdata_trends, eq5d_data=eq5d, hcosts_data=hcosts, numbergenerator=s )
   save(recips_sc2 , file = paste("res/recip_sc2-", rs_ext, ".RData", sep=""))}else{print('NULL or file exists')}
  #  RECIPIENT GROUP WITH POLICY3
 nr=sum(complete.cases(teensim_sc3))[[1]] 
 if(nr!=0 & !file.exists(paste("res/recip_sc3-", rs_ext, ".RData", sep=""))){
   set.seed(rs_ext*s)
   teensim=teensim_sc3
   recips_sc3 = run_model(teensim_dat=teensim, mortality_data=mortality_probs, life_expectancy=life_expectancy, number_of_patients=nr, targetdata_mort=targetdata_sexsepage, targetdata_sex=targetdata_sexage, targetdata_tot=average_data_total, targetdata_tre=targetdata_trends, eq5d_data=eq5d, hcosts_data=hcosts, numbergenerator=s )
   save(recips_sc3 , file = paste("res/recip_sc3-", rs_ext, ".RData", sep=""))}else{print('NULL or file exists')}
  #  RECIPIENT GROUP WITH POLICY4
 nr=sum(complete.cases(teensim_sc4))[[1]] 
 if(nr!=0  & !file.exists(paste("res/recip_sc4-", rs_ext, ".RData", sep="")) ){
   set.seed(rs_ext*s)
   teensim=teensim_sc4
   recips_sc4 = run_model(teensim_dat=teensim, mortality_data=mortality_probs, life_expectancy=life_expectancy, number_of_patients=nr, targetdata_mort=targetdata_sexsepage, targetdata_sex=targetdata_sexage, targetdata_tot=average_data_total, targetdata_tre=targetdata_trends, eq5d_data=eq5d, hcosts_data=hcosts, numbergenerator=s )
   save(recips_sc4 , file = paste("res/recip_sc4-", rs_ext, ".RData", sep=""))}else{print('NULL or file exists')}
 
 
