# Manages DNS records inside an EXISTING Cloudflare zone without owning the zone resource itself.
#
# Keeping zone ownership out of Terraform ensures `terraform destroy` can never delete the registrar
# or root zone — only the individual DNS records declared in `var.records`.

data "cloudflare_zone" "this" {
  count = var.zone_id == null ? 1 : 0

  filter = {
    name = var.zone_name
  }

  lifecycle {
    precondition {
      condition     = var.zone_name != null
      error_message = "Set either zone_id or zone_name."
    }
  }
}

locals {
  zone_id = var.zone_id != null ? var.zone_id : data.cloudflare_zone.this[0].id
}

resource "cloudflare_dns_record" "this" {
  for_each = var.records

  zone_id  = local.zone_id
  name     = each.value.name
  type     = each.value.type
  content  = each.value.content
  ttl      = each.value.ttl
  proxied  = each.value.proxied
  priority = each.value.priority
  comment  = each.value.comment
  tags     = each.value.tags

  lifecycle {
    precondition {
      condition     = (var.zone_id != null) != (var.zone_name != null)
      error_message = "Set exactly one of zone_id or zone_name, not both."
    }
  }
}
