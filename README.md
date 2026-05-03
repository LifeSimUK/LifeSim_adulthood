# LifeSim_adulthood
A microsimulation model that can extrapolate long-term economic, social and health outcomes from young adulthood through to death and can be linked to LifeSim Childhood (https://github.com/LifeSimUK/LifeSim_childhood).

This README summarises how to run the LifeSim Adulthood code (version last updated in December 2025). 

It has  been tailored to an application of LifeSim for evaluating four tax-benefit reform scenarios, as described in Skarda et al. (2026) with the full reference:
Skarda, I., Venkatesh, S., Bates, S., Carlile, O., Richiardi, M., Bronka, P., Brennan, A., Villadsen, A., Boehnke, J. R., Taylor-Robinson, D., & Cookson, R. (2026, May). Lifetime wellbeing and equity impacts of UK child poverty reforms: A life-course microsimulation study (Working paper).

The application assumes the simulation is run for five scenarios: the baseline scenario, and four policy scenarios (1 to 4) – more details can be found in the paper.

Please email any questions to ieva.skarda@york.ac.uk.

Before running LifeSim Adulthood, you need the LifeSim Childhood simulation dataset which is to be used as input in LifeSim Adulthood. 

The files for steps I to III can be found in this depository. 

Step I. Preparation before running the LifeSim Adulthood

1: First, obtain and save the 5 input CSV files from LifeSim Childhood: 
Simulation of the baseline “scenario 0”: wrkcp_nu100int0.csv 
Simulation of the four policy scenarios 1 to 4:  wrkcp_nu100intX.csv where X is a number 1 to 4 denoting the corresponding policy scenarios.  
2: Then, install the arrow package in R, and  run the R script Parquet LifeSim Childhood by simulation.R. This file re-formats the large CSV LS Childhood input files as “a parquet”. The parquet format improves performance by storing data in a binary format that can be read more directly into memory by chunks. Before running the Parquet LifeSim Childhood by simulation.R, please change any file paths in the script, as required, so that it corresponds to where the files are located/need to be saved on your PC.

Step II. Running LifeSim Adulthood
To run LifeSim Adulthood, run the script in Run_LifeSim.R (on PC if a test run or a high-performance cluster (HPC) if need to run the full simulation of multiple universes). If you run the full simulation on HPC, the code is currently set to use 2000 cores, and will save the result as smaller 2000 partition files for the baseline scenario and <2000 partition files for each of the four  policy scenarios (<2000, because it does not re-simulate the non-recipients when simulating the policy scenarios, the script for compiling data deals with this later in step III, assuming that the non-recipients are not affected by the policy so their outcomes in baseline scenario equal their outcomes in policy scenarios). You can use the shell script that is ready and  included in the folder, if using Viking. 

Step III. Processing the simulated data
Run the script Format_LifeSim_output.R. This will join together the results files created in step II into a format which is more convenient for analysis: the partitions corresponding to the 2000 cores of the  HPC  will be bound together and saved as 100x5 files representing results in each universe j=1…100 (for each of the five scenarios) in the following format: 

final_dataset/LifeSimAdult_un-j #for the baseline scenario 0
final_dataset/LifeSimAdult_sc1_un-j  #for the scenario 1
final_dataset/LifeSimAdult_sc2_un-j  #for the scenario 2
final_dataset/LifeSimAdult_sc3_un-j  #for the scenario 3
final_dataset/LifeSimAdult_sc4_un-j  #for the scenario 4

