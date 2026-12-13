# Management subscription lab

These independent Terraform roots compose reusable modules for the temporary lab:

- [network](network/README.md): VNet and subnets.
- [private-dns](private-dns/README.md): private DNS zones and VNet links.
- [aks](aks/README.md): AKS cluster.
- [key-vault](key-vault/README.md): app1 Key Vault and its resource group.
- [identity](identity/README.md): app1 workload identity and federation.
- [gateway-identity](gateway-identity/README.md): Argo CD gateway certificate identity.

Each root has its own backend key and ignored `terraform.tfvars`. These roots
pin Terraform CLI to 1.17.3; install that version for these lab roots. The new
paths retain the exact keys used by the earlier roots, so an existing remote state can
be read without migration. The former configurations remain as a reference to
preserve local work, but each pair represents the same deployment and state:
use only the roots under this directory going forward. Never run them concurrently
or change one copy while treating the other as a separate deployment.

Initialize each new directory normally (`terraform init`); do not copy its
`.terraform` directory, use `-migrate-state`, or change backend keys as part of
this relocation. Before applying, check the selected subscription and `terraform
state list`, then review a new plan. Changing a key or subscription requires a
separate, reviewed migration strategy. This relocation does not deploy resources.

Deploy prerequisites in dependency order: network and DNS, then AKS and vault,
then identity after the cluster OIDC issuer and vault are available. AKS looks
up the subnet and, for private clusters, DNS zone in Azure using subscription
and resource names supplied through its inputs.
Review DNS zone ownership and resolution before linking. Decommission dependent
resources before their prerequisites.
