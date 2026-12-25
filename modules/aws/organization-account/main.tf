# A single AWS Organizations member account — the AWS analogue of `gcp/project`.
#
# Takes an explicit `parent_id` (`ou-...` or `r-...`) so moving an account directory to a new parent
# OU directory in a Terragrunt tree moves the AWS account between OUs in place without recreating it.

resource "aws_organizations_account" "this" {
  name                       = var.name
  email                      = var.email
  parent_id                  = var.parent_id
  role_name                  = var.role_name
  iam_user_access_to_billing = var.iam_user_access_to_billing
  close_on_deletion          = var.close_on_deletion
  tags                       = var.tags
}
