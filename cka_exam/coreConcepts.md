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



# Kube - Contoller Manager ( Supervisor )
The kube-controller-manager is a control-plane component responsible for monitoring the state of the Kubernetes cluster and ensuring that the actual state matches the desired state.

It runs multiple controllers inside a single process.

Flow ->
  ![Controller Manager flow](image-2.png)
This process is known as reconciliation.


##  Controllers inside **`kube-controller-manager`

The **Kube Controller Manager** runs multiple specialized controllers, each responsible for maintaining the desired state of a specific Kubernetes resource.

| Controller                    | Responsibility                                 |
| ----------------------------- | ---------------------------------------------- |
| **Node Controller**           | Monitors node health and availability.         |
| **Deployment Controller**     | Manages ReplicaSets and application rollouts.  |
| **ReplicaSet Controller**     | Maintains the desired number of Pods.          |
| **Job Controller**            | Ensures Jobs run to completion.                |
| **Namespace Controller**      | Manages namespace lifecycle and deletion.      |
| **EndpointSlice Controller**  | Maintains network endpoints for Services.      |
| **ServiceAccount Controller** | Creates default ServiceAccounts in namespaces. |

![Controller](image-3.png)


**Key takeaway:** Each controller has an independent responsibility, but they run within the same `kube-controller-manager` process.

All controllers communicate with the **kube-apiserver** to observe the current state and reconcile it with the desired state.

Commands:
kubectl get pods -n kube-system | grep controller-manager
ps -aux | grep kube-controller-manager



# Kube Scheduler
The Scheduler is a control-plane process responsible for selecting an appropriate node for an unscheduled Pod.
It decides where the Pod should run ( on what node ), not how to run it.

![alt text](image-4.png)

## kube-scheduler: Scheduling Process
    ### 1. Filtering (Which nodes can run the Pod?)
    Eliminates unsuitable nodes based on:
    - CPU and memory availability.
    - Node selectors and required affinity.
    - Taints and tolerations.
    - Storage and topology requirements.
    - Node scheduling availability.

    ### 2. Scoring (Which node is best?)
    - Ranks the eligible nodes.
    - Considers resource distribution, affinity and scheduling preferences.
    - Selects a highest-scoring node.

    ### 3. Binding (Assign the Pod)
    - Submits the node assignment to the API Server.

## Quick Revision
Filtering → Eligible nodes
Scoring   → Best node
Binding   → Assign Pod to node


# Kubelet:
Kubelet is a background agent running on Kubernetes nodes.
It is responsible for ensuring that the Pods assigned to its node are running according to their specifications.
Kubelet is not a CLI. It is a continuously running process.
Every standard K8 node has its own kubelet. 

Kubelet normally registers its node with the API Server and reports information such as:
CPU, memory capacity, Container runtime, OS, Architecture, Node conditions.


![alt text](image-5.png)

What does kubelet actually do?
When the kubelet discovers a newly assigned Pod:
1. Retrieves the Pod specification and required configuration.
2. Prepares required volumes and local resources.
3. Requests the container runtime to establish a Pod sandbox.
4. The runtime normally invokes CNI plugins to configure networking.
5. Requests image pulls where required.
6. Starts init containers, if configured, and application containers.
7. Monitors container state and health probes.
8. Reports Pod and node status to the API Server.
The exact sequence can vary, but these are the major responsibilities.

 # Troubleshoot.
    sudo systemctl status kubelet
    sudo journalctl -u kubelet -n 100 --no-pager
    sudo journalctl -u kubelet -f
    sudo systemctl status containerd
    sudo crictl info
    sudo systemctl restart kubelet  # Restart the agent after correcting the configuration issues.
    ps -aux | grep kubelet     # Viewing Kubelet Options.
    sudo systemctl cat kubelet
    sudo cat /var/lib/kubelet/config.yaml

# Kube Proxy.

