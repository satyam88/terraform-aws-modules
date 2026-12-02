# route53-zone

Public hosted zone (e.g. `aws.cloudcortex.in`). Output `name_servers` must be added as an
`NS` record named `aws` in the parent zone `cloudcortex.in` (at whatever DNS provider hosts it).
