mock_provider "azurerm" {}
mock_provider "azapi" {}

run "container_insights_disabled" {
  command = plan
  variables {
    container_insights_enabled = false
    log_analytics_workspace_id = null
  }
  assert {
    condition     = length(azurerm_kubernetes_cluster.aks.oms_agent) == 0
    error_message = "Disabled Container Insights must not configure an OMS agent."
  }
}

run "container_insights_enabled" {
  command = plan
  variables {
    container_insights_enabled = true
    log_analytics_workspace_id = "/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/rg-monitor/providers/Microsoft.OperationalInsights/workspaces/law-example"
  }
  assert {
    condition     = length(azurerm_kubernetes_cluster.aks.oms_agent) == 1
    error_message = "Enabled Container Insights must configure an OMS agent."
  }
}

run "container_insights_requires_workspace" {
  command = plan
  variables {
    container_insights_enabled = true
    log_analytics_workspace_id = null
  }
  expect_failures = [azurerm_kubernetes_cluster.aks]
}

run "public_cluster_skips_private_dns" {
  command = plan
  variables {
    private_cluster_enabled = false
    private_dns_zone_id     = null
  }
  assert {
    condition     = length(azurerm_role_assignment.private_dns_zone_contributor) == 0
    error_message = "Public clusters must not create a private DNS role assignment."
  }
  assert {
    condition     = azurerm_kubernetes_cluster.aks.azure_policy_enabled && length(azurerm_kubernetes_cluster.aks.key_vault_secrets_provider) == 1
    error_message = "The selected lab add-ons must be enabled."
  }
}

run "optional_addons_can_be_disabled" {
  command = plan
  variables {
    private_cluster_enabled            = false
    private_dns_zone_id                = null
    azure_policy_enabled               = false
    key_vault_secrets_provider_enabled = false
  }
  assert {
    condition     = !azurerm_kubernetes_cluster.aks.azure_policy_enabled && length(azurerm_kubernetes_cluster.aks.key_vault_secrets_provider) == 0
    error_message = "Both add-ons must be configurable by the caller."
  }
}

run "private_cluster_uses_central_zone" {
  command = plan
  variables {
    private_cluster_enabled = true
    private_dns_zone_id     = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.uksouth.azmk8s.io"
  }
  assert {
    condition     = length(azurerm_role_assignment.private_dns_zone_contributor) == 1
    error_message = "Private clusters require the DNS zone role assignment."
  }
  assert {
    condition     = azurerm_kubernetes_cluster.aks.private_dns_zone_id == var.private_dns_zone_id
    error_message = "The private cluster must use the supplied central zone."
  }
}

run "private_cluster_requires_zone" {
  command = plan
  variables {
    private_cluster_enabled = true
    private_dns_zone_id     = null
  }
  expect_failures = [azurerm_kubernetes_cluster.aks]
}
