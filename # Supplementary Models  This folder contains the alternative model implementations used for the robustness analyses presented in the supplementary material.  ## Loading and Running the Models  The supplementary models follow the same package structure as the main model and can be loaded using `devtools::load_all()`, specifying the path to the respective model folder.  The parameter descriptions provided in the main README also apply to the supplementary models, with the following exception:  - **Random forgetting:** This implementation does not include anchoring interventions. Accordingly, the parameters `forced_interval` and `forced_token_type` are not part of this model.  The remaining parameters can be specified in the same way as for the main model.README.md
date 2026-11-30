# Supplementary Models

This folder contains the alternative model implementations used for the robustness analyses presented in the supplementary material.

## Loading and Running the Models

The supplementary models follow the same package structure as the main model and can be loaded using `devtools::load_all()`, specifying the path to the respective model folder.

The parameter descriptions provided in the main README also apply to the supplementary models, with the following exception:

- **Random forgetting:** This implementation does not include anchoring interventions. Accordingly, the parameters `forced_interval` and `forced_token_type` are not part of this model.
  
-  **Strength-based sharing:** This implementation includes the additional parameter `sharing_thr` (default: `0`). A reason is eligible for sharing only if the absolute mean of its vector components exceeds this threshold. Higher values restrict sharing to reasons with a stronger overall polarity.

The remaining parameters can be specified in the same way as for the main model.
