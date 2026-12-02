# api-edge

The **only** public entry into the platform.

```
client ─https─▶ API Gateway HTTP API  (api.<zone>, ACM cert, execute-api endpoint disabled)
                 │  routes: ANY /<tenant>, ANY /<tenant>/{proxy+} (per-tenant throttling)
                 │          ANY /{proxy+} (optional default route)
                 ▼  VPC link (SG: vpclink)
           internal NLB TCP:80 (SG: nlb)
                 ▼
           IP target group :10080  ◀── TargetGroupBinding (AWS LBC) ── Service envoy-edge (ClusterIP)
                 ▼
           Envoy Gateway pods (node SG allows 10080 from the NLB SG)
```

Envoy Gateway maps a privileged listener port to `port + 10000` inside the pod, so the Gateway
listener `HTTP:80` is served on container port **10080**, which is the target-group port.

API Gateway forwards the original path, so `/team-a/healthz` reaches Envoy unchanged, and the
tenant's HTTPRoute strips `/team-a`.

| Input | Notes |
|---|---|
| `tenants` | `{ team-a = { rate_limit = 50, burst_limit = 100 } }` adds per-tenant routes and throttling |
| `jwt_authorizer` | `{ issuer, audience }` to require a JWT on every route; `null` = open |
| `enable_default_route` | keep `true` so new tenants work before they are listed in `tenants` |

Output **`target_group_arn`** is handed to GitOps (`cluster.yaml` → TargetGroupBinding).
