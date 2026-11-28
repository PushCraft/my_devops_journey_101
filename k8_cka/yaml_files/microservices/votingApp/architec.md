This is a **Voting Application using Microservices Architecture**, consisting of five independent Pods.


![alt text](image.png)

| Component  | Technology         | Responsibility                                       |
| ---------- | ------------------ | ---------------------------------------------------- |
| Voting App | Python             | Accepts votes from users                             |
| Redis      | In-memory database | Temporarily stores incoming votes                    |
| Worker     | .NET               | Reads votes from Redis and writes them to PostgreSQL |
| PostgreSQL | Database           | Persistently stores voting data                      |
| Result App | Node.js            | Reads PostgreSQL and displays results                |

### **Application flow**

### **Which Kubernetes Services are required?**

| Pod        | Service type | Reason                         |
| ---------- | ------------ | ------------------------------ |
| Voting App | NodePort     | External user access           |
| Result App | NodePort     | External user access           |
| Redis      | ClusterIP    | Internal communication         |
| PostgreSQL | ClusterIP    | Internal communication         |
| Worker     | Not required | Initiates outbound connections |

**Total: 5 Pods and 4 Services** for this proposed lab configuration.

The Worker doesn't need a Service because no other application needs to initiate a connection to it.

This example brings together everything you have learned about Pods, microservices, ClusterIP and NodePort.
