# github-oidc

GitHub Actions → AWS without long-lived keys.

| Role | Trusted subject | Permissions |
|---|---|---|
| `github-actions-terraform-plan` | `repo:<owner>/<repo>:pull_request`, `…:ref:refs/heads/*` | `ReadOnlyAccess` + state bucket read + `*.tflock` write |
| `github-actions-terraform-apply` | `repo:<owner>/<repo>:environment:apply` only | `AdministratorAccess` |

The apply role can only be assumed by a job that runs in the protected GitHub environment
`apply` (required reviewers + `main` branch only).
