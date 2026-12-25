# A single AWS Organizations Service Control Policy (SCP) and its attachments — the AWS counterpart to
# `gcp/iam-deny-policy`.
#
# One module instance owns one policy document and attaches it to zero or more roots, OUs, or member
# accounts. Requires `SERVICE_CONTROL_POLICY` to be enabled on the organization root (`aws/organization`).

resource "aws_organizations_policy" "this" {
  name         = var.name
  description  = var.description
  type         = "SERVICE_CONTROL_POLICY"
  content      = var.policy_json
  skip_destroy = var.skip_destroy
  tags         = var.tags
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = var.target_ids

  policy_id    = aws_organizations_policy.this.id
  target_id    = each.value
  skip_destroy = var.skip_destroy
}
