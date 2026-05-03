#SET WD

library(tidyverse)

memory.limit(size=56000)

#Directory where the simulation results are saved
directory1<-"C:/LifeSim local/res/"


#Directory where the full final compiled dataset will be saved
dir.create("C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main")

directory2<-"C:/Users/ievas/Google Drive/LIFESIM/Long-term TeenSim and LifeSim Adulthood_Tax_Benefits/lifesim-simulator-policies/lifesim-simulator-main/"

#set w to equal the total number of output files saved in the "\res" folder, i.e. if using a standard PC then set w=1, if using a multi-cluster computer then w>1

 w=2000
 m=0
#Set LifeSimN equal to the total number of individuals in the cohort that you simulate (100,000 -- in the paper)
LifeSimN=200000
#Note: consider removing age 17, as those are summarised in TeenSim part and the error with pr_mhealth_trend (which u now corrected)
####################################################################################################################
####################################################################################################################
keeps2<-c("id",  "mcsid","rsext","rsext_rowid", "simulation",  "recip1", "recip2", "recip3",  "recip4",   "sex", "age", "sep" , 
          "cognitive_capital", "social_emotional_capital", "cd", "pr_edu",  "edu",
          "unh_beh" ,   "chd", "depr",
          "pr_mhealth_trend",   "mhealth", "health",  
          "employed" , "earnings", "consumption", 
          "pension", "savings", "interest",
          "prison",  "res",  
          "taxes" , "benefits",  "check", 
          "cd_costs" , "prison_costs", "res_costs", "chd_costs", "mhealth_costs", "ahcosts", "public_costs", "pdeath"  )

#Load,  join and clean the datafiles for non recipients - baseline scenario
# w=2000

total_universes=100
total_partitions=2000


total_partitions_un=total_partitions/total_universes
#baseline

 #total_universes=1
# total_partitions=40
#j=1

