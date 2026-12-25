# Root AWS Organization resource.
#
# Kept deliberately atomic: organizational units, member accounts, and SCPs live in their own modules
# (`aws/organizational-unit`, `aws/organization-account`, `aws/scp`) so an organization hierarchy can
# be composed as a directory tree of independent units rather than one monolithic state file.

resource "aws_organizations_organization" "this" {
  feature_set                   = var.feature_set
  aws_service_access_principals = var.aws_service_access_principals
  enabled_policy_types          = var.enabled_policy_types

  lifecycle {
    precondition {
      condition     = var.feature_set == "ALL" || length(var.enabled_policy_types) == 0
      error_message = "enabled_policy_types requires feature_set = \"ALL\"; CONSOLIDATED_BILLING organizations cannot enable governance policy types."
    }
  }
}
