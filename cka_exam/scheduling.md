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












