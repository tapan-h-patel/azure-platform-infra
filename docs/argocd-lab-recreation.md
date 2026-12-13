# Recreate the AKS Argo CD lab

This guide recreates the current lab: AKS with managed Istio and Gateway API,
the Azure-managed Argo CD extension with Microsoft Entra SSO, and a public HTTPS
gateway using a wildcard certificate stored in Azure Key Vault. Terraform lives
in `azure-platform-infra`; Kubernetes manifests live in `aks-git-ops`.

The browser-to-gateway connection and the Argo CD server's TLS endpoint were
verified in the lab, and Entra SSO was used successfully. An Istio
`BackendTLSPolicy` is configured, but its enforcement by the ingress gateway
has **not** been established: an invalid-hostname test still reached the backend.
Do not treat the gateway-to-server hop as verified end-to-end TLS. Microsoft
documentation also differs on support for the Istio add-on with Gateway API;
confirm support for the selected versions before production use.

The public gateway makes the Argo CD UI internet reachable and creates billed
Azure resources. The Argo CD local admin account remains enabled. The current
installation does not register `aks-git-ops` as an Argo CD Application; these
manifests are initially applied with `kubectl`.

## Prerequisites

- An Azure tenant and subscription, Azure CLI signed in, and rights to create
  the Azure resources and role assignments in the selected scopes.
- Rights to create Entra application registrations, service principals and
  federated credentials; rights to read the existing Entra security group; and
  rights to create Kubernetes cluster extensions. `azure_platform_admins` is
  the lab group, and the intended administrator must be a member.
- Terraform CLI `1.17.3`, AzureRM `5.14.0`, AzureAD `3.9.0`, AzAPI `2.14.0`,
  `kubectl`, `kubelogin`, OpenSSL and access to both repositories. The examples
  use WSL Ubuntu and shell commands. Configure the Terraform backends and unique
  state keys for the target tenant before initialization. Never share state
  between unrelated deployments.
- An RBAC-enabled Key Vault, an AKS-compatible VNet/subnet, and state storage.
  The roots in this repository can provision the VNet, private DNS and vault.
  Allow their dependent resources to finish before deploying the cluster.
- A valid PFX or PEM for `*.tpcloudlab.co.uk`, including its private key and
  certificate chain. For a new customer, choose a matching hostname and
  certificate. Keep the PFX, private key and passwords out of Git and Terraform
  state. The identity reading the certificate must be permitted to export its
  secret portion, and Key Vault networking must allow the AKS CSI driver access.
- Network access to the Key Vault for the certificate import. The current lab
  temporarily enables its public endpoint for that operation; restore private
  access only after an authorized private path is ready.

The lab uses Management subscription `362fd75d-bba6-4016-9df8-e2f783081d58`,
UK South, VNet `vnet-azlab-dev-uks-001` and node subnet `snet-aks`. The AKS
API is public and AKS uses a public load balancer for outbound access. All
names, subscriptions, address ranges, backend settings and versions must be
reviewed for the target deployment; local `terraform.tfvars` files are ignored
and are not distributed by Git.

## 1. Deploy the network, private DNS and Key Vault

In `azure-platform-infra`, configure the following roots from their sanitized
`terraform.tfvars.example` files and apply them in order. Each root has its own
backend and state. Run `terraform init`, review `terraform plan`, then apply the
reviewed plan in each directory:

1. `platform/management/lab/network`: create the VNet and subnets, including
   an AKS node subnet and a private endpoint subnet. The lab uses VNet
   `10.224.0.0/12`, node subnet `10.224.0.0/16` and private endpoint subnet
   `10.225.0.0/24`. Confirm no overlap with connected networks, pod or service
   CIDRs. The root also defines an ingress subnet; the current public Istio
   gateway uses an automatically managed service, not that subnet.
2. `platform/management/lab/private-dns`: create and link the Key Vault Private
   Link zone `privatelink.vaultcore.azure.net` to the client VNet. Coordinate
   ownership of zones and links with any existing platform deployment.
3. `platform/management/lab/key-vault`: create the RBAC-enabled vault and
   private endpoint, pass the subnet and DNS zone IDs, and assign the chosen
   Entra group the `Key Vault Administrator` data-plane role. The deployment
   principal must be allowed to create the role assignment. For the temporary
   public certificate import, configure `public_network_access_enabled = true`;
   plan a return to private-only access once a private administration path exists.

The lab vault is `kv-app1-dev-example001`. The vault's data-plane RBAC is
separate from Azure resource management permissions. Azure role propagation can
take time.

## 2. Import the certificate and its public chain

Run these commands from a machine allowed to reach the vault. Substitute the
PFX path and vault name. For a password-protected PFX, the password is entered
without echoing; it may briefly be visible to other processes as a CLI argument.

