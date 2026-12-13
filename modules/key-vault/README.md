# Key Vault module

Creates a vault in an existing caller-owned resource group, optionally with a
private endpoint and DNS zone group. Inputs are required and passed by the root;
the central DNS zone, its VNet links and private endpoint subnet are external.
Output `id` is the scope for the workload-identity module's Key Vault role.

For private access, pass the existing `privatelink.vaultcore.azure.net` zone ID
and a private endpoint subnet. Disable the module's zone group if Azure Policy or
another owner manages it; ensure that owner supplies the DNS integration. Link
the zone to client VNets separately. `private_endpoint_subresource_names` must
include `vault` for Key Vault. Private connectivity requires working routes and
DNS as well as RBAC. The module does not write secrets or assign data-plane roles.

Use Azure RBAC for compatibility with the companion workload-identity module.
Purge protection, once enabled, cannot be disabled; soft-delete retention is
set at creation. A destroyed soft-deleted vault can reserve its name. See the
[AzureRM provider documentation](https://registry.terraform.io/providers/hashicorp/azurerm/5.14.0/docs/resources/key_vault).
Review diagnostic settings ownership separately so policy and Terraform do not
manage competing settings. No Azure deployment has been validated.
# Vault-scoped access

`role_assignments` optionally accepts a map of principal IDs, principal types,
and role names, creating an Azure role assignment at the vault scope for each
entry. Vault data-plane RBAC must be enabled. The calling root resolves group
names and controls assignments; other callers may leave the map empty.
