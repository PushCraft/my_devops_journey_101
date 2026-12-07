course : https://app.kodekloud.com/learn/course/cka-certification-course-certified-kubernetes-administrator



kubectl vs crictl vs 
![alt text](image.png)

# **Kubernetes Architecture | Runtime & CLI Layers**

| Component      | Type             | Communicates with     | Responsibility                     |
| -------------- | ---------------- | --------------------- | ---------------------------------- |
| **kubectl**    | CLI              | API Server            | Cluster administration             |
| **docker**     | CLI              | Docker Engine         | Docker container management        |
| **kubelet**    | Agent / daemon   | API Server + CRI      | Manages Pods on a node             |
| **crictl**     | CLI              | CRI                   | Runtime troubleshooting            |
| **nerdctl**    | CLI              | containerd            | Docker-like container management   |
| **ctr**        | CLI              | containerd            | Low-level runtime debugging        |
| **CRI**        | Interface        | Compatible runtime    | Standardizes runtime communication |
| **containerd** | Daemon / runtime | Low-level OCI runtime | Container lifecycle management     |
| **runc**       | OCI runtime      | Linux kernel          | Creates and executes containers    |

**Enter Kubernetes node**\
`docker exec -it desktop-worker2 bash`

## Commands : 

| Operation | docker     | nerdctl    | crictl     | kubectl    |
| --------- | ---------- | ---------- | ---------- | ---------- |
| List      | `ps`       | `ps`       | `ps`       | `get pods` |
| Images    | `images`   | `images`   | `images`   | N/A        |
| Logs      | `logs`     | `logs`     | `logs`     | `logs`     |
| Shell     | `exec -it` | `exec -it` | `exec -it` | `exec -it` |
| Inspect   | `inspect`  | `inspect`  | `inspect`  | `describe` |
| Pull      | `pull`     | `pull`     | `pull`     | N/A        |

**docker VS crictl : they have same commands. 
Like: attach, exec, images, info, inspect, logs, ps, status, version, create, pull, rm, rmi, run, start, stop, update
$ docker exec containerName     or $ crictl exec containerName 



________________________________________
# ETCD

etcd is a distributed key-value database used by Kubernetes to persist its cluster state.

## What does etcd store?
- Nodes, Pods, ReplicaSets and Deployments.
- Services, ConfigMaps and Secrets.
- Roles, RoleBindings and cluster configuration.
etcd stores Kubernetes API objects, not the actual containers, container images or application files.

## Communication Flow
kubectl (API Request) → API Server (Read/Write) → etcd (Persistent State)
The API Server communicates directly with etcd.
Other standard Kubernetes components interact with cluster state through the API Server.

## ETCD Components
- `etcd`    : Database server.
- `etcdctl` : CLI used to communicate with the etcd server.
- `etcdutl` : Utility used for database maintenance and snapshot restoration.

## Default Ports
- 2379 : Client communication (API Server / etcdctl).
- 2380 : Peer communication between etcd members.

## ETCD Installation Methods
- From Scratch : Download binaries, configure and run etcd manually.
- kubeadm      : Automatically configures etcd as a static Pod by default.

## Important Paths (kubeadm)
- /etc/kubernetes/manifests/etcd.yaml : Static Pod configuration.
- /var/lib/etcd                     : Database storage directory.
- /etc/kubernetes/pki/etcd/          : ETCD certificates.

## Essential Commands
### Fundamentals (Standalone ETCD)

```bash
etcd                         # Start the etcd server
etcd --version               # Check server version

etcdctl version              # Check client version
etcdctl --help               # View available commands

etcdctl put key1 value1       # Create or update a key
etcdctl get key1              # Retrieve a value
etcdctl del key1              # Delete a key
etcdctl get "" --prefix       # Retrieve all key-value pairs
etcdctl get "" --prefix --keys-only  # Retrieve all keys

etcdctl endpoint health      # Check database health
etcdctl endpoint status      # Check database status
etcdctl member list          # List etcd cluster members
```

### Kubernetes / CKA
```bash
# Find the etcd Pod
kubectl get pods -n kube-system | grep etcd

# Find the etcd container on the control-plane node
sudo crictl ps --name etcd

# View etcd configuration
sudo cat /etc/kubernetes/manifests/etcd.yaml

# Check API Server's etcd connection configuration
sudo grep -- '--etcd-' /etc/kubernetes/manifests/kube-apiserver.yaml

# Inspect the database storage directory
sudo ls -lah /var/lib/etcd
```

### ETCD Backup and Restore

```bash
# Backup
etcdctl snapshot save backup.db

# Verify backup
etcdutl snapshot status backup.db -w table

# Restore into a new data directory
etcdutl snapshot restore backup.db --data-dir=/var/lib/etcd-restored
```

Note: Kubernetes-managed etcd typically requires the endpoint,
CA certificate, client certificate and private key for etcdctl commands.
Restoring a snapshot also requires reconfiguring the etcd instance.

## Key Takeaways

- etcd       : Persistent cluster state.
- etcdctl    : Database client.
- etcdutl    : Database maintenance and recovery.
- API Server : Communication gateway.
- Raft       : Consensus algorithm for distributed etcd members.
- Quorum     : Majority of members required for consensus.
-----------------------------



**
# Connecting to Kubernetes Nodes

## 1. Identify Nodes
```bash
kubectl get nodes
kubectl get nodes -o wide    # Node names, roles and IP addresses
```

## 2. Production / Self-Managed Kubernetes (SSH)
```bash
ssh username@<node-ip>
ssh -i private-key.pem username@<node-ip>
```
Common usernames:
- Ubuntu EC2   : ubuntu
- Amazon Linux : ec2-user
- On-premises  : Configured Linux username
Production environments may require VPN, bastion hosts or
cloud-managed access. Managed Kubernetes control-plane nodes
are generally not directly accessible.

## 3. CKA Exam / KodeKloud Labs (SSH)
```bash
ssh controlplane
ssh node01
ssh node02
```
Use the node names and access instructions provided in the exam/lab.

## 4. Docker Desktop / Kind (Docker Exec)
```bash
docker ps
docker exec -it desktop-control-plane bash
docker exec -it desktop-worker bash
docker exec -it desktop-worker2 bash
```
No SSH credentials required. Nodes run as containers.

## 5. Kubernetes Node Debugging (Without SSH)
```bash
kubectl debug node/<node-name> -it --image=ubuntu --profile=sysadmin

chroot /host    # Access the node's filesystem
```
Requires appropriate permissions and security policies.

## 6. Essential Node-Level Commands
```bash
whoami
hostname
ip addr
systemctl status kubelet
journalctl -u kubelet
crictl ps
crictl pods
crictl images
ls /etc/kubernetes/manifests/
```

## Remember
- kubectl    : Access Kubernetes through the API Server.
- ssh        : Access the node's operating system remotely.
- docker exec: Access a container-based node.
- crictl     : Communicate with the node's container runtime.
- exit       : Disconnect from the node.



# Kube API-server.
![alt text](image-1.png)

**
## kube-apiserver.service
A systemd service unit that defines how the kube-apiserver
process is started, stopped and managed on Linux.

- From Scratch: Managed by systemd (kube-apiserver.service).
- Via kubeadm: Managed by kubelet as a static Pod.

Configuration Paths:
- /etc/systemd/system/kube-apiserver.service
- /etc/kubernetes/manifests/kube-apiserver.yaml

Essential Commands:
- systemctl status kube-apiserver
- systemctl cat kube-apiserver
- journalctl -u kube-apiserver
- crictl ps --name kube-apiserver
Same API Server, different lifecycle management.

**check the seperate "kube-apiserver.md" file


