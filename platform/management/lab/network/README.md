# Lab virtual network

This root calls the shared resource-group and VNet modules and maintains a
separate state for the lab network. The local ignored `terraform.tfvars` targets
the Management subscription; the example is sanitized for other deployments.
All VNet settings and subnets are inputs. Adjust them for each use of the module.

The lab inputs use 10.224.0.0/12, outside the earlier 10.64.0.0/12 platform
address-plan baseline. They allocate a /16 AKS node subnet, a /24 private
endpoint subnet and a /23 ingress subnet (507 usable Azure addresses). Before applying, confirm the ranges do
not overlap existing VNets, AKS pod/service ranges, or connected networks, and
confirm subnet capacity. The module validates containment and subnet overlap
within this VNet; it does not check other networks.

An empty DNS server list uses Azure-provided DNS. No peering, NSGs, route tables,
private endpoints, firewall or explicit egress are created. The subnets disable
default outbound access; AKS must supply its own egress, such as its configured
load balancer. Other resources need their own outbound solution. Review network
security and connectivity before placing workloads here.

```bash
cd platform/management/lab/network
terraform init
terraform validate
terraform plan -out=lab-network.tfplan
terraform show -no-color lab-network.tfplan > lab-network.tfplan.txt
```

After reviewing and applying a plan, use `terraform output virtual_network_id`
in the private DNS root's VNet link inputs. The AKS root looks up the subnet
using its subscription, resource group, VNet and subnet names.
These are separate states: update those inputs explicitly. Ensure the DNS
link is managed in one place and review its effect on DNS before linking.

Moving the network to another subscription is not an automatic change of the
input: plan a migration and review dependent resources and state first. For a
different customer configure a separate backend and state key. Do not destroy
the network while AKS, private endpoints, or other dependencies still use it.
