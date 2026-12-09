# Kubernetes: kube-apiserver

> CKA | Core Concepts | Control Plane

## 1. Foundation

The `kube-apiserver` is the central API endpoint of a Kubernetes cluster. It exposes the Kubernetes REST API over HTTPS, accepts requests, enforces access controls, validates resources and manages access to cluster state stored in etcd.

- `kubectl` is the client; `kube-apiserver` is the server.
- The scheduler, controllers and kubelets use the API to read/watch resources and report changes.
- In the standard control plane, the API server is the component that accesses etcd directly for Kubernetes object storage.
- The API server does not schedule Pods or start containers.
- Default secure port: TCP `6443` (a load balancer or managed service may expose a different port).
- The API server is horizontally scalable; persistent Kubernetes object state resides in etcd.

### Architecture

```text
 Admin / CI/CD / kubectl
           |
           | HTTPS REST API
           v
 +--------------------------+
 |      kube-apiserver      | <------> kube-scheduler
 |                          | <------> kube-controller-manager
 | Authentication           | <------> kubelet (each node)
 | Authorization            |
 | Admission + validation   |
 +------------+-------------+
              |  etcd client API (typically TLS, TCP 2379)
              v
          +--------+
          |  etcd  |  Persistent cluster state
          +--------+

 Worker node execution:
 kubelet --> CRI --> containerd --> container runtime --> containers
```

### Request flow: create a Pod

```bash
kubectl run web01 --image=nginx
```

1. `kubectl` reads the API endpoint and credentials from kubeconfig, then sends an HTTPS request to create a Pod.
2. Authentication establishes the caller's identity (certificate, token, etc.).
3. Authorization determines whether the caller can create Pods (for example, via RBAC).
4. Admission and API validation apply defaults, policies and checks. Mutating admission can modify the object; validating admission can reject it.
5. The API server persists the accepted Pod object in etcd and returns a response.
6. The scheduler observes the unscheduled Pod through the API, chooses a node and submits a binding through the API.
7. The kubelet on that node observes the assigned Pod, instructs the container runtime through CRI, and reports status through the API server.

```text
kubectl -> API server -> etcd (Pod desired state)
              ^  |
              |  +--> Scheduler observes Pod
              |       Scheduler submits binding via API
              |
              +-----> Kubelet observes assigned Pod
                      -> CRI -> containerd -> container runs
                      -> API server (Pod status update)
```

Read requests such as GET, LIST and WATCH still require authentication and authorization, but bypass admission. Some reads can be served from the API server's cache rather than directly from etcd.

### API access control

| Stage | Question | Example |
|---|---|---|
| Authentication | Who are you? | Client certificate / token |
| Authorization | Are you allowed to do this? | RBAC permits `create pods` |
| Admission | Is this requested change acceptable? | Pod Security, ResourceQuota, webhooks |

## 2. CKA relevance

On a typical **kubeadm** cluster, the API server runs as a static Pod managed by the control-plane kubelet. Other distributions or managed services can use a different layout.

### Essential locations (kubeadm)

| Location | Purpose |
|---|---|
| `/etc/kubernetes/manifests/kube-apiserver.yaml` | Static Pod configuration |
| `/etc/kubernetes/pki/` | Control-plane certificates and keys |
| `/etc/kubernetes/admin.conf` | Administrative kubeconfig (protect it) |
| `~/.kube/config` | Common client kubeconfig location |

### Commands: API available

```bash
# List the control-plane Pods
kubectl -n kube-system get pods -o wide

# Locate the API server Pod and identify its exact name
kubectl -n kube-system get pods -l component=kube-apiserver

# Inspect the API server (replace the placeholder with the actual Pod name)
kubectl -n kube-system describe pod <api-server-pod>
kubectl -n kube-system logs <api-server-pod> --tail=100

# Show current cluster and API endpoint
kubectl cluster-info
kubectl config current-context
kubectl config view --minify

# Discover supported API groups, versions and resources
kubectl api-versions
kubectl api-resources
kubectl explain pod.spec

# Check API health and readiness
kubectl get --raw='/livez?verbose'
kubectl get --raw='/readyz?verbose'

# Query the REST API directly through kubectl
kubectl get --raw='/api/v1/namespaces/default/pods'

# Check the current user's permissions
kubectl auth can-i create pods -n default
```

### Commands: API unavailable

Run on the control-plane Linux node (assuming a kubeadm-style cluster with crictl configured for the CRI endpoint).

```bash
# Check kubelet (manages static Pods)
sudo systemctl status kubelet
sudo journalctl -u kubelet -n 100 --no-pager

# Inspect API server static Pod configuration
sudo cat /etc/kubernetes/manifests/kube-apiserver.yaml

# Check the runtime directly; kubectl needs a working API server
sudo crictl ps -a --name kube-apiserver
sudo crictl logs <container-id>

# Check the API listening port
sudo ss -lntp | grep ':6443'

# Check etcd container status (if etcd runs locally as a static Pod)
sudo crictl ps -a --name etcd

# Check certificate expiry (kubeadm-managed certificates)
sudo kubeadm certs check-expiration
```

