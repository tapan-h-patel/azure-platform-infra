# Development AKS deployment

This deployment root calls `modules/aks`; it does not declare Azure resources.
The backend uses its own lab state key. For another customer, update the literal
backend configuration and use a distinct state key and storage boundary.

The root passes AKS behavior settings from tfvars into the module, including
private access, networking, mesh, identity and Gateway API settings. The supplied
values preserve the agreed private lab design. Review interdependent settings
together; changing a flag does not automatically remove related resources.

Azure Policy and the Key Vault Secrets Provider add-ons are enabled in lab
tfvars. Secret rotation is off initially; set its separate flag and polling
interval to enable it. Configure vault access and SecretProviderClass separately.

For this lab, the ignored local `terraform.tfvars` targets the existing Management
subscription for testing, because separate workload subscriptions are not yet
available. This does not move the subscription. Replace the other example values
with verified inputs before planning. For another deployment, copy
`terraform.tfvars.example` to `terraform.tfvars` and supply that environment's
tenant and subscription. The file is ignored by Git. The example address ranges,
Istio revision and VM size are illustrative; validate region/version support,
quota and all network overlaps. Never use placeholder IDs for deployment.

The initial lab sets `outbound_type = "loadBalancer"` for AKS-managed outbound
access. It uses a public outbound IP even though the cluster API is private.
For future firewall UDR egress, set `outbound_type` to `userDefinedRouting` only
after configuring required routes and firewall access; review the plan and expect
egress IP changes and connection disruption.

The initial lab uses a public AKS API (`private_cluster_enabled = false`), so
`private_dns_zone_id` is null and no private-zone role assignment is created.
The node subnet and Entra admin group must be ready. Container Insights is
disabled for the lab; enabling it requires an existing Log Analytics workspace ID.
Managed Prometheus and Grafana are not enabled by this configuration.
To enable a private cluster later, supply the existing centrally owned DNS zone
ID and arrange its VNet links. With AzureRM 5.14.0 this change replaces the AKS
cluster; review a plan and migration approach before applying it.
The deployer needs cross-subscription permissions to create the module's DNS
and subnet role assignments. Private API access and monitoring connectivity
require working network/DNS paths; Gateway resources are in aks-git-ops.

After configuring and reviewing inputs, run from this directory:

```bash
terraform init
terraform validate
terraform plan -out=aks.tfplan
terraform show -no-color aks.tfplan > aks.tfplan.txt
```

Review the plan before applying it. The module and AzureRM/AzAPI coexistence
have not been tested against Azure; see [module guidance](../../../modules/aks/README.md).
