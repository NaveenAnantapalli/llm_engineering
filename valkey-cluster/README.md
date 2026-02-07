# Valkey Cluster Helm Deployment

A Valkey cluster deployment using the [Bitnami valkey-cluster](https://github.com/bitnami/charts/tree/main/bitnami/valkey-cluster) Helm chart.

## Cluster Topology

| Role     | Count | Description                    |
|----------|-------|--------------------------------|
| Leaders  | 3     | Primary shards handling writes |
| Replicas | 3     | One replica per leader         |
| Total    | 6     | Nodes in the cluster           |

## Prerequisites

- Kubernetes 1.23+
- Helm 3.8+
- PV provisioner support in the cluster (for persistence)

## Quick Start

```bash
# Deploy with defaults (release: valkey, namespace: valkey)
./deploy.sh

# Deploy with custom release name and namespace
./deploy.sh my-valkey my-namespace
```

## Manual Deployment

```bash
# Build chart dependencies
helm dependency build .

# Install
helm upgrade --install valkey . \
  --namespace valkey \
  --create-namespace \
  --values values.yaml \
  --wait --timeout 10m
```

## Verify the Cluster

```bash
# Check cluster info
kubectl -n valkey exec -it valkey-valkey-cluster-0 -- valkey-cli cluster info

# List cluster nodes
kubectl -n valkey exec -it valkey-valkey-cluster-0 -- valkey-cli cluster nodes

# Get auto-generated password
kubectl -n valkey get secret valkey-valkey-cluster \
  -o jsonpath='{.data.valkey-password}' | base64 -d
```

## Configuration

Key settings in `values.yaml`:

| Parameter                          | Description                  | Default          |
|------------------------------------|------------------------------|------------------|
| `valkey-cluster.cluster.nodes`     | Total nodes in cluster       | `6`              |
| `valkey-cluster.cluster.replicas`  | Replicas per leader          | `1`              |
| `valkey-cluster.usePassword`       | Enable authentication        | `true`           |
| `valkey-cluster.persistence.size`  | PV size per node             | `8Gi`            |
| `valkey-cluster.metrics.enabled`   | Enable Prometheus metrics    | `false`          |

## Uninstall

```bash
helm uninstall valkey -n valkey
kubectl delete namespace valkey
```
