mock_provider "azurerm" {}

run "assign_vault_administrator" {
  command = plan
  variables {
    role_assignments = {
      admins = {
        principal_id         = "33333333-3333-3333-3333-333333333333"
        principal_type       = "Group"
        role_definition_name = "Key Vault Administrator"
      }
    }
  }
  assert {
    condition     = azurerm_role_assignment.key_vault_access["admins"].role_definition_name == "Key Vault Administrator" && azurerm_role_assignment.key_vault_access["admins"].principal_type == "Group"
    error_message = "The configured group must receive the requested vault role."
  }
}

run "reject_assignments_without_rbac" {
  command = plan
  variables {
    rbac_authorization_enabled = false
    role_assignments = {
      admins = {
        principal_id         = "33333333-3333-3333-3333-333333333333"
        principal_type       = "Group"
        role_definition_name = "Key Vault Administrator"
      }
    }
  }
  expect_failures = [azurerm_key_vault.key_vault]
}

run "private_vault_requires_endpoint" {
  command = plan
  variables {
    public_network_access_enabled  = false
    private_endpoint_enabled       = false
    private_dns_zone_group_enabled = false
  }
  expect_failures = [azurerm_key_vault.key_vault]
}

run "dns_zone_group_requires_zone" {
  command = plan
  variables {
    private_endpoint_enabled       = true
    private_dns_zone_group_enabled = true
    private_dns_zone_id            = ""
  }
  expect_failures = [azurerm_key_vault.key_vault]
}
