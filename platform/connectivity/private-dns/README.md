# Central private DNS: lab deployment

This root creates a DNS resource group and calls the reusable private DNS zone
module once per configured zone. The current local tfvars targets the Management
subscription for testing. `deployment_subscription_id` selects the subscription
that owns zones and the resource group; the backend block selects the separate
subscription/account holding state. Changing the former does not move resources
or alter the backend. Reusing this root for another customer requires configuring
the backend for that customer and a distinct state key.

The starting inputs include Key Vault, Blob Storage, Container Registry and the
UK South private AKS API zone. The AKS API zone is for the future private cluster;
the current lab AKS API is public. This list covers the currently discussed
services, not every Azure service: add zones for other private endpoints as needed.
For Azure Monitor Private Link, Microsoft documents four additional Monitor,
Log Analytics and agent zones alongside the Blob zone. Add these when configuring
the corresponding private endpoints and records; linking empty zones can affect
existing resolution. See [Azure Monitor private link DNS](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/private-link-configure).

Review the effect of linking any private endpoint zone before its records are
available: a private zone can override public DNS resolution for its namespace.

The same `virtual_network_links` map is applied to every configured zone. Supply
the **real VNet resource IDs**, not subnet IDs, for the workload and any other
client VNets. Add or remove map entries as needed; the sample link is a placeholder.
If individual zones need different VNet sets, compose additional module calls
with separate inputs. DNS links alone do not create private endpoints, routes,
zone groups or records. Link names are scoped to each zone. Central DNS lives
in the zone subscription even when linked VNets are in other subscriptions.

Before deployment, confirm these zones and links are not already owned elsewhere.
The earlier runner-network and ALZ drafts can also create Blob/other private DNS
zones; do not deploy overlapping owners. Assign each private endpoint DNS zone
group to either its endpoint module or Azure Policy, not both. The deploying
identity needs permission to manage zones and link each target VNet.

```bash
terraform init
terraform validate
terraform plan -out=private-dns.tfplan
terraform show -no-color private-dns.tfplan > private-dns.tfplan.txt
```

Fill and review ignored terraform.tfvars before planning. Use the resulting
`terraform output -json zones` to populate the Key Vault root's DNS zone ID;
use the AKS zone ID only when a private cluster is enabled. No automatic
cross-state access is configured.

When the Connectivity subscription becomes available, plan a migration before
changing subscription inputs: existing zones, links and record/zone group owners
must be reconciled, and DNS resolution maintained. Provider changes can result
in replacement; inspect a saved plan and do not apply an unreviewed destroy.
