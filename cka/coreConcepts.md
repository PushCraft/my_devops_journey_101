course : https://app.kodekloud.com/learn/course/cka-certification-course-certified-kubernetes-administrator



kubectl vs crictl vs 
![alt text](image.png)

# **Kubernetes Architecture | Runtime & CLI Layers**

Your actual MacBook + Docker Desktop + kind Kubernetes architecture. Worker 2 is expanded to show its internal components.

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


## **3. Docker syntax comparison**

| Operation | docker     | nerdctl    | crictl     | kubectl    |
| --------- | ---------- | ---------- | ---------- | ---------- |
| List      | `ps`       | `ps`       | `ps`       | `get pods` |
| Images    | `images`   | `images`   | `images`   | N/A        |
| Logs      | `logs`     | `logs`     | `logs`     | `logs`     |
| Shell     | `exec -it` | `exec -it` | `exec -it` | `exec -it` |
| Inspect   | `inspect`  | `inspect`  | `inspect`  | `describe` |
| Pull      | `pull`     | `pull`     | `pull`     | N/A        |