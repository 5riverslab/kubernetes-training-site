# Week 1 — Foundations

**Time budget:** 5-6 hours | **CKA domain:** Cluster Architecture, Installation & Configuration

## What you'll learn

By the end of this week you'll be able to:

1. Explain what Kubernetes *actually is* and what a Pod really represents
2. Read the output of `kubectl get nodes -o wide` and know what every column means
3. Create, inspect, and delete Pods from the command line **and** from YAML
4. Use `kubectl explain` and `--dry-run=client -o yaml` as your two best friends

---

## 1.1 What is Kubernetes, really?

Forget the marketing. Kubernetes (often "K8s" — the 8 stands for the 8 letters between K and s) is a **control loop** that makes reality match a desired state you declare in YAML.

```
You:    "I want 3 nginx pods running"  (desired state, YAML)
         ↓
API server stores this in etcd
         ↓
Controllers notice: "reality has 0, desired has 3"
         ↓
Scheduler picks nodes → kubelet on each node → runs the container
         ↓
Reality:  3 nginx pods running ✓
```

If a pod dies, the loop notices and starts another one. If a node dies, the loop reschedules. That's the whole game.

### The core components

| Plane | Component | What it does |
|-------|-----------|--------------|
| **Control** | `kube-apiserver` | Front door. Everything talks to it (kubectl, kubelet, controllers) |
| Control | `etcd` | The key-value store that holds cluster state |
| Control | `kube-scheduler` | Decides which node a new pod runs on |
| Control | `kube-controller-manager` | Runs the reconciliation loops (Deployment, Node, etc.) |
| **Worker** | `kubelet` | The agent on every node that actually runs containers |
| Worker | `kube-proxy` | Programs iptables/IPVS so Services work |
| Worker | container runtime | `containerd`, `CRI-O`, etc. — the thing that runs containers |

In K3s, `kube-proxy`, the flannel CNI, and the local storage provisioner all run embedded in the `k3s-server` / `k3s-agent` binaries, so you won't see them as separate pods. That's normal.

---

## 1.2 Tour the cluster

From your laptop (with `KUBECONFIG` set per Week 0):

```bash
kubectl cluster-info
kubectl get nodes -o wide
kubectl get pods -A              # "-A" means all namespaces
kubectl get namespaces
```

**Things to notice:**
- `kube-system` namespace holds the cluster's own plumbing
- `default` namespace is where your stuff goes if you don't specify
- Each node has an `INTERNAL-IP` (pod-to-pod traffic) and an optional `EXTERNAL-IP`

---

## 1.3 Your first Pod (imperative)

A **Pod** is the smallest deployable unit. It's one or more containers sharing a network namespace (same IP, same `localhost`) and optionally some volumes. 99% of the time a pod is just a wrapper around one container.

```bash
kubectl run web --image=nginx:1.27-alpine
kubectl get pods
kubectl get pods -o wide          # which node? which IP?
kubectl describe pod web          # events, env, conditions
```

### Hit it from inside the cluster

```bash
kubectl run tmp --rm -it --image=curlimages/curl:8.7.1 --restart=Never -- \
  curl -s http://<POD_IP>
```

You should see the nginx welcome page. Notice: no Service yet — we're talking straight to the pod IP, which is routable inside the cluster but not outside.

### Clean up

```bash
kubectl delete pod web
```

---

## 1.4 Your first Pod (declarative — the CKA way)

The exam is YAML-first. Always generate YAML with `--dry-run=client -o yaml`; never write it from scratch.

```bash
kubectl run web --image=nginx:1.27-alpine --dry-run=client -o yaml > web.yaml
```

Open `web.yaml` — see [`manifests/pod.yaml`](manifests/pod.yaml) for the cleaned-up version. The structure every Kubernetes object has:

```yaml
apiVersion: v1        # which API group + version
kind: Pod             # what kind of object
metadata:             # identity
  name: web
  labels:
    app: web
spec:                 # desired state — differs per kind
  containers:
  - name: web
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
```

Apply it:

```bash
kubectl apply -f web.yaml
kubectl get pod web -o yaml   # the live object, with defaults filled in
```

`apply` is idempotent. Run it again, nothing changes. Edit the file, run it again, only the diff is applied. This is your main verb.

---

## 1.5 `kubectl explain` — the docs in your terminal

You will not remember every field. You don't need to. Use `explain`:

```bash
kubectl explain pod.spec
kubectl explain pod.spec.containers
kubectl explain pod.spec.containers.resources --recursive
```

On the CKA exam, `explain` is faster than opening kubernetes.io.

---

## 1.6 Namespaces

Namespaces are logical partitions inside a cluster — think folders.

```bash
kubectl create namespace training
kubectl run web --image=nginx -n training
kubectl get pods -n training
kubectl get pods             # nothing here — wrong namespace
```

**Pro-tip:** set a default namespace for your kubeconfig so you don't type `-n` all day:

```bash
kubectl config set-context --current --namespace=training
```

Confirm:
```bash
kubectl config view --minify | grep namespace:
```

---

## 1.7 Labels & selectors — the glue of Kubernetes

Everything in Kubernetes is connected via **labels**. A Deployment finds its Pods, a Service finds its Pods, a NetworkPolicy finds its Pods — all via `labelSelector`. Labels are just key-value metadata:

```bash
kubectl label pod web tier=frontend env=dev
kubectl get pods --show-labels
kubectl get pods -l tier=frontend
kubectl get pods -l 'env in (dev, staging)'
```

Remove a label:
```bash
kubectl label pod web env-
```

Internalize this now — the rest of the curriculum assumes you're comfortable with selectors.

---

## 1.8 Editing live objects

Two ways:

```bash
kubectl edit pod web                 # opens $EDITOR
kubectl patch pod web -p '{"metadata":{"labels":{"owner":"mani"}}}'
```

`edit` is fine interactively; `patch` is scriptable. Neither can change immutable fields (most pod-spec fields are immutable). When you try, Kubernetes will tell you. In those cases, edit the YAML and `kubectl apply`.

---

## 1.9 Logs, events, and exec

The three debugging commands you'll use every day:

```bash
kubectl logs web                    # stdout from the main container
kubectl logs web -f                 # follow
kubectl logs web --previous         # previous crashed container

kubectl exec -it web -- sh          # shell into the container
kubectl exec web -- nginx -v        # one-off command

kubectl get events --sort-by=.lastTimestamp
kubectl describe pod web            # events are at the bottom
```

---

## 1.10 The imperative-first workflow (memorize this)

For any object on the exam, do this:

```bash
# 1. Generate YAML with the imperative command
kubectl create deployment web --image=nginx --replicas=3 \
  --dry-run=client -o yaml > web.yaml

# 2. Edit it to match the task requirements
$EDITOR web.yaml

# 3. Apply
kubectl apply -f web.yaml

# 4. Verify
kubectl get deployment web
```

Alias `export do='--dry-run=client -o yaml'` (you set this in Week 0) turns step 1 into:
```bash
kubectl create deployment web --image=nginx --replicas=3 $do > web.yaml
```

---

## Summary

You should now be able to:

- [ ] Explain the control-loop model and name the 4 control-plane components
- [ ] Create, inspect, and delete pods imperatively and declaratively
- [ ] Use labels and selectors
- [ ] Find anything in the cluster with `get`, `describe`, `logs`, `events`
- [ ] Use `kubectl explain` and `--dry-run=client -o yaml`

Head to [`exercises.md`](exercises.md) for the drills. Do them without peeking at solutions.
