---
name: new-module
description: Create a new reusable Terraform module from scratch in infrastructure-catalog. Use when the user invokes /new-module or asks to create or scaffold a new Terraform module.
---

# Playbook: Create a new module from scratch

If the provider and module name aren't given, ask. Follow `infrastructure-catalog/AGENTS.md` throughout.

## 1. Scaffold

Create `infrastructure-catalog/modules/<provider>/<name>/`:

```text
main.tf
variables.tf
outputs.tf
versions.tf
README.md
examples/basic/main.tf
test/<name>_test.go
```

## 2. Define the contract first

- In `variables.tf`, declare inputs with `type`, `description`, validation, and defaults (required inputs have no default). Accept all environment-specific values as inputs.
- In `outputs.tf`, export every identifier a consumer will need downstream.

## 3. Implement

- Write `main.tf` using only the inputs — no hardcoded region/account, no provider/backend/state.
- Pin `required_version` and `required_providers` in `versions.tf`.

## 4. Example

- Write `examples/basic/main.tf` that configures a provider/region and calls the module with minimal inputs. It must `terraform apply` cleanly on its own.

## 5. Test

- Add a Terratest in `test/` that applies `examples/basic`, asserts on outputs, and destroys via `defer`.

## 6. Docs & gate

- `task docs` to generate the README inputs/outputs tables.
- `task check` (fmt + validate + lint + docs) must pass.
- `task test` against a sandbox account must pass.

## 7. How consumers use it

- Labs reference it as `git::https://github.com/gichie534/infrastructure-catalog.git//modules/<provider>/<name>?ref=vX.Y.Z`.
- It becomes consumable once released (use `/release-module`).

## Acceptance criteria

- Module is pure (no env/account/region/provider/state baked in).
- Inputs and outputs form a complete, documented contract.
- The example applies; the Terratest passes; `task check` is green.
