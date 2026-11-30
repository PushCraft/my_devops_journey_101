
# Microservices Architecture - Voting App


![alt text](image.png)

| Container name | Image |
|---|---|
| `voting-app` | `kodekloud/examplevotingapp_vote:v1` |
| `result-app` | `kodekloud/examplevotingapp_result:v1` |
| `worker` | `kodekloud/examplevotingapp_worker:v1` |
| `redis` | `redis` |
| `postgres` | `postgres` |



## Components

| Component  | Technology | Port | Purpose                |
|------------|------------|------|------------------------|
| Voting App | Python     | 80   | Accepts user votes     |
| Redis      | Redis      | 6379 | Temporarily holds votes|
| Worker     | .NET       | N/A  | Processes votes        |
| Database   | PostgreSQL | 5432 | Stores votes           |
| Result App | Node.js    | 80   | Displays results       |

## Communication Flow

User -> Voting App -> Redis
                       |
                     Worker
                       |
                   PostgreSQL
                       |
                  Result App <- User

## Kubernetes Services

| Component  | Service Type | Service Name | Port |
|------------|--------------|--------------|------|
| Voting App | NodePort     | voting-app   | 80   |
| Result App | NodePort     | result-app   | 80   |
| Redis      | ClusterIP    | redis        | 6379 |
| PostgreSQL | ClusterIP    | db           | 5432 |
| Worker     | Not required | N/A          | N/A  |

- ClusterIP: Internal communication between Pods.
- NodePort: External access for users (configured later).
- Worker does not require a Service because it initiates
  connections rather than receiving them.

## Internal Communication

Voting App -> redis:6379 (Submit votes)
Worker     -> redis:6379 (Retrieve votes)
Worker     -> db:5432    (Store votes)
Result App -> db:5432    (Retrieve results)

## Example: Redis ClusterIP Service

```yaml
apiVersion: v1
kind: Service

metadata:
  name: redis

spec:
  type: ClusterIP

  selector:
    app: redis

  ports:
    - port: 6379
      targetPort: 6379
```

## Example: PostgreSQL ClusterIP Service

```yaml
apiVersion: v1
kind: Service

metadata:
  name: db

spec:
  type: ClusterIP

  selector:
    app: postgres

  ports:
    - port: 5432
      targetPort: 5432
```

Note: Selectors must match the actual Pod labels.

## Verification

kubectl get pods
kubectl get svc
kubectl get endpoints
kubectl describe svc redis
kubectl describe svc db

## Summary

- Current stage: 5 Pods + 2 ClusterIP Services.
- Final architecture: 5 Pods + 4 Services.
- Services provide stable IP addresses and DNS names.
- Selectors associate Services with matching Pods.
- Each application component can be managed independently.
- Deployments can later replace standalone Pods for scaling,
  self-healing and rolling updates.




  Hands on : 
 - we are going to deploy the "Voting" application onto a K8 cluster.
 - we are going to create Pod definition file for each one of the services in   our  application. 

 we have pod and service config file: 
 ![alt text](image-1.png)
 
 $ kubectl apply -f .         #  This will apply to all the ".yaml" , ".yml", ".json" in PWD.
 ![alt text](image-2.png)

 This is up and running, But we can not easily scale, monitor,upgrade the version or replace the pods.

 # Deployments :  This gives much more control.
 ![alt text](image-3.png)


# To increase or change the replicas on the running cluster:
$ kubectl scale deployment PodName --replicas=5      # This will change the replica to "5".