```bash
VAULT_NAME="kv-app1-dev-example001"
CERT_NAME="wildcard-tpcloudlab-co-uk"
CERT_FILE="/path/outside/git/wildcard.pfx"

read -rsp 'PFX password: ' PFX_PASSWORD; echo
az keyvault certificate import --vault-name "$VAULT_NAME" --name "$CERT_NAME" \
  --file "$CERT_FILE" --password "$PFX_PASSWORD"
unset PFX_PASSWORD
```

Omit the password argument for an unencrypted file. The lab PFX used legacy
encryption, so `-legacy` was needed for OpenSSL 3. Extract only public
certificates and build the public full chain; the first certificate in this
specific PFX chain is the leaf, followed by the issuing and cross-signed CAs:

```bash
az keyvault certificate download --vault-name "$VAULT_NAME" --name "$CERT_NAME" \
  --encoding PEM --file /tmp/tpcloudlab-public-cert.pem
openssl pkcs12 -legacy -in "$CERT_FILE" -cacerts -nokeys \
  -out /tmp/tpcloudlab-pfx-certs.pem
openssl crl2pkcs7 -nocrl -certfile /tmp/tpcloudlab-pfx-certs.pem \
  | openssl pkcs7 -print_certs \
  | awk '/-----BEGIN CERTIFICATE-----/ {n++; keep=(n>1)}
         keep {print}
         /-----END CERTIFICATE-----/ {keep=0}' \
  > /tmp/argocd-backend-ca.pem
cat /tmp/tpcloudlab-public-cert.pem /tmp/argocd-backend-ca.pem \
  > /tmp/tpcloudlab-fullchain.pem
az keyvault secret set --vault-name "$VAULT_NAME" \
  --name tpcloudlab-public-fullchain --file /tmp/tpcloudlab-fullchain.pem \
  --query id -o tsv
```

Certificate chains differ: inspect the public subjects and ordering for a new
PFX rather than assuming the lab's first-certificate ordering. Use only the
issuing CA chain in the backend trust ConfigMap. The full-chain secret contains
public certificates; the Key Vault certificate's separate secret contains the
private key. The certificate role and private-key exportability are required.

## 3. Deploy AKS and bootstrap the Argo CD extension

Configure `platform/management/lab/aks/terraform.tfvars`. For the current lab:

- Select the existing subnet by subscription, resource group, VNet and subnet
  name. The root resolves the subnet with an AzureRM data source.
- Set `private_cluster_enabled = false`, Azure CNI Overlay/Cilium,
  `outbound_type = "loadBalancer"`, distinct pod/service CIDRs and appropriate
  node pool settings. The current system pool uses zones 1 and 2. Check VM SKU,
  quota and region support.
- Select a supported Kubernetes version and managed Istio revision. The lab used
  Kubernetes `1.36` and `asm-1-31`; available revisions change by region:

  ```bash
  az aks mesh get-revisions --location uksouth -o table
  ```

- Enable OIDC issuer, workload identity, Azure Policy and the Key Vault Secrets
  Provider. Set `key_vault_secret_rotation_enabled = true` and polling interval
  `"2m"`. Container Insights is disabled in the lab. Configure Entra + Azure
  RBAC and provide the existing `admin_group_name`.
- Set `argocd_enabled = true`, `argocd_server_insecure = false` and
  `argocd_url = "https://argocd.tpcloudlab.co.uk"`. The extension module
  creates the Entra app and enterprise application, maps the admin group to
  Argo CD's admin role, and configures a federated credential for
  `argocd/argocd-server`. Its redirect URI is the base URL plus `/auth/callback`.
  It also creates a separate repo-server managed identity and FIC. Provision
  separate repository/registry permissions if needed; none are granted here.

The module installs Gateway API CRDs through an AzAPI update after AKS creation
and creates the Microsoft Argo CD extension. Review the plan carefully,
especially changes to existing clusters:

```bash
cd /mnt/c/github-repos/azure-platform-infra/platform/management/lab/aks
terraform init
terraform plan -out=aks.tfplan
terraform show -no-color aks.tfplan
terraform apply aks.tfplan
```

Record `terraform output -raw oidc_issuer_url`; it is unique to the cluster and
must be updated if the cluster is recreated. The Entra group lookup and extension
do not create Azure RBAC assignments granting users `kubectl` access: configure
the necessary AKS cluster-user and Kubernetes authorization roles separately.

## 4. Create the certificate-sync workload identity

Configure `platform/management/lab/gateway-identity/terraform.tfvars`: set the
deployed cluster's OIDC issuer, the vault resource ID, identity resource group,
and the Kubernetes service-account subject `argocd/argocd-tls-sync`. The lab
uses `Key Vault Certificate User` at the vault scope. This grants read access to
certificate contents and their secret portion across that vault; reduce scope
or use a dedicated vault when appropriate.

