# Manual scheduling
Add the notes.



#  Taints and Tolerations. 
Taints and Tolerations control which Pods are allowed to be scheduled on specific Nodes.
- Taint: Applied to a Node to repel Pods.
- Toleration: Applied to a Pod to allow it to tolerate a matching Node taint.
- Scheduler: Evaluates taints and tolerations during the filtering phase of scheduling.
 **Important: Tolerations allow Pods to be scheduled on tainted Nodes but do not guarantee that they will be scheduled there.**


## Apply Taint: On the node :
Syntax
kubectl taint nodes <node-name> <key>=<value>:<taint-effect>          # "Taint-effect" -> What happens to POD's that do not tolerate this taint.

example:
kubectl taint nodes worker1 app=finance:NoSchedule

### Verify the taint:
kubectl describe node worker1
or
kubectl describe node worker1 | grep -i tains 


## Remove the taint:
kubectl taint nodes <node-name> <key>=<value>:NoSchedule-       # The trailing "-" removes the specified taint.



### Taint effects:
There are three types of taint effects.

   Effect	                  New Pods without toleration	        Existing Pods without toleration
  NoSchedule	              Not scheduled	                        Unaffected
  PreferNoSchedule	        Avoided if possible                  	Unaffected
  NoExecute	                Not scheduled                       	Evicted

- NoSchedule: Hard scheduling restriction.
- PreferNoSchedule: Soft scheduling restriction.
- NoExecute: Scheduling restriction plus eviction.

### Defining in .yml :
<img width="227" height="359" alt="image" src="https://github.com/user-attachments/assets/47d96a61-bc99-4e49-ad53-3b1f1d89550d" />
**Values in double quotations**

**A taint is placed" on the "master Node" so nothing get's scheduled here.  That's the reason the new pods are not placed in the master node. 



## Node Selectors:
Allows us to restrict which nodes a Pod can be scheduled on using node labels. 
- Restrict Pods to nodes with matching labels.
- Defined under spec.nodeSelector.
- Pod remains Pending if no eligible node matches.
- Supports exact label matching.
- Multiple nodeSelector entries use AND logic.
- Use Node Affinity for complex scheduling rules.

### Commands: 
$ kubectl label node <node-Name> <label-key>=<label-value>
$ kubectl label node node01 size=large   # Label a node:
$ kubectl get nodes --show-labels 
$ kubectl get nodes -l size=large
$ kubectl label node node01 size=large
$ kubectl get pods -o wide
$ kubectl describe pod nginx

![alt text](image-8.png)

***
Limitation: Node Selectors support exact label matching, but cannot express OR, NOT or prefered
placement rules.
***




## Node Affinity:
It allows us to control which nodes a Pod can or should be scheduled on, based on Node labels. 
It is advanced version of nodeselector, providing more flexibility when defining scheduling conditions.
Unlike Node selectors, Node Affinity supports expressions and multiple possible values.
- Labels are applied to the Node.
- Affinity rules are defined inside the Pod specifications.
- The kube-scheduler evaluates these rules when selecting a Node. 

<img width="435" height="311" alt="image" src="https://github.com/user-attachments/assets/b9b41871-d71e-45e1-ab3d-666d1d070166" />

**
This Pod can be scheduled on nodes labelled size=large OR size=medium, provided other scheduling constraints are satisfied.
**

### Essential commands: 
kubectl get nodes --show-labels
kubectl label node node01 size=medium     # To set the label.


- Advanced alternative to Node Selectors.
- Defined under spec.affinity.nodeAffinity.
- Required = Mandatory.
- Preferred = Best effort.
- IgnoredDuringExecution = No automatic eviction
  when node labels change.
- Operators: In, NotIn, Exists,
  DoesNotExist, Gt, Lt.
- Multiple nodeSelectorTerms = OR.
- Multiple matchExpressions within a term = AND.


- DuringScheduling: Rules are evaluated when scheduling a Pod.
- IgnoredDuringExecution: If Node labels change after scheduling, the running Pod is not evicted because of the affinity rule. 



## Node Affinity vs Taints and Tolerations

- Taints repel Pods.
- Tolerations permit Pods onto tainted nodes.
- Tolerations alone do not guarantee placement.
- Node Affinity restricts or prefers node placement.
- Combine taints, tolerations and required affinity
  to isolate dedicated workloads.



