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
kubectl taint nodes <node-name> <key>=<value>:<effect> 

example:
kubectl taint nodes worker1 app=finance:NoSchedule

### Verify the taint:
kubectl describe node worker1
or
kubectl describe node worker1 | grep -i tains 


## Remove the taint:
kubectl taint nodes <node-name> <key>=<value>:NoSchedule-       # The trailing "-" removes the specified taint.
