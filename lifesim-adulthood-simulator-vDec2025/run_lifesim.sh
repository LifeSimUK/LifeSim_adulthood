#!/bin/bash
#SBATCH --mail-type=ALL
#SBATCH --mail-user=ieva.skarda@york.ac.uk
#SBATCH --time=3:00:00
#SBATCH  --mem=5G
#SBATCH  -o out/out_%j.log
#SBATCH  -e err/err_%j.log
#SBATCH --job-name=LifeSim 
#SBATCH --ntasks=1                             
#SBATCH --cpus-per-task=1                      
#SBATCH --account=che-lifesim-2024
#SBATCH --array=1-2000
Rscript Run_LifeSim.R ${SLURM_ARRAY_TASK_ID}