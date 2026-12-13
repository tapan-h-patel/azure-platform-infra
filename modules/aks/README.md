# Private AKS module

Creates a dedicated resource group through the resource-group module, a
user-assigned control-plane identity, scoped subnet/DNS role assignments and a
private AKS cluster. The lab selects Azure CNI Overlay, Cilium, load balancer egress,
managed Istio and OIDC/workload identity. Container Insights is disabled in the
initial lab. Local accounts
are disabled. All inputs, including pool sizing, network CIDRs and versions,
are defined in variables.tf. Pass them through the calling root's tfvars.

`azure_policy_enabled` controls the Azure Policy add-on. Policy assignments and
their audit/deny effects are managed separately; enabling the add-on alone does
not choose assignments. `key_vault_secrets_provider_enabled` controls the Azure
Key Vault Secrets Provider CSI add-on. Secret rotation is separately configurable;
the lab enables it with a two-minute interval. To consume a vault,
configure identity/permissions, networking and a SecretProviderClass separately
in the appropriate platform and aks-git-ops configurations. The add-on alone
does not grant access to a vault or mount any secrets.

These behaviors are selected explicitly by the calling root, rather than fixed
inside this module. Provider versions, Terraform resource types, references
between resources and dependency ordering remain implementation details. The
module still creates a user-assigned control-plane identity, DNS/subnet role
assignments, the Entra block and an AzAPI Gateway update;
changing their associated flags or types must be compatible with those resources.
The private DNS role assignment is created only for a private cluster; supply
the existing central zone ID when enabled. A public cluster can use a null zone
ID. Choosing a system-assigned identity does not automatically remove the
user-assigned identity resources. For a
fixed-size node pool, set autoscaling false and supply system_pool_node_count.
`system_pool_max_surge` explicitly configures the node pool's rolling-upgrade
surge; the lab selects the existing Azure value `10%`. AzureRM 5.14 does not
expose `max_unavailable` in this block. Review plans for other upgrade-setting
changes before applying.

`container_insights_enabled` controls the Container Insights add-on. When true,
provide an existing `log_analytics_workspace_id`; when false it may be null.
This module does not create the workspace or enable managed Prometheus or Grafana.
Disabling the add-on stops its log collection; existing workspace data follows
its retention policy. Review a plan before changing a deployed cluster.

The subnet and, when private access is enabled, the central private DNS zone and
its VNet links are owned externally. Changing `private_cluster_enabled` or the
zone ID forces cluster replacement with the pinned AzureRM 5.14.0 provider.
The lab uses AKS-managed load balancer egress, which uses a public outbound IP;
this is separate from the private API endpoint. For a later switch to UDR,
the network owner must provide routes and firewall rules before the change.
Ensure routing, AKS egress, DNS resolution, workspace private
ingestion and cross-subscription role-assignment permissions are ready. Assess
whether existing VNet-link ownership needs additional permissions. Role
propagation can delay cluster creation. Verify CIDR overlap with connected
networks outside Terraform; this module cannot inspect every external range.

AzureRM 5.14 does not expose managed Gateway API installation. An AzAPI update
sets ingressProfile.gatewayAPI to Standard after cluster creation. AzureRM and
AzAPI touch the same resource: test updates, drift and provider interactions
before production. Verify Istio/Kubernetes version compatibility in the target
region. Microsoft documentation differs on Istio Gateway API ingress support.
Gateway/HTTPRoute and NetworkPolicy manifests belong in aks-git-ops; this module
does not create public or private application gateways by itself.

Changing outbound_type later can disrupt existing connections and change the
egress IP. Review the Terraform plan, firewall rules and allowlists before a
planned migration: [AKS outbound migration guidance](https://learn.microsoft.com/en-us/azure/aks/egress-outboundtype).

Root modules must pin both providers. The module has not been deployed to Azure;
validate private API access, routing, monitoring and Gateway API end-to-end.

References: [Managed Gateway API](https://learn.microsoft.com/en-us/azure/aks/managed-gateway-api),
[Istio Gateway API](https://learn.microsoft.com/en-us/azure/aks/istio-gateway-api),
[Istio limitations](https://learn.microsoft.com/en-us/azure/aks/istio-about).
# aks module

Placeholder for reusable Azure aks infrastructure. Resources, inputs, and outputs will be added during implementation.
