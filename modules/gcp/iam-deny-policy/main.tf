# An IAM deny policy: permissions that the listed principals can NOT use on the attachment point and
# everything below it, whatever allow policies say. Deny is checked before allow, so it is the right tool for
# "never, even if someone grants Owner by mistake" guardrails — for example "agents may not modify agents".
#
# Deny policies need roles/iam.denyAdmin on the attachment point (typically granted at organization level).
resource "google_iam_deny_policy" "this" {
  parent       = urlencode(var.attachment_point)
  name         = var.name
  display_name = var.display_name

  dynamic "rules" {
    for_each = var.rules
    content {
      description = rules.value.description

      deny_rule {
        denied_principals     = rules.value.denied_principals
        exception_principals  = rules.value.exception_principals
        denied_permissions    = rules.value.denied_permissions
        exception_permissions = rules.value.exception_permissions

        dynamic "denial_condition" {
          for_each = rules.value.denial_condition == null ? [] : [rules.value.denial_condition]
          content {
            title       = denial_condition.value.title
            expression  = denial_condition.value.expression
            description = denial_condition.value.description
          }
        }
      }
    }
  }
}
