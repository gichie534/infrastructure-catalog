# A single AWS Organizations Organizational Unit — the AWS analogue of `gcp/folder`.
#
# Works identically for top-level OUs under the organization root (`r-...`) and nested OUs under
# another OU (`ou-...`), so a directory-as-hierarchy tree uses the same module at every depth.

resource "aws_organizations_organizational_unit" "this" {
  name      = var.name
  parent_id = var.parent_id
  tags      = var.tags
}