for(j in 1 : total_universes) { 
   all_list <- vector("list", total_partitions_un)  # preallocate list
   start=j*total_partitions_un-total_partitions_un+1
   end=j*total_partitions_un
   for(i in start: end ){
      load(paste(directory1, "norecip-", i, ".RData", sep=""))
      x<-norecips
      x<-bind_rows( x ,.id="id")
      rm(norecips)
      x <- x[ , keeps2]
      x<-transform(x, id = as.numeric(id)) 
      # assign("y_number", summarize(subset(x, age==0), count=n())[[1]])
      x<-mutate(x,  POLICY=FALSE )
      # m<-y_number+m
      all_list[[i]] <- x 
   } 
   
   

all_set <- do.call(rbind, all_list)
 # assign(paste("all_set", j, ".RData", sep=""), x )  #copy this in for test runs
 save(all_set , file = paste(directory2, "/final_dataset/LifeSimAdult_un-", j, ".RData", sep=""))  
      rm(all_list, all_set) 
}

 
  #scenario 1
  
      # total_universes=2
      # total_partitions=40
   
  for(j in 1 : total_universes) { 
     all_list <- vector("list", total_partitions_un)  # preallocate list
     start=j*total_partitions_un-total_partitions_un+1
     end=j*total_partitions_un
     for(i in start: end ){
        if(file.exists(paste(directory1, "recip_sc1-", i, ".RData", sep=""))){load(paste(directory1, "recip_sc1-", i, ".RData", sep=""))
           x<-recips_sc1
           x<-bind_rows( x ,.id="id")
           rm(recips_sc1)
           x <- x[ , keeps2]
           x<-transform(x, id = as.numeric(id)) 
            # count<-summarize(subset(x, age==17), count=n())[[1]]
            x<-mutate(x,  POLICY=T )
           all_list[[i]] <- x} else {print( paste("No recipients in partition " , i, sep=""))  }
     } 
     all_set_pol1 <- do.call(rbind, all_list)
      # assign(paste("all_set_pol1", j, ".RData", sep=""), x )
     save(all_set_pol1 , file = paste(directory2, "final_dataset/LifeSimAdult_sc1_un-", j, ".RData", sep=""))  
     rm(all_list, all_set_pol1) 
  }
  

  #scenario 2
  
  # total_universes=2
  # total_partitions=40
  
  for(j in 1 : total_universes) { 
     all_list <- vector("list", total_partitions_un)  # preallocate list
     start=j*total_partitions_un-total_partitions_un+1
     end=j*total_partitions_un
     for(i in start: end ){
        if(file.exists(paste(directory1, "recip_sc2-", i, ".RData", sep=""))){load(paste(directory1,  "recip_sc2-", i, ".RData", sep=""))
           x<-recips_sc2
           x<-bind_rows( x ,.id="id")
           rm(recips_sc2)
           x <- x[ , keeps2]
           x<-transform(x, id = as.numeric(id)) 
           # assign("y_number", summarize(subset(x, age==0), count=n())[[1]])
           x<-mutate(x,  POLICY=T )
           # m<-y_number+m
           all_list[[i]] <- x} else {print( paste("No recipients in partition " , i, sep=""))  }
     } 
     all_set_pol2 <- do.call(rbind, all_list)
     # assign(paste("all_set_pol2", j, ".RData", sep=""), x )
     save(all_set_pol2 , file = paste(directory2, "final_dataset/LifeSimAdult_sc2_un-", j, ".RData", sep=""))  
     rm(all_list, all_set_pol2) 
  }
  
 
  
  #scenario 3
  
  # total_universes=2
  # total_partitions=40
  
  for(j in 1 : total_universes) { 
     all_list <- vector("list", total_partitions_un)  # preallocate list
     start=j*total_partitions_un-total_partitions_un+1
     end=j*total_partitions_un
     for(i in start: end ){
        if(file.exists(paste(directory1, "recip_sc3-", i, ".RData", sep=""))){load(paste(directory1,  "recip_sc3-", i, ".RData", sep=""))
           x<-recips_sc3
           x<-bind_rows( x ,.id="id")
           rm(recips_sc3)
           x <- x[ , keeps2]
           x<-transform(x, id = as.numeric(id)) 
           # assign("y_number", summarize(subset(x, age==0), count=n())[[1]])
           x<-mutate(x,  POLICY=T )
           # m<-y_number+m
           all_list[[i]] <- x} else {print( paste("No recipients in partition " , i, sep=""))  }
     } 
     all_set_pol3 <- do.call(rbind, all_list)
     # assign(paste("all_set_pol3", j, ".RData", sep=""), x )
     save(all_set_pol3 , file = paste(directory2, "final_dataset/LifeSimAdult_sc3_un-", j, ".RData", sep=""))  
     rm(all_list, all_set_pol3) 
  }
  
  #scenario 4
  
  # total_universes=2
  # total_partitions=40
  
  for(j in 1 : total_universes) { 
     all_list <- vector("list", total_partitions_un)  # preallocate list
     start=j*total_partitions_un-total_partitions_un+1
     end=j*total_partitions_un
     for(i in start: end ){
        if(file.exists(paste(directory1, "recip_sc4-", i, ".RData", sep=""))){load(paste(directory1,  "recip_sc4-", i, ".RData", sep=""))
           x<-recips_sc4
           x<-bind_rows( x ,.id="id")
           rm(recips_sc4)
           x <- x[ , keeps2]
           x<-transform(x, id = as.numeric(id)) 
           # assign("y_number", summarize(subset(x, age==0), count=n())[[1]])
           x<-mutate(x,  POLICY=T )
           # m<-y_number+m
           all_list[[i]] <- x} else {print( paste("No recipients in partition " , i, sep=""))  }
     } 
     all_set_pol4 <- do.call(rbind, all_list)
      # assign(paste("all_set_pol4", j, ".RData", sep=""), x )
     save(all_set_pol4 , file = paste(directory2, "final_dataset/LifeSimAdult_sc4_un-", j, ".RData", sep=""))  
     rm(all_list, all_set_pol4) 
  }
 