## Resource Requests and Limits
- Requests: Resources considered during scheduling.
- Limits: Runtime resource restrictions.
- Scheduler uses requests, not actual utilization.
- Insufficient resources: Pod may remain Pending.
- CPU limit: Throttling.
- Memory limit: Possible OOMKilled.
- 1000m CPU = 1 CPU.
- LimitRange: Individual resource constraints/defaults.
- ResourceQuota: Namespace-wide resource restrictions.
![alt text](image-9.png)
  CPU	Equivalent
  100m	0.1 CPU
  250m	0.25 CPU
  500m	0.5 CPU
  1000m	1 CPU
  2000m	2 CPUs
Commands:
kubectl top nodes
kubectl top pods
kubectl get limitrange
kubectl get resourcequota

**
There are no default limitations set.

## Kubernetes Resource Units 
### CPU
- 1 CPU = 1 logical core/vCPU = 1000m (millicores).
- 100m  = 0.1 CPU
- 250m  = 0.25 CPU
- 500m  = 0.5 CPU
- 1000m = 1 CPU
- 2000m = 2 CPUs

### Memory
- Ki = Kibibyte
- Mi = Mebibyte
- Gi = Gibibyte
- Ti = Tebibyte

1 Mi = 1024 Ki
1 Gi = 1024 Mi
1 Ti = 1024 Gi

- 256Mi = 0.25Gi
- 512Mi = 0.5Gi
- 1024Mi = 1Gi
- 2048Mi = 2Gi

### Decimal vs Binary
- 1G  = 1000 MB = 1,000,000,000 bytes
- 1Gi = 1024 MiB = 1,073,741,824 bytes

### Resource Management
- Requests: Used by the scheduler for Pod placement. ( Provisioned )
- Limits: Maximum permitted resource consumption.
- CPU exceeds limit -> Throttling.
- Memory exceeds limit -> Possible OOMKilled.
- The scheduler does not use live CPU and memory utilization to determine whether a resource request fits.


kubectl explain pod.spec.containers.resources
kubectl explain pod.spec.containers.resources.requests
kubectl explain pod.spec.containers.resources.limits


**
##Production troubleshooting
Problem	                            Likely reason
Pod Pending	                  Insufficient available scheduling capacity
OOMKilled	                  Container exceeded its enforced memory limit or encountered an OOM condition
Slow application	            Potential CPU throttling
Poor node utilization	        Excessive resource requests
Resource allocation rejected	ResourceQuota or LimitRange policy



**
## Create a ReplicaSet (RS)

There is no dedicated imperative command to create a ReplicaSet.
Instead, generate a Deployment YAML and modify it.

kubectl create deployment nginx-rs --image=nginx --replicas=3 --dry-run=client -o yaml > rs.yaml

Changes:
- Change `kind: Deployment` to `kind: ReplicaSet`.
- Remove `strategy: {}` and `status: {}`.
- Ensure selector labels match the Pod template labels.

kubectl apply -f rs.yaml

# -o = --output
# -f = --filename
**


## LimitRange
- Namespace-scoped Kubernetes resource.
- Enforces resource constraints on individual objects.
- Can assign default CPU and memory requests/limits.
- Applied during admission of new Pods.
- Does not retroactively modify existing Pods.

Fields:
- default        -> Default limit
- defaultRequest -> Default request
- min            -> Minimum allowed value
- max            -> Maximum allowed value

Types:
- Container
- Pod
- PersistentVolumeClaim

Commands:
- kubectl get limitrange
- kubectl describe limitrange <name>
- kubectl apply -f limitrange.yaml

LimitRange    -> Individual resource constraints.
ResourceQuota -> Aggregate namespace constraints.




### DaemonSets.

A DaemonSet ensures that one copy of a Pod runs on every eligible node.
Unlike a Deployment, the number of Pods is determined by the number of eligible nodes rather than a specified replica count.
- One managed Pod per eligible node.
- New eligible node = new DaemonSet Pod.
- DaemonSet controller maintains desired state.
- Scheduler normally assigns the Pods.
- Used for logging, monitoring and networking.

## Commands
kubectl get ds
kubectl describe ds node-agent

# -n / --namespace
kubectl get ds -n kube-system

# -o / --output
kubectl get pods -o wide

## YAML essentials

apiVersion: apps/v1
kind: DaemonSet

# Deployment-like selector and template.
# No replicas field.