Kube-proxy commonly runs on each node as a DaemonSet.
It watches Service and EndpointSlice resources through the API Server and programs local operating-system networking rules.
These rules allow packets sent to a virtual Service IP to be redirected to an appropriate backend Pod.
Depending on configuration, networking implementations may use iptables, nftables, IPVS or eBPF-based alternatives. 
Kubernetes+1

Important: Application packets normally do not pass through the kube-proxy process itself in Linux kernel-rule-based implementations. Kube-proxy configures the rules that handle them.


These components handle different aspects of cluster networking.

CNI Implementation  : Gives Pods network connectivity. "Container Network Interface".
Kube-Proxy          : Implements Service traffic forwarding.
CoreDNS             : Resolves DNS names.

$ kubectl get pods -n kube-system            # Should be with name "kube-proxy-XXX"
$ kubectl get daemonset -n kube-system

![alt text](image-6.png)


# Pods
A Pod is the smallest schedulable workload object in Kubernetes.
A Pod is not simply another name for a container. It is an execution environment containing one or more closely related containers.

![alt text](image-7.png)

Containers inside the same Pod:
- Share the Pod's network namespace and IP address.
- Can communicate using localhost.
- Can share explicitly mounted volumes.
- Cannot ordinarily bind the same address and port simultaneously.
- Are scheduled together onto the same node.

Troubleshoot:
kubectl describe pod web01
kubectl logs web01
kubectl logs web01 --previous

Troubleshoot: for multi-container pod:
kubectl logs web01 -c nginx
kubectl exec -it web01 -c nginx -- /bin/sh

## **Pause Container vs Helper Container (Sidecar)**

### **1. Pause Container (Infrastructure Container)**
- Automatically created by the container runtime when a Pod is created.
- Maintains the Pod's shared network namespace and networking environment.
- Allows application containers to restart without losing the Pod's IP address, provided the Pod sandbox remains intact.
- Not explicitly defined in the Pod YAML.

### **2. Helper Container (Sidecar Container)**
- Explicitly defined in the Pod YAML.
- Runs alongside the main application container.
- Shares the Pod's network namespace and can share storage volumes.
- Used for logging, monitoring, proxies and configuration synchronization.
- Optional, depending on application requirements.

### **Architecture**
```
Pod
├── Pause Container       → Maintains Pod infrastructure
├── Application Container → Runs the main application
└── Sidecar Container     → Supports the application
```

### **Commands**
```
# List Pod sandboxes
crictl pods

# Inspect Pod sandbox
crictl inspectp <pod-id>

# List application and sidecar containers
crictl ps -a

# View containers within a Pod
kubectl describe pod <pod-name>
```

### **Key Differences**

| Feature         | Pause              | Sidecar                   |
| --------------- | ------------------ | ------------------------- |
| Created by      | Container runtime  | User                      |
| Purpose         | Pod infrastructure | Application support       |
| Automatic       | Yes                | No                        |
| Defined in YAML | No                 | Yes                       |
| Scope           | Pod environment    | Application functionality |

**Remember:** Pause supports the **Pod**. Sidecar supports the **Application**.




# Pods with YAML:

Kubernetes resources are represented as structured API objects. YAML is a human-friendly way to declare those objects.
Kubernetes works with the object represented by your YAML, not the YAML file as an operating-system.

# Explore the API schema:
kubectl explain pod
kubectl explain pod.spec
kubectl explain pod.spec.containers
kubectl explain pod.spec.containers.resources

CKA priority: Critical. Memorize the basic YAML hierarchy, but use "--dry-run" and "kubectl explain" to avoid unnecessarily memorizing every available field.


**
metadata.name defines the actual Pod name.
containers[].name defines the container name inside the Pod.
containers[].image defines the image used to create the container.



# ReplicationContoller and ReplicSet 
A ReplicaSet ensures that a required number of matching Pods exists.
ReplicationController is the older implementation. ReplicaSet supports more expressive label selectors and is normally managed through a Deployment.