> Docker Desktop / kind: the control-plane node may itself be a container. Enter the node with `docker exec -it desktop-control-plane sh` if that is its actual container name and it is visible to Docker. Linux service-management commands may differ. Do not expect the node's manifest to be on the macOS or Windows host filesystem.

### Common API server flags

| Flag | Purpose |
|---|---|
| `--secure-port` | HTTPS listening port |
| `--advertise-address` | Address advertised for API access |
| `--etcd-servers` | etcd endpoint(s) |
| `--authorization-mode` | Authorization modes (e.g., Node,RBAC) |
| `--enable-admission-plugins` | Enable additional admission plugins |
| `--client-ca-file` | CA used to verify client certificates |
| `--tls-cert-file` / `--tls-private-key-file` | API server HTTPS identity |

## 3. Practical application: hands-on lab

```bash
# Create a Pod in the default namespace
kubectl -n default run web01 --image=nginx

# Observe scheduler assignment and kubelet-reported state
kubectl -n default get pod web01 -o wide -w
# Ctrl+C after observing Running

# Inspect the stored object via the API
kubectl get --raw='/api/v1/namespaces/default/pods/web01'

# Inspect scheduling and runtime events
kubectl -n default describe pod web01

# Inspect the API server's health
kubectl get --raw='/readyz?verbose'

# Cleanup
kubectl -n default delete pod web01
```

Expected result: the API returns a Pod object containing `spec.nodeName` and status fields. The scheduler assigned the node; kubelet reported the observed workload state. The readiness endpoint should report successful checks on a healthy cluster.

## 4. Troubleshooting

| Symptom | Likely cause | First check |
|---|---|---|
| `connection refused` | API server down, wrong endpoint or port | kubeconfig, listening port, `crictl ps -a` |
| `i/o timeout` | Routing, firewall, load balancer, or server unresponsive | Endpoint reachability and API server logs |
| `401 Unauthorized` | Missing or invalid authentication credentials | Current kubeconfig, certificate or token |
| `403 Forbidden` | Authenticated identity lacks permission, or policy denial | `kubectl auth can-i`, response message |
| `x509` error | Expired certificate, untrusted CA, or hostname/SAN mismatch | Certificate expiry, CA, endpoint |
| Admission webhook timeout | Unreachable or unhealthy webhook | Webhook service/endpoints, API logs |
| `/readyz` reports etcd failure | etcd unavailable or slow | etcd logs, network, TLS, quorum and disk |
| API server repeatedly exits | Bad manifest flag, cert path, or etcd config | `crictl logs`, kubelet logs |

**CKA troubleshooting order:**

```text
kubectl fails
  -> Check kubeconfig endpoint and connectivity
  -> Enter control-plane node
  -> Check kubelet + container runtime
  -> Inspect kube-apiserver container logs
  -> Inspect static Pod manifest, certificates and etcd
  -> Verify recovery with /readyz and kubectl get nodes
```

When modifying a static Pod manifest in a disposable lab, save a backup **outside** `/etc/kubernetes/manifests/`. The kubelet watches this directory and may process backup files placed inside it. A bad flag can take the API offline. Restore the original manifest if necessary. Avoid disruptive changes on production clusters.

## 5. Interview / production insights

- If the API server goes down, existing containers generally continue running while their nodes and runtimes remain healthy. API-driven management, scheduling and reconciliation are impaired until recovery.
- If the scheduler goes down, the API can still accept objects, but new unscheduled Pods generally remain Pending.
- API server availability does not guarantee workload health; check the relevant node, Pod and application separately.
- HA clusters run multiple API server replicas behind a stable endpoint; etcd quorum and performance are critical dependencies.
- Restrict API access, use TLS and least-privilege RBAC, secure kubeconfigs, and monitor API latency, error rates and readiness.
- Audit logging (when configured) helps investigate API activity. etcd backups and tested restores are essential for disaster recovery.

**Recall:** API server = cluster gateway | etcd = state store | scheduler = node selection | kubelet = node execution agent.

## Official references

- [kube-apiserver reference](https://kubernetes.io/docs/reference/command-line-tools-reference/kube-apiserver/)
- [API health endpoints](https://kubernetes.io/docs/reference/using-api/health-checks/)
- [Static Pods](https://kubernetes.io/docs/concepts/workloads/pods/static-pods/)
- [Authentication](https://kubernetes.io/docs/reference/access-authn-authz/authentication/)
- [Authorization](https://kubernetes.io/docs/reference/access-authn-authz/authorization/)
- [Admission control](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/)
- [kubeadm troubleshooting](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/troubleshooting-kubeadm/)
