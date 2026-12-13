# app1 development workload identity

This separate state root composes the workload-identity module for app1. It does
not create a resource group, Key Vault, cluster or Kubernetes manifests. Configure
the existing resource group and Key Vault, then supply the exact OIDC URL from
`terraform -chdir=../../aks output -raw oidc_issuer_url` after the AKS root has
been deployed and initialized. This root intentionally does not read AKS state.

The [app1 Key Vault root](../key-vault/README.md) owns the shared app resource
group and vault. After deploying it, use its `terraform output -raw id` as the
`secrets_read.scope` value in this root's tfvars. Destroy this identity root
before deleting the resource group or vault.

Copy terraform.tfvars.example to ignored terraform.tfvars and replace all
placeholders. For the current lab use the Management subscription for identity
deployment; the vault can be in another subscription if access is authorized.
Verify Key Vault uses Azure RBAC, scopes, network connectivity and role-assignment
permissions. The configured namespace/service account must match aks-git-ops.

```bash
terraform init
terraform validate
terraform plan -out=identity.tfplan
terraform show -no-color identity.tfplan > identity.tfplan.txt
```

Review the plan before applying. After deployment, `terraform output -raw client_id`
provides the identity's client ID for GitOps (not a credential). The role grants no
access until Azure processes it; the ServiceAccount, workload and CSI configuration
must also be deployed. See [module guidance](../../../../modules/workload-identity/README.md).