$ kubectl scale rs myapp-replicaset1 --replicas=6 
$ kubectl edit rs myapp-replicaset              # Make the required changes > 


# CKA rule to remember: When using "edit" or modifying the yml file.
# Modify live configuration quickly
kubectl edit pod web01

# Provision or update desired configuration
kubectl apply -f pod.yaml

# Export live configuration
kubectl get pod web01 -o yaml > pod-new.yaml

# Recreate when immutable fields must change
kubectl replace --force -f pod.yaml






### Namespaces
Namespaces provide logical separation of resources within the same Kubernetes cluster.
Purpose:
- Separate environments (Dev, Test, Production).
- Avoid resource naming conflicts.
- Control resource consumption using ResourceQuota.
- Manage access permissions using RBAC.
- Apply network restrictions using NetworkPolicy.
- Allow multiple teams to share the same cluster.
Note: Namespaces provide logical separation, not automatic network or physical isolation.

Common-Commands:
# List namespaces
kubectl get ns

# Create namespaces
kubectl create ns dev
kubectl create ns prod

# Create Pods
kubectl run nginx --image=nginx -n dev

# Create resource in non - default ns
kubectl apply -f config.yml --namespace=nameSpacex   # Better to have the "namespace" defined in the yml file

# List Pods in a specific namespace
kubectl get pods --namespace=kube-system
or
kubectl get pods -n dev

# List Pods across all namespaces
kubectl get pods --all-namespaces
kubectl get pods -A

n
# Namespace in YAML: 
    apiVersion: v1
    kind: Namespace
    metadata:
    name: dev

# Change default namespace:
kubectl config set-context --current --namespace=dev

# Return to the dault ns.
kubectl config set-context --current --namespace=default

# ResourceQuota
Limits resource consumption within a namespace.
Yaml:
    apiVersion: v1
    kind: ResourceQuota
    metadata:
    name: dev-quota
    namespace: dev

# Cross-Namespace Communication
Allows resources in different namespaces to communicate
within the same Kubernetes cluster using Service DNS names.

#### DNS Format
<service-name>.<namespace>.svc.cluster.local
<service-name>.<namespace>.svc.<cluster-domain>

#### Example

- Same namespace: database
- Different namespace: database.production
- Full DNS: database.production.svc.cluster.local

#### Traffic Flow

    Frontend Pod (development)
            ↓
    Database Service (production)
            ↓
    Database Pod (production)

#### Key Points
- Namespaces provide logical separation, not network isolation.
- Cross-namespace communication is allowed by default.
- CoreDNS resolves Service DNS names.
- NetworkPolicy can restrict cross-namespace traffic
  when supported by the networking plugin.

Remember:
- Same namespace: Service name is sufficient.
- Different namespace: Service name + destination namespace is sufficient.
- Full DNS works from any namespace.
- cluster.local is the default cluster domain.
CoreDNS handles the DNS resolution in all three cases.





### Kubectly apply:
declarative resource management command that creates or updates Kubernetes resources based on the desired configuration defined in a YAML file.

Configuration	Description
Local          	YAML file on your machine
Live	        Current resource configuration in Kubernetes
Last applied	Previously applied configuration stored as an annotation

# Eseential Commands:
# -f / --filename : Specify configuration file
kubectl apply -f deployment.yaml

# Apply all supported manifest files in a directory
kubectl apply -f ./manifests/

# -R / --recursive : Include subdirectories
kubectl apply -R -f ./manifests/

# Preview proposed configuration differences
kubectl diff -f deployment.yaml

# --dry-run=server : Validate through API Server
# No short form; does not persist changes
kubectl apply -f deployment.yaml --dry-run=server

# View previously applied configuration
kubectl apply view-last-applied deployment/nginx

# -o / --output : Specify output format
# View live configuration
kubectl get deployment nginx -o yaml
