# Module: `secrets-1password-connect`

Drop-in OpenTofu descriptor and Docker Compose generator for a self-hosted **1Password Connect** (`connect-api` + `connect-sync`) bootstrap stack on **`Olin Yacantli`**, bridging Dockhand/`op run` workflows and Kubernetes External Secrets Operator (ESO).

## Security Invariant

Stage `1password-credentials.json` directly on the control plane host (`chmod 600 /opt/1password/1password-credentials.json`). Never commit `1password-credentials.json` or plaintext `OP_CONNECT_TOKEN` values to Git.

## Usage

```hcl
module "onepassword_connect" {
  source                = "../../modules/secrets-1password-connect"
  control_plane_host    = "olin-yacantli.lan"
  credentials_host_path = "/opt/1password/1password-credentials.json"
}
```
