# The-Structure-of-Reasons-and-Anchoring-Effects
Code and supplementary material for "The Structure of Reasons and Anchoring Effects". The project develops an agent-based model of Bayesian belief formation, representing reasons as vectors in a multi-dimensional belief space, to investigate consensus formation, structural anchoring, selective reason acceptance, and forgetting.

The implementation of the present model partly builds on code from the `soundChangeR` project, on whose model development I also worked (see https://github.com/IPS-LMU/soundChangeR)

## Structur
- the main-branch the folder `R_code_main_model` with the code of the model considered in the main text, a `running skript`, and the `supplementary material` document that accompines the main paper
- the branch `supplementary-material-code` contains 2 further folders for the models to conduct the further simulations considered in the supplementary material 
- a detailed parameter description specifiying the `running skript` is provided below

## Installation
As in the `soundChangeR` project the following R packages are required. Make sure you have installed them before running the 
```
install.packages("devtools")
install.packages("BiocManager")
BiocManager::install("Biobase")
BiocManager::install("NMF")
```

# Load the model
The folder R_code_main_model contains the R package, including the model functions (R/), package metadata (DESCRIPTION), and namespace declarations (NAMESPACE).

To load the model, download or clone this repository, set your working directory to the repository's root directory, and run:
`devtools::load_all("R_code_main_model")`
If sucessful, you should see `Loading soundChangeR` in your R console.


## Parameter Description


