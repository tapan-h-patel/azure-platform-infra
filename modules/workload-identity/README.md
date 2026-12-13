# Workload identity

Creates one user-assigned identity, one federated credential for a Kubernetes
namespace/service account and caller-selected Key Vault role assignments. The
resource group and vault are existing resources. The AKS OIDC issuer URL must
come from the intended deployed cluster; pass the module output directly when
composing in one root, or supply the verified output across state boundaries.

Use `Key Vault Secrets User` for secrets on a vault using Azure RBAC. Supply
only the scopes and roles the workload needs. The deployer must have permission
to create role assignments at each supplied scope; the module does not create
the vault, set its authorization mode or grant itself permissions. The identity
is independent of the AKS control-plane and CSI add-on identities.

In aks-git-ops, create a ServiceAccount matching the exact namespace and name,
and configure the workload and SecretProviderClass to use this identity's
client ID. Configure the necessary workload identity label and CSI settings for
the selected authentication method; do not place credentials or secret values
in manifests. Configure private endpoint DNS/network access if the vault is
private. FIC and RBAC propagation may delay initial access.

Inputs and outputs are defined in variables.tf and outputs.tf. The module does
not deploy Kubernetes objects or an application. See [Microsoft CSI identity
guidance](https://learn.microsoft.com/en-us/azure/aks/csi-secrets-store-identity-access).
