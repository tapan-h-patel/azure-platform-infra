# Development AKS deployment

This deployment root calls `modules/aks`; it does not declare Azure resources.
The backend uses its own lab state key. For another customer, update the literal
backend configuration and use a distinct state key and storage boundary.

The root passes AKS behavior settings from tfvars into the module, including
private access, networking, mesh, identity and Gateway API settings. The supplied
values support the agreed lab design. Review interdependent settings
together; changing a flag does not automatically remove related resources.

`admin_group_name` selects an existing Entra security group by its exact display
name; the AzureAD data source supplies its object ID to the AKS module. Ensure
the name is unique in the tenant. The lab input uses `azure_platform_admins`;
confirm it is the intended group before planning. The identity running Terraform
needs permission to read the group in Microsoft Graph. For a service principal,
the AzureAD provider documents `Group.Read.All` or `Directory.Read.All` application
permissions with consent. This lookup does not create an Azure role assignment;
with Azure RBAC enabled, separately configure and verify cluster access roles.

Azure Policy and the Key Vault Secrets Provider add-ons are enabled in lab
tfvars. CSI secret rotation is enabled in the lab with a two-minute polling
interval. Configure vault access and SecretProviderClass separately.

The optional [Argo CD extension](../../../../modules/argocd/README.md) is wired
to the cluster and its existing administrator group. The lab inputs enable it
and select `https://argocd.tpcloudlab.co.uk` as its base URL. The Entra
redirect URI is the same URL with `/auth/callback` appended. The lab uses a
public HTTPS gateway and a local hosts-file entry; gateway resources are managed
separately in `aks-git-ops`. No Git repository connection or initial Application
is created here. The extension and Entra sign-in have been used in the lab;
see the [recreation guide](../../../../docs/argocd-lab-recreation.md) for limits.

For this lab, the ignored local `terraform.tfvars` targets the existing Management
subscription for testing, because separate workload subscriptions are not yet
available. This does not move the subscription. Replace the other example values
with verified inputs before planning. For another deployment, copy
`terraform.tfvars.example` to `terraform.tfvars` and supply that environment's
tenant and subscription. The file is ignored by Git. The example address ranges,
Istio revision and VM size are illustrative; validate region/version support,
quota and all network overlaps. Never use placeholder IDs for deployment.
The lab selects availability zones 1 and 2 for the system pool; verify that the
chosen VM SKU is available in both zones and the region before deployment.
The system pool's max surge is explicit in tfvars; the current lab value is
`10%`, matching the value observed in Azure. Review a fresh plan after changes.
Check managed Istio revision and Kubernetes version compatibility in the target
region with `az aks mesh get-revisions --location <region> -o table`; available
revisions change over time.

The initial lab sets `outbound_type = "loadBalancer"` for AKS-managed outbound
access. It uses a public outbound IP independently of API server visibility.
For future firewall UDR egress, set `outbound_type` to `userDefinedRouting` only
after configuring required routes and firewall access; review the plan and expect
egress IP changes and connection disruption.

The root looks up the existing node subnet in Azure using the subscription,
resource group, VNet and subnet names in tfvars. The network and DNS provider
aliases allow these resources to be in different subscriptions in the configured
tenant. The deployment identity needs Azure read access at those scopes.

The initial lab uses a public AKS API (`private_cluster_enabled = false`), so
no AKS DNS lookup or private-zone role assignment is created.
The node subnet and Entra admin group must be ready. Container Insights is
disabled for the lab; enabling it requires an existing Log Analytics workspace ID.
Managed Prometheus and Grafana are not enabled by this configuration.
To enable a private cluster later, create the AKS API zone, configure its
subscription, resource group and name, then arrange its VNet links. The Key Vault zone
is not an AKS API zone. With AzureRM 5.14.0 this change replaces the AKS
cluster; review a plan and migration approach before applying it.
The deployer needs cross-subscription permissions to create the module's DNS
and subnet role assignments. Private API access and monitoring connectivity
require working network/DNS paths; Gateway resources are in aks-git-ops.

The AKS deployment identity needs permission to create subnet and DNS role
assignments at their actual scopes. Cross-subscription role assignments and
AKS deployment have not yet been verified end to end.

The Key Vault Secrets Provider add-on is enabled independently of a specific
vault. Its vault ID is used by the separately managed workload identity role
assignment; vault name and secret selection belong in the GitOps
SecretProviderClass. Enabling the add-on alone does not grant access.

After configuring and reviewing inputs, run from this directory:

```bash
terraform init
terraform validate
terraform plan -out=aks.tfplan
terraform show -no-color aks.tfplan > aks.tfplan.txt
```

Review the plan before applying it. The lab cluster and Gateway API update were
deployed, but ongoing AzureRM/AzAPI drift and upgrade behavior require further
validation; see [module guidance](../../../../modules/aks/README.md).
