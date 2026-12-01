# Example Private Control Repository (`olin-live`)

This directory is a **sanitized reference skeleton** showing how to structure your **private** control repository (`olin-live`) consuming the public `olin-nelhuayotl` OpenTofu modules.

## Usage

1. Copy this directory into a **private** Git repository (e.g., `~/git/olin-live`).
2. Update `terragrunt.hcl` module `source` paths to point to a pinned Git tag of `olin-nelhuayotl` (or a local relative checkout while developing).
3. Replace placeholder RFC 5737 IPs / hostnames with your actual LAN values.
4. Execute Terragrunt with 1Password CLI secret injection so no tokens touch disk:
   ```bash
   op run --env-file=.env -- terragrunt run-all plan
   ```
