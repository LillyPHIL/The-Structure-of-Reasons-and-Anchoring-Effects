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
If sucessful, you should see `Loading VectorABM` in your R console.


## Parameter Description

The simulation parameters are specified in `run_demo_simulations.R`. Since the model builds on a modified version of the `soundChangeR` package, some parameters are inherited from the original implementation and are not relevant to the present model.

### Model Configuration

| Parameter | Demo value | Description |
|---|---|---|
| `memoryIntakeStrategy` | `"mahalanobisDistance"` | Determines the reason acceptance strategy. `"acceptAll"` permits unrestricted reason acceptance, whereas `"mahalanobisDistance"` requires compatibility with the agent's existing reason structure. |
| `mahalanobisProbThreshold` | `0.3` | Determines the compatibility threshold *t*, where *t* = 1 - `mahalanobisProbThreshold`. Lower parameter values correspond to more selective reason acceptance. |
| `forgettingRate` | `1` | Controls the probability of forgetting. A value of `1` ensures that forgetting occurs whenever a new reason is accepted; For the robustness analysis without forgetting please use a `forgettingRate` of 0. |
| `GMMproduction` | `FALSE` | When set to `FALSE`, agents share existing reasons from their memories rather than generating new reasons. |
| `pairwiseInteractions` | `FALSE` | Determines whether communication is pairwise or whether a reason is shared with all other agents. For the present model, set this parameter to `FALSE`. |

### Initial Population and Reason Structures

The initial population and reason structures are generated in `R_code_main_model/R/generate_data.R`.

| Variable | Value | Description |
|---|---|---|
| `n_agents` | `20` | Number of agents in the population. |
| `M` | `20` | Number of reasons initially stored in each agent's memory. |

The population consists of two equally sized subgroups. Agents in one subgroup initially store predominantly pro reasons, while agents in the other subgroup initially store predominantly contra reasons. At the population level, the initial proportions of pro and contra reasons are equal.

### Anchoring Interventions for forced reason polariity

| Parameter | Demo value | Description |
|---|---|---|
| `forced_interval` | `c(0,0)` | Communication steps during which the polarity of shared reasons is controlled. Both endpoints are included.|
| `forced_token_type` | `"pro"` | Polarity of the reasons shared during the specified interval. Set to `"pro"` or `"contra"`. |

During the intervention, the randomly selected reason is shared unchanged if it has the specified polarity. Otherwise, its vector is multiplied by −1, reversing its polarity. For simulations without an anchoring intervention, set `forced_interval = c(0, 0)` and `forced_token_type = ""`.

### Simulation Settings

| Parameter | Demo value | Description |
|---|---|---|
| `runs` | `200` | Number of simulation runs. |
| `nrOfSnapshots` | `300` | Number of snapshots at which the state of the population is saved. |
| `interactionsPerSnapshot` | `1` | Number of communication steps between consecutive snapshots. |
| `rootLogDir` | User-defined | Directory in which simulation outputs are stored. |

The total number of communication steps per simulation run is given by `nrOfSnapshots * interactionsPerSnapshot`.

### Input Data Structure

The following parameters specify the column names of the automatically generated input data and should remain unchanged unless the input data structure is modified.

| Parameter | Value | Description |
|---|---|---|
| `speaker` | `"Agent_ID"` | Agent identifier. |
| `group` | `"Subgroup"` | Subgroup membership. |
| `features` | `c("P1", "P2")` | Dimensions of the reason space. |
| `word` | `"Argument_Type"` | Auxiliary classification variable inherited from the original implementation. |
| `phoneme` | `"Argument_Type2"` | Auxiliary classification variable inherited from the original implementation. |

### Inherited Parameters

The remaining parameters are inherited from the original soundChangeR implementation. They relate to population bootstrapping, memory expansion, classification, resampling, and Gaussian mixture modelling. These parameters should be retained at the settings specified in run_demo_simulations.R when reproducing the present model. However, some of these parameters may offer interesting avenues for further model extensions, for instance, by allowing for changes in agents' memory capacities or the generation of new reasons during communication.

