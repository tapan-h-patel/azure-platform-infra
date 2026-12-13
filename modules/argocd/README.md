# Argo CD AKS extension

This module provisions the Azure Argo CD cluster extension, an Entra application
and service principal for OIDC, federated credentials for the Argo CD server,
and a managed identity with a repo-server federated credential. It enables
workload identity and maps the supplied Entra group ID to the Argo CD admin
role. Redis HA is disabled for the single-node lab. No credentials are written
to Git. The workload identity is not given access to a registry or Git repository;
add scoped permissions separately when required.

The caller must provide an HTTPS base URL; the application redirect is its
`/auth/callback` path. The AKS OIDC issuer and workload identity must be enabled,
and the extension installs to its default `argocd` namespace. The identity
running Terraform needs rights to create application registrations, federated
credentials, managed identities and cluster extensions, including directory
permissions. The configured Entra group must contain the intended admins.

This configuration uses the managed extension's documented settings. The lab
extension and Entra sign-in have been deployed; backend TLS enforcement remains
unverified. Verify extension availability, Graph
permissions, group claims, federation, URL reachability, TLS and SSO before
relying on it. The default local Argo CD admin remains available; disable it
only after confirming Entra access and a recovery method. The extension does not
create ingress or a GitOps Application. Define the repository connection and
initial Argo CD Application separately; do not store credentials in tfvars.

The managed extension owns its ConfigMaps. Change settings through this module
instead of editing them directly. See [Microsoft's extension tutorial](https://learn.microsoft.com/en-us/azure/azure-arc/kubernetes/tutorial-use-gitops-argocd)
and [Argo CD's Entra OIDC guide](https://argo-cd.readthedocs.io/en/stable/operator-manual/user-management/microsoft/).

`server_insecure` controls Argo CD's internal HTTP mode. When enabled, TLS must
terminate at a trusted gateway; traffic from gateway to Argo CD is unencrypted.
The lab keeps it false because TLS is required on the gateway-to-server hop.
Review this tradeoff before enabling insecure mode in any environment.
