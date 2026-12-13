# Development workloads

Azure infrastructure configurations for development workloads, organized by application or service as needed.

The current lab calling roots are under [Management](../../platform/management/lab/README.md).
The earlier roots here are retained for reference and share the same state keys.
Reusable code belongs in modules; Kubernetes manifests belong in aks-git-ops and application source in app1.
# Lab network

The [lab network](../../platform/management/lab/network/README.md) root creates a dedicated lab VNet and
subnets by calling the reusable VNet module. It uses a separate state.
Navigation placeholder only. This folder does not define a Terraform root, backend, state boundary, or deployment. Add those deliberately when implementation begins. Reusable code belongs in modules; Kubernetes manifests belong in aks-git-ops and application source in app1.
