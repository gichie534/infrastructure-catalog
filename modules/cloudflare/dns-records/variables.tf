variable "zone_id" {
  description = "32-character hexadecimal Cloudflare Zone ID. Set exactly one of `zone_id` or `zone_name`."
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = var.zone_id == null || can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "zone_id must be a 32-character lowercase hexadecimal Cloudflare zone ID."
  }
}

variable "zone_name" {
  description = "Apex domain name of an existing Cloudflare zone to look up (for example `example.com`). Set exactly one of `zone_id` or `zone_name`."
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = var.zone_name == null || can(regex("^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z]{2,}$", lower(var.zone_name)))
    error_message = "zone_name must be a valid DNS domain name without a trailing dot (e.g. example.com)."
  }
}

variable "records" {
  description = <<-EOT
    Map of DNS records to manage in the Cloudflare zone, keyed by a caller-chosen stable identifier
    (for example `"aws-ns-1"`, `"google-site-verification"`). Keying by stable label rather than record
    name allows multiple records with the same name and type (such as four NS records for a delegated
    subdomain or multiple apex TXT records) to keep deterministic Terraform addresses for clean imports.

    - `name`:     Record name — relative (e.g. `"aws"`, `"www"`), `"@"` for the zone apex, or an FQDN.
    - `type`:     DNS record type (`A`, `AAAA`, `CAA`, `CNAME`, `MX`, `NS`, `PTR`, `SRV`, `TXT`, etc.).
    - `content`:  Single record value (e.g. `"ns-1235.awsdns-26.org"` or an IPv4 address).
    - `ttl`:      Time to live in seconds (`1` = automatic, or `60`–`86400`). Must be `1` when `proxied = true`.
    - `proxied`:  Whether Cloudflare proxies traffic (orange cloud). Valid only for `A`, `AAAA`, and `CNAME`.
    - `priority`: Record priority (required for `MX` and `URI`; optional for `SRV`).
    - `comment`:  Optional human-readable comment stored on the record.
    - `tags`:     Optional set of Cloudflare DNS record tags (requires a paid plan; leave `null` on Free tier).
  EOT
  type = map(object({
    name     = string
    type     = string
    content  = string
    ttl      = optional(number, 1)
    proxied  = optional(bool, false)
    priority = optional(number, null)
    comment  = optional(string, null)
    tags     = optional(set(string), null)
  }))
  nullable = false
  default  = {}

  validation {
    condition = alltrue([
      for r in values(var.records) : contains([
        "A", "AAAA", "CAA", "CERT", "CNAME", "DNSKEY", "DS", "HTTPS", "LOC", "MX",
        "NAPTR", "NS", "OPENPGPKEY", "PTR", "SMIMEA", "SRV", "SSHFP", "SVCB", "TLSA", "TXT", "URI",
      ], r.type)
    ])
    error_message = "each record type must be a supported Cloudflare DNS record type."
  }

  validation {
    condition     = alltrue([for r in values(var.records) : r.ttl == 1 || (r.ttl >= 60 && r.ttl <= 86400)])
    error_message = "each record ttl must be 1 (automatic) or between 60 and 86400 seconds."
  }

  validation {
    condition     = alltrue([for r in values(var.records) : !r.proxied || contains(["A", "AAAA", "CNAME"], r.type)])
    error_message = "proxied = true is only valid for A, AAAA, and CNAME records."
  }

  validation {
    condition     = alltrue([for r in values(var.records) : !r.proxied || r.ttl == 1])
    error_message = "when proxied = true, ttl must be 1 (automatic)."
  }

  validation {
    condition     = alltrue([for r in values(var.records) : r.type != "MX" || r.priority != null])
    error_message = "MX records must set priority."
  }
}
