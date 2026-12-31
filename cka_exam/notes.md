# CKA - Certification Tips: Imperative Commands

## 1. Foundation

Instead of manually writing YAML files, use imperative
kubectl commands to create resources or generate YAML templates.

This saves time and reduces YAML syntax errors during the CKA exam.

## 2. Essential Flags

| Flag | Purpose |
|---|---|
| --dry-run=client | Generate the resource locally without creating it |
| -o yaml | Display output in YAML format |
| > filename.yaml | Redirect output into a file |
| --replicas=4 | Specify the desired number of replicas |
| --image=nginx | Specify the container image |

## 3. Pods

# Create a Pod directly
kubectl run nginx --image=nginx

# Generate Pod YAML
kubectl run nginx --image=nginx --dry-run=client -o yaml

# Generate and save Pod YAML
kubectl run nginx --image=nginx --dry-run=client -o yaml > pod.yaml

## 4. Deployments

# Create a Deployment directly
kubectl create deployment nginx --image=nginx

# Create a Deployment with 4 replicas
kubectl create deployment nginx --image=nginx --replicas=4

# Generate Deployment YAML
kubectl create deployment nginx --image=nginx --dry-run=client -o yaml

# Generate and save Deployment YAML
kubectl create deployment nginx --image=nginx --replicas=4 --dry-run=client -o yaml > deployment.yaml

## 5. Create or Apply YAML

kubectl create -f deployment.yaml
kubectl apply -f deployment.yaml

## 6. CKA Strategy

- Simple resource: Use imperative commands.
- Complex resource: Generate YAML, modify and apply.
- Avoid writing YAML from scratch when possible.
- Verify resources after creation.

## Reference
https://kubernetes.io/docs/reference/kubectl/conventions/



### Imperative : This technique will save the time.

# Pods
kubectl run nginx --image=nginx
kubectl run redis --image=redis:alpine
kubectl run nginx --image=nginx --port=80
kubectl run nginx --image=nginx --labels="app=web"

# Deployments
kubectl create deployment web --image=nginx

kubectl create deployment web \
  --image=nginx --replicas=3

kubectl scale deployment web --replicas=5
kubectl set image deployment/web nginx=nginx:alpine


# Services 
kubectl expose deployment web --port=80

kubectl expose pod redis --port=6379 --name=redis-service --type=ClusterIP

kubectl expose deployment web \
  --type=NodePort --port=80

kubectl expose deployment web \
  --port=8080 --target-port=80


# Generate YAML : without creating resources ( This will provide you the .yml )

  # pod
  kubectl run nginx \
  --image=nginx \
  --dry-run=client -o yaml > pod.yaml

  # Deployment
  kubectl create deployment web \
  --image=nginx --replicas=3 \
  --dry-run=client -o yaml > deployment.yaml

  # Service : for existing deployment
  kubectl expose deployment web \
  --port=80 --type=NodePort \
  --dry-run=client -o yaml > service.yaml


# Generate YAML without creating a Pod
# --dry-run : Simulate creation (no short form)
# -o / --output : Output format
k run nginx --image=nginx --dry-run=client -o yaml

# Create a Deployment with four replicas
# --replicas : Number of replicas (no short form)
k create deployment nginx --image=nginx --replicas=4

# Scale an existing Deployment
# --replicas : Desired replica count (no short form)
k scale deployment nginx --replicas=4

# Create a ClusterIP Service
# --port : Service port (no short form)
# --target-port : Destination Pod port (no short form)
k expose deployment nginx --port=80 --target-port=80





==========================


# Connecting to Containers, Pods and Nodes

## 1. Docker — Connect to a Container

```bash
docker ps
docker exec -it containerName /bin/bash
docker attach containerName
```

- `exec`: Starts a new process inside the container.
- `attach`: Connects to an existing running process.
- Docker does not require `--` after the container name.

## 2. Kubernetes — Connect to a Container inside a Pod

### Single-container Pod

```bash
k exec -it podName -- /bin/bash
```

### Multi-container Pod

```bash
k exec -it podName -c containerName -- /bin/bash
```

### Attach to an existing process

```bash
k attach -it podName -c containerName
```

### Argument Breakdown

- `-i`: Keeps standard input open.
- `-t`: Allocates a terminal.
- `-c`: Specifies the container name.
- `--`: Separates kubectl arguments from the container command.
- `/bin/bash`: Starts a Bash shell.
- `/bin/sh`: Alternative if Bash is unavailable.

Use `exit` to leave the exec shell.

## 3. Connecting to a Node

```bash
k get nodes -o wide
k get pods -o wide
ssh user@nodeIP
```

- `k get pods -o wide`: Identifies which node hosts the Pod.
- SSH connects directly to the underlying node.

### Alternative: Node Debugging

```bash
k debug node/nodeName -it --image=ubuntu
```

Creates a debugging Pod on the specified node.
The node's filesystem is accessible under `/host`.

## 4. Troubleshooting Commands

```bash
k describe pod podName
k logs podName
k logs podName -c containerName
k exec podName -- hostname
```

## 5. Connection Flow

Docker:
CLI → Container

Kubernetes:
kubectl → API Server → Kubelet → Container

## Key Takeaways

- No need to connect to a node before accessing a Pod.
- Kubernetes automatically identifies the node hosting the Pod.
- You connect to a container inside the Pod, not the Pod itself.
- Docker directly targets the container.
- Kubernetes targets the Pod and optionally specifies the container.
- `exec` starts a new process.
- `attach` connects to an existing process.
- Prefer `exec` for interactive troubleshooting.