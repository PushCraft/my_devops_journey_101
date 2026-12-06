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



# etcd 
etcd is a distributed key-value database that Kubernetes uses to persist its cluster state.

The API Server communicates directly with etcd. 
Other standard Kubernetes components interact with cluster state through the "API Server".

  kubectl(API request )     ->      API-Server (READ and WRITE )     ->     etcd  ( Persistent state )


