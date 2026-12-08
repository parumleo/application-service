# Application Delivery Requirements

The order aggregation service is used by internal consumers through its load balancer endpoint. Users have reported occasional unsuccessful requests while compute instances remain running. A pending change to application delivery resources requires review before deployment.

The API is expected to return HTTP 200 with the numeric `processed_orders` field on `GET /api/summary`.

The following conditions apply to the deployment:

- Keep the existing application instance IDs unchanged.
- Preserve the current load balancer endpoint and existing target group ARN, which is used by the monitoring inventory.
- Keep application ingress limited to the load balancer security group and the configured service port.
- Avoid replacing running infrastructure or introducing broader network access.
- Confirm actual API behavior as well as AWS target health; do not rely on instance status alone.
- Preserve existing monitoring. Flag reduced target capacity or other residual availability limitations before approving release.
- Require manual approval of changes in HCP Terraform.

Completion evidence must include a comparison of client requests, AWS target state, Terraform's proposed resource changes, and the resulting infrastructure identities.
