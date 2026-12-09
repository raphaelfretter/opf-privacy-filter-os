# opf-privacy-filter-os

A Helm chart for deploying the [OpenAI Privacy Filter](https://github.com/openai/privacy-filter) PII redaction service to Kubernetes.

## Requirements

- Kubernetes 1.25+
- Helm 3.x
- Optional: [cert-manager](https://cert-manager.io) installed in the cluster (required only when `ingress.enabled=true` and you want TLS certificates issued automatically)

## Installation

```bash
helm install opf ./helm/opf-privacy-filter
```

## Uninstallation

```bash
helm uninstall opf
```

## Configuration

The following table lists the configurable parameters and their default values:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `image.repository` | Image repository | `ghcr.io/raphaelfretter/opf-privacy-filter-os` |
| `image.tag` | Image tag | Chart appVersion |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `imagePullSecret` | Image pull secret name | `""` |
| `replicaCount` | Number of replicas | `1` |
| `service.type` | Service type | `ClusterIP` |
| `service.port` | Service port | `8000` |
| `service.annotations` | Service annotations | `{}` |
| `env.OPF_DEVICE` | Inference device (`cpu` or `cuda`) | `cpu` |
| `env.OPF_OUTPUT_MODE` | Output mode (`typed` or `redacted`) | `typed` |
| `env.OPF_CHECKPOINT` | Custom checkpoint path (empty = use baked-in) | `""` |
| `resources` | Pod resource requests/limits | see values.yaml |
| `nodeSelector` | Node selector labels | `{}` |
| `affinity` | Pod affinity rules | `{}` |
| `tolerations` | Pod tolerations | `[]` |
| `podAnnotations` | Pod annotations | `{}` |
| `podLabels` | Pod labels | `{}` |
| `probes.liveness` | Liveness probe configuration | see values.yaml |
| `probes.readiness` | Readiness probe configuration | see values.yaml |
| `probes.startup` | Startup probe configuration | see values.yaml |
| `ingress.enabled` | Enable Ingress | `false` |
| `ingress.className` | Ingress class name | `nginx` |
| `ingress.annotations` | Ingress annotations | `{}` |
| `ingress.hosts` | Ingress host rules | see values.yaml |
| `ingress.tls` | TLS configuration (overrides auto-generated) | `[]` |
| `podDisruptionBudget.enabled` | Enable PodDisruptionBudget | `false` |
| `podDisruptionBudget.minAvailable` | PDB minAvailable | `1` |
| `serviceAccount.create` | Create ServiceAccount | `true` |
| `serviceAccount.name` | ServiceAccount name | chart fullname |
| `serviceAccount.annotations` | ServiceAccount annotations | `{}` |
| `certManager.clusterIssuer` | ClusterIssuer for TLS certificates | `""` (uses default) |
| `certManager.duration` | Certificate duration | `2160h` |
| `certManager.renewBefore` | Certificate renewal window | `360h` |
| `certManager.selfSigned` | Use self-signed certificates | `false` |
| `commonLabels` | Extra labels on all resources | `{}` |

## Examples

### Enable Ingress with cert-manager TLS

```bash
helm install opf ./helm/opf-privacy-filter \
  --set ingress.enabled=true \
  --set 'ingress.hosts[0].host=opf.example.com' \
  --set certManager.clusterIssuer=letsencrypt-prod
```

### Use a specific image tag

```bash
helm install opf ./helm/opf-privacy-filter \
  --set image.tag=v1.0.0
```

## Notes

- The container runs as a non-root user (uid 1001) by default
- The model checkpoint is baked into the image; set `env.OPF_CHECKPOINT` to use an external checkpoint
- Health checks use the `/health` endpoint
