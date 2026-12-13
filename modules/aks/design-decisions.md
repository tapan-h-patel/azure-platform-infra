# AKS module network decisions

These are design decisions, not deployed resources.

- Pod networking: Azure CNI Overlay, selected by the user.
- Private API DNS when enabled: centrally managed private DNS zone in the Connectivity
  subscription. Plan a user-assigned identity and required zone permissions;
  the central zone and VNet links have a single external owner.
- Outbound traffic: initially AKS-managed load balancer egress for the lab;
  user-defined routing through the hub firewall is a future option. The network
  owner must provide the route, firewall rules and permitted AKS dependencies
  before switching to UDR.
- Application ingress: support both private and public Gateway API gateways.
  Their Kubernetes Gateway and route manifests belong in aks-git-ops; gateway
  support remains subject to the documented AKS/Istio support ambiguity.
- Data plane and network policy engine: Azure CNI powered by Cilium. Kubernetes
  NetworkPolicy manifests belong in aks-git-ops; choosing the engine does not
  itself create policy rules.
- Node subnet: an existing subnet supplied by the networking deployment. The
  AKS module accepts its resource ID and does not create or own the subnet.
- Pod CIDR, service CIDR and DNS service IP: required per-cluster inputs from
  the IP plan. Validate the values and check overlap against VNet, on-premises
  and other connected ranges before deployment; do not hard-code lab defaults.
- Identity: the AKS module creates a user-assigned control-plane identity and
  the required role assignments on the existing subnet and central private DNS
  zone. Cross-subscription permissions and propagation must be accounted for.
- Resource group: the AKS module calls the existing reusable resource-group
  module to create a dedicated cluster resource group. Its name, location and
  tags are deployment inputs.
- Initial node pools: one system pool that may run lab applications. Node size,
  count and scaling are configurable; a separate user pool can be added later.
- Cluster authentication: Microsoft Entra integration with Azure RBAC; disable
  local accounts. Plan an independently managed recovery access path and test
  authorized private API access before declaring the cluster operational.
- AKS administrators: accept an existing Entra administrator group ID as input;
  group membership and lifecycle are managed outside the AKS module.
- System pool scaling: autoscaling enabled with configurable minimum and maximum
  node counts. Validate capacity and region/SKU support at deployment time.
- Availability zones: configurable per deployment; validate region, VM SKU and
  chosen pool capacity before relying on zonal resilience.
- Kubernetes version and managed Istio revision: explicit deployment inputs.
  Verify their compatibility with each other, managed Gateway API and the target
  region before deployment and during upgrades.
- Enable the AKS OIDC issuer and Microsoft Entra Workload ID. Application
  identities, federated credentials and service-account manifests are separate.
- Monitoring: Container Insights is optional and disabled for the initial lab
  to limit cost. If enabled, supply an existing Log Analytics workspace ID.
  Private monitoring connectivity remains an external prerequisite.
- Initial lab cluster API is public at the user's request; private access and
  central DNS are a future option that requires cluster replacement with the
  pinned provider. Managed Istio and Gateway API remain to validate in Azure.
