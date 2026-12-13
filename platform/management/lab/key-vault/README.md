# app1 development Key Vault

This root composes resource-group and Key Vault modules in separate state from
the app1 identity. The resource group is owned here; the identity root references
its name as an existing group. Destroy the identity and its role assignment
before destroying this root. Do not use the same resource group in another
Terraform state as a managed resource.

Copy terraform.tfvars.example to ignored terraform.tfvars and replace placeholders
with a unique vault name, existing private endpoint subnet and central DNS zone.
The lab local tfvars targets the Management subscription for testing. Ensure the
central zone is linked to the AKS VNet and the deployer has cross-scope permissions.
If policy owns DNS zone groups, disable this root's zone group and verify policy
integration. Purge protection is irreversible once enabled and keeps the vault
name reserved throughout retention after deletion; see module README before apply.
The root explicitly disables automatic provider purge and automatic recovery.

The root looks up `admin_group_name` as an existing Entra security group and
grants the configured role at the vault scope. The lab selects
`azure_platform_admins` and `Key Vault Administrator`, which grants key, secret
and certificate data-plane operations but not management-plane administration
or permission to create role assignments. The deployment identity needs group
read access in Microsoft Graph and permission to assign Azure roles on the vault.
Role assignments can take time to propagate. Review existing assignments to
avoid creating a duplicate outside this state.

Public network access is temporarily enabled in the local lab inputs for
certificate import, matching the user's portal change. Disable it after a private
access path is available and review the resulting plan. Public access does not
grant data-plane permissions by itself.

```bash
terraform init
terraform validate
terraform plan -out=key-vault.tfplan
terraform show -no-color key-vault.tfplan > key-vault.tfplan.txt
```

Review the plan. After deployment use `terraform output -raw id` as the vault
scope in the separately managed app1 identity root. Secrets themselves must be
created through an authorized private path; do not commit secret values or store
them in tfvars. The CSI SecretProviderClass lives in aks-git-ops.
