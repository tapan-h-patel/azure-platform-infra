# Argo CD gateway certificate identity

This separate root calls the reusable workload-identity module. It creates an
identity in the existing AKS resource group and a federated credential for the
`argocd/argocd-tls-sync` service account. The lab inputs grant Key Vault
Certificate User at vault scope, which permits reading the certificate and its
secret/private-key material. Scope is broad across this lab vault; use a
certificate-scoped role or a dedicated vault if appropriate for production.

Inputs are lab-specific; the OIDC issuer changes when the cluster is recreated.
Review the vault, issuer and state key before planning. The deployment identity
needs permission to create managed identities and role assignments. After a
reviewed apply, `terraform output -raw client_id` supplies the Kubernetes
service account and SecretProviderClass placeholders. Never commit a key or PFX.
Destroy the Kubernetes certificate-sync workload before this identity or cluster.
