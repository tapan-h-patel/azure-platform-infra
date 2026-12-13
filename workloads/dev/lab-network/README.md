# Lab virtual network

This root calls the shared resource-group and VNet modules and maintains a
separate state for the lab network. The local ignored `terraform.tfvars` targets
the Management subscription; the example is sanitized for other deployments.
All VNet settings and subnets are inputs. Adjust them for each use of the module.

The example uses one /20 within the agreed workload pool, an AKS node subnet,
and a separate private endpoint subnet. Before applying, confirm the ranges do
not overlap existing VNets, AKS pod/service ranges, or connected networks, and
confirm subnet capacity. The module validates containment and subnet overlap
within this VNet; it does not check other networks.

An empty DNS server list uses Azure-provided DNS. No peering, NSGs, route tables,
private endpoints, firewall or explicit egress are created. The subnets disable
default outbound access; AKS must supply its own egress, such as its configured
load balancer. Other resources need their own outbound solution. Review network
security and connectivity before placing workloads here.

```bash
cd workloads/dev/lab-network
terraform init
terraform validate
terraform plan -out=lab-network.tfplan
terraform show -no-color lab-network.tfplan > lab-network.tfplan.txt
```

After reviewing and applying a plan, use `terraform output virtual_network_id`
in the private DNS root's VNet link inputs, and the `aks` value from
`terraform output -json subnet_ids` for the AKS root's `node_subnet_id`.
These are separate states: update those inputs explicitly. Ensure the DNS
link is managed in one place and review its effect on DNS before linking.

Moving the network to another subscription is not an automatic change of the
input: plan a migration and review dependent resources and state first. For a
different customer configure a separate backend and state key. Do not destroy
the network while AKS, private endpoints, or other dependencies still use it.
