# Private DNS zone

Creates one Azure Private DNS zone and zero or more VNet links. The caller
supplies the existing resource group, DNS name, tags and link configuration.
Links can point to VNets in other subscriptions when the deploying identity has
the required access. The module does not create VNets, private endpoints, DNS
records or private endpoint DNS zone groups.

For private endpoint zones, use resolution-only links (`registration_enabled =
false`). `Default` does not fall back to public DNS after an NXDOMAIN response;
`NxDomainRedirect` changes fallback behavior and should be chosen deliberately.
The target DNS zone and each VNet link must have a single Terraform/policy owner.
Do not create another zone with the same name and link it to the same VNet.

Outputs provide zone IDs for private endpoint DNS zone groups and the AKS private
API DNS input. Confirm DNS resolution, routes and private endpoint approval
separately. [Microsoft DNS guidance](https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns-integration).