```bash
cd /mnt/c/github-repos/azure-platform-infra/platform/management/lab/gateway-identity
terraform init
terraform plan -out=gateway-identity.tfplan
terraform show -no-color gateway-identity.tfplan
terraform apply gateway-identity.tfplan
terraform output -raw client_id
```

In `aks-git-ops/argocd/gateway`, update the client ID in both
`service-account.yaml` and `secret-provider-class.yaml`, plus the vault name,
tenant, certificate names and hostname for the target environment. These IDs
are deployment-specific and change when resources are recreated.

## 5. Connect kubectl and prepare gateway TLS

Obtain user credentials for the cluster; do not use local admin credentials.
The account must have both permission to retrieve kubeconfig and sufficient
Kubernetes permissions to create the resources:

```bash
az aks get-credentials --resource-group rg-aks-example-dev-uks-001 \
  --name aks-example-dev-uks-001
```

The `aks-git-ops` gateway configuration uses a CSI sync Deployment and
`SecretProviderClass`. It reads the private-key-bearing certificate secret and
the separate public full chain from Key Vault, creating two Kubernetes TLS
Secrets: `argocd-gateway-tls` and `argocd-server-tls`. Argo CD uses the latter
for its server endpoint. These Kubernetes Secrets contain the wildcard private
key: restrict Kubernetes RBAC and protect cluster secret storage.

Create a ConfigMap manifest containing **only the public issuing CA bundle**:

```bash
cd /mnt/c/github-repos/aks-git-ops
kubectl -n argocd create configmap argocd-server-ca-cert \
  --from-file=ca.crt=/tmp/argocd-backend-ca.pem \
  --dry-run=client -o yaml > argocd/gateway/backend-ca-configmap.yaml
```

Apply the certificate-sync objects and CA ConfigMap first. Keep the sync pod
running: CSI Secret synchronization depends on a pod mounting the volume.

```bash
kubectl apply -f argocd/gateway/service-account.yaml \
  -f argocd/gateway/secret-provider-class.yaml \
  -f argocd/gateway/tls-sync.yaml \
  -f argocd/gateway/backend-ca-configmap.yaml
kubectl -n argocd rollout status deployment/argocd-tls-sync --timeout=180s
```

In this lab Argo CD had started with its generated self-signed certificate;
after the synced server Secret was created, a rollout restart made it load the
Key Vault certificate:

```bash
kubectl -n argocd rollout restart deployment/argocd-server
kubectl -n argocd rollout status deployment/argocd-server --timeout=180s
```

## 6. Create the external gateway and route

The prepared manifests use GatewayClass `istio`, HTTPS port 443 and host
`argocd.tpcloudlab.co.uk`. The Gateway terminates TLS with
`argocd-gateway-tls`. The `BackendTLSPolicy` references the CA ConfigMap and
the same hostname for the Argo CD backend. Argo CD remains TLS-enabled. The
backend policy's enforcement by the ingress proxy is the unresolved limitation
noted at the beginning of this guide.

```bash
kubectl apply -f argocd/gateway/backend-tls-policy.yaml
kubectl apply -f argocd/gateway/gateway.yaml
kubectl -n argocd wait --for=condition=Programmed gateway/argocd-external --timeout=300s
kubectl apply -f argocd/gateway/route.yaml
kubectl -n argocd get gateway argocd-external
```

Use the assigned external IP to resolve the chosen hostname. For the lab, add
the following to the Windows hosts file as Administrator, replacing the IP if
the Gateway has been recreated:

```text
4.234.250.183  argocd.tpcloudlab.co.uk
```

Open `https://argocd.tpcloudlab.co.uk` and sign in with Entra. The selected
group must be present in the user's token and the Argo CD RBAC mapping. The
hosts file is local to that computer; use managed DNS for broader access.

## Ongoing operation

- Commit the reviewed manifests and Terraform configuration through the normal
  pull-request process; the local branches and ignored tfvars are not a backup.
- Renew the Key Vault certificate before expiry. Update the separate public
  `tpcloudlab-public-fullchain` secret and CA ConfigMap if the chain changes;
  CSI rotation polls every two minutes. Ensure both Kubernetes TLS Secrets and
  the server/gateway use the renewed certificate.
- The wildcard private key is shared by both TLS Secrets. Restrict access and
  consider dedicated certificates for separate security boundaries.
- The GitOps repository connection, first Application, backend TLS enforcement,
  production ingress controls and local-admin recovery policy remain to be
  completed. Review resources and dependencies before tearing down the lab.
