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