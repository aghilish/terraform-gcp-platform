# IAM Module - Service Accounts and Workload Identity

# Service Accounts
resource "google_service_account" "service_accounts" {
  for_each = { for sa in var.service_accounts : sa.account_id => sa }

  account_id   = "${each.value.account_id}-${var.environment}"
  project      = var.project_id
  display_name = each.value.display_name
  description  = "Managed by Terraform for ${var.environment}"
}

# IAM Member bindings for service accounts
resource "google_project_iam_member" "service_account_roles" {
  for_each = {
    for binding in flatten([
      for sa in var.service_accounts : [
        for role in sa.roles : {
          key        = "${sa.account_id}-${role}"
          account_id = sa.account_id
          role       = role
        }
      ]
    ]) : binding.key => binding
  }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.service_accounts[each.value.account_id].email}"
}

# Workload Identity bindings
resource "google_service_account_iam_member" "workload_identity_bindings" {
  for_each = {
    for binding in var.workload_identity_bindings :
    "${binding.service_account_email}-${binding.namespace}-${binding.k8s_service_account}" => binding
  }

  service_account_id = each.value.service_account_email
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${each.value.namespace}/${each.value.k8s_service_account}]"
}
