# cloudflare/dns-records

Manages **Cloudflare DNS records** (`cloudflare_dns_record`, Cloudflare provider v5) inside an
**existing** Cloudflare zone without owning the zone resource itself.

Because Terraform never owns `cloudflare_zone`, running `terraform destroy` can only remove the records
declared in `var.records` — it can never accidentally delete your root domain zone.

## Things worth knowing

- **One Cloudflare record per value.** Unlike Route 53 or Cloud DNS (where four `NS` servers live in
  one resource), Cloudflare stores each `NS`, `TXT`, `MX`, or `A` value as its own `cloudflare_dns_record`.
  Key `var.records` by a stable label (e.g. `aws-ns-1`, `aws-ns-2`, `google-verification`) so multiple
  records sharing a name/type never collide and imports stay deterministic.
- **Importing existing records (provider v5):**
  `terraform import 'cloudflare_dns_record.this["<key>"]' <zone_id>/<record_id>` (or declarative
  `import {}` blocks in Terraform >= 1.5).
- **Free plan compatibility:** `comment` is supported on Free tier; leave `tags = null` (the default)
  unless your zone is on a paid plan that supports DNS record tags.
- **Proxy rules enforced at plan time:** `proxied = true` is rejected for non-proxiable types (`NS`,
  `TXT`, `MX`, etc.) and requires `ttl = 1` (automatic).

## Usage

```hcl
module "delegations" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/cloudflare/dns-records?ref=cloudflare-dns-records-v0.1.0"

  zone_name = "example.com"

  records = {
    aws-ns-1 = {
      name    = "aws"
      type    = "NS"
      content = "ns-1235.awsdns-26.org"
      comment = "Delegation to AWS Route 53"
    }
    google-verification = {
      name    = "@"
      type    = "TXT"
      content = "\"google-site-verification=...\""
    }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_cloudflare"></a> [cloudflare](#requirement\_cloudflare) | >= 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_cloudflare"></a> [cloudflare](#provider\_cloudflare) | 5.30.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [cloudflare_dns_record.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/dns_record) | resource |
| [cloudflare_zone.this](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/data-sources/zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_records"></a> [records](#input\_records) | Map of DNS records to manage in the Cloudflare zone, keyed by a caller-chosen stable identifier<br/>(for example `"aws-ns-1"`, `"google-site-verification"`). Keying by stable label rather than record<br/>name allows multiple records with the same name and type (such as four NS records for a delegated<br/>subdomain or multiple apex TXT records) to keep deterministic Terraform addresses for clean imports.<br/><br/>- `name`:     Record name — relative (e.g. `"aws"`, `"www"`), `"@"` for the zone apex, or an FQDN.<br/>- `type`:     DNS record type (`A`, `AAAA`, `CAA`, `CNAME`, `MX`, `NS`, `PTR`, `SRV`, `TXT`, etc.).<br/>- `content`:  Single record value (e.g. `"ns-1235.awsdns-26.org"` or an IPv4 address).<br/>- `ttl`:      Time to live in seconds (`1` = automatic, or `60`–`86400`). Must be `1` when `proxied = true`.<br/>- `proxied`:  Whether Cloudflare proxies traffic (orange cloud). Valid only for `A`, `AAAA`, and `CNAME`.<br/>- `priority`: Record priority (required for `MX` and `URI`; optional for `SRV`).<br/>- `comment`:  Optional human-readable comment stored on the record.<br/>- `tags`:     Optional set of Cloudflare DNS record tags (requires a paid plan; leave `null` on Free tier). | <pre>map(object({<br/>    name     = string<br/>    type     = string<br/>    content  = string<br/>    ttl      = optional(number, 1)<br/>    proxied  = optional(bool, false)<br/>    priority = optional(number, null)<br/>    comment  = optional(string, null)<br/>    tags     = optional(set(string), null)<br/>  }))</pre> | `{}` | no |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | 32-character hexadecimal Cloudflare Zone ID. Set exactly one of `zone_id` or `zone_name`. | `string` | `null` | no |
| <a name="input_zone_name"></a> [zone\_name](#input\_zone\_name) | Apex domain name of an existing Cloudflare zone to look up (for example `example.com`). Set exactly one of `zone_id` or `zone_name`. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_record_ids"></a> [record\_ids](#output\_record\_ids) | Map of caller record key to Cloudflare DNS record ID. |
| <a name="output_record_names"></a> [record\_names](#output\_record\_names) | Map of caller record key to normalized record name returned by Cloudflare. |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | Cloudflare Zone ID that received the managed DNS records. |
<!-- END_TF_DOCS -->
