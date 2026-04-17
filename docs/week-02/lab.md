# Week 2 — Workloads

**Time budget:** 5-7 hours | **CKA domain:** Workloads & Scheduling (15%)

## Why not just use Pods?

Pods are mortal. A bare pod that dies does *not* come back. You almost never create a pod directly — you use a **controller** that manages pods for you. This week covers the five controllers you'll see on the exam.

| Controller | Use when |
|------------|----------|
| **Deployment** | Stateless apps. 99% of what you'll write. Default choice. |
| **ReplicaSet** | Lower-level — managed *by* a Deployment. You rarely write them yourself. |
| **DaemonSet** | One pod per node (log collectors, node exporters) |
| **StatefulSet** | Stable identity + storage (databases). Week 5 covers this in depth. |
| **Job / CronJob** | Run-to-completion and scheduled work |

---

## 2.1 Deployments — your bread & butter

A Deployment declares "I want N replicas of this pod template." It creates a ReplicaSet which creates the Pods. When you update the image, it rolls out a new ReplicaSet and gradually shifts traffic.

### Create one imperatively

```bash
kubectl create namespace week2
kubectl config set-context --current --namespace=week2

kubectl create deployment web --image=nginx:1.27-alpine --replicas=3
kubectl get deploy,rs,pod
```

Notice the hierarchy: `deployment/web` → `replicaset/web-<hash>` → 3 × `pod/web-<hash>-<id>`.

### Scale

```bash
kubectl scale deployment web --replicas=5
kubectl get pods -l app=web
```

### Roll out a new image

```bash
kubectl set image deployment/web nginx=nginx:1.28-alpine
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl get rs                   # two ReplicaSets now — old has 0 desired, new has 5
```

### Roll back

```bash
kubectl rollout undo deployment/web
kubectl rollout undo deployment/web --to-revision=1
```

### Pause / resume (batch several changes)

```bash
kubectl rollout pause deployment/web
kubectl set image deployment/web nginx=nginx:1.27
kubectl set resources deployment/web -c=nginx --limits=cpu=300m,memory=256Mi
kubectl rollout resume deployment/web
```

While paused, changes accumulate but nothing rolls. Resume and they all roll together.

---

## 2.2 Rollout strategies

Two valid values for `spec.strategy.type`:

| Strategy | What happens | When to use |
|----------|--------------|-------------|
| `RollingUpdate` *(default)* | New pods come up while old ones drain. Zero downtime. | Almost always |
| `Recreate` | Delete all old pods, then create new ones. Downtime. | When two versions can't coexist (DB migration) |

For RollingUpdate, tune:
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 25%   # can dip this far below desired during update
    maxSurge: 25%         # can temporarily exceed desired by this much
```

See [`manifests/deployment.yaml`](manifests/deployment.yaml) for a full example.

---

## 2.3 DaemonSets

One pod per node, automatically added when nodes are added. Perfect for:

- Log shippers (Fluent Bit, Promtail)
- Node exporters (Prometheus node_exporter)
- CNI agents (Calico, Cilium)

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-probe
  namespace: week2
spec:
  selector:
    matchLabels: { app: node-probe }
  template:
    metadata:
      labels: { app: node-probe }
    spec:
      containers:
      - name: probe
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo hi from $(hostname); sleep 30; done"]
```

Apply it, then:
```bash
kubectl apply -f manifests/daemonset.yaml
kubectl get ds,po -o wide
```

You should see 2 pods — one on `k3s-agent1`, one on `k3s-agent2`. By default DaemonSets don't schedule on control-plane nodes (they have a taint; more on that in Week 6).

---

## 2.4 Jobs — run to completion

A **Job** runs one or more pods until a target count of successes is reached.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: pi-calculator
spec:
  backoffLimit: 4           # retry failed pods up to 4 times
  completions: 3            # need 3 successful runs
  parallelism: 2            # run 2 at a time
  template:
    spec:
      restartPolicy: OnFailure
      containers:
      - name: pi
        image: perl:5.38
        command: ["perl", "-Mbignum=bpi", "-wle", "print bpi(2000)"]
```

Notable: `restartPolicy` can only be `OnFailure` or `Never` for Jobs (not `Always`).

```bash
kubectl apply -f manifests/job.yaml
kubectl get jobs,pods
kubectl logs -l job-name=pi-calculator --tail=5
```

---

## 2.5 CronJobs — scheduled Jobs

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: hello-minute
spec:
  schedule: "*/1 * * * *"              # every minute, standard cron
  concurrencyPolicy: Forbid            # don't run if previous is still going
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: hi
            image: busybox:1.36
            command: ["sh", "-c", "date; echo hello from $(hostname)"]
```

Cron format: `minute hour day-of-month month day-of-week`. `*/5` = "every 5 minutes."

```bash
kubectl apply -f manifests/cronjob.yaml
kubectl get cj
kubectl get jobs --watch       # Ctrl-C to stop
```

---

## 2.6 Probes — how Kubernetes knows your app is healthy

Three probe types, all optional but all important:

| Probe | Purpose | If it fails |
|-------|---------|-------------|
| `startupProbe` | "App has finished booting" | Kills container and restarts |
| `livenessProbe` | "App is still alive" | Kills container and restarts |
| `readinessProbe` | "App is ready for traffic" | Removes pod from Service endpoints |

Three probe *mechanisms*:
- `httpGet` — GET a path/port, expect 2xx/3xx
- `tcpSocket` — can we open the port?
- `exec` — run a command, exit 0 = success

```yaml
readinessProbe:
  httpGet: { path: /healthz, port: 8080 }
  initialDelaySeconds: 5
  periodSeconds: 10
  failureThreshold: 3
```

**Rule of thumb:** always set `readinessProbe`. Set `livenessProbe` conservatively — an overly aggressive one loops-restart your pod forever. Only use `startupProbe` for slow-booting apps (JVM, .NET).

---

## 2.7 Resource requests and limits

```yaml
resources:
  requests:       # scheduler uses this to find a node with enough space
    cpu: "100m"   # 100 milli-cores = 0.1 CPU
    memory: "128Mi"
  limits:         # hard cap — CPU throttled, memory OOMKilled if exceeded
    cpu: "500m"
    memory: "512Mi"
```

**Units you need to know cold:**

| Unit | Meaning |
|------|---------|
| `m` (CPU) | milli-cores. `1000m = 1 CPU` |
| `Mi` / `Gi` | Mebibytes / Gibibytes (binary, what you want) |
| `M` / `G` | Megabytes / Gigabytes (decimal, avoid) |

Without requests, the scheduler thinks the pod needs nothing → it can land on an overloaded node → noisy neighbor problems. Always set requests.

---

## 2.8 Debugging workloads

Cheatsheet for "my deployment isn't working":

```bash
kubectl get deploy,rs,pods -l app=web       # hierarchy view
kubectl describe deploy web                 # events section is gold
kubectl logs -l app=web --tail=50 --all-containers
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl get events --sort-by=.lastTimestamp
```

Common failure modes and the telltale signs:

| Symptom | Likely cause |
|---------|--------------|
| `ImagePullBackOff` | bad image name/tag, or private registry needs secret |
| `CrashLoopBackOff` | container exits immediately — check `kubectl logs <pod> --previous` |
| `Pending` forever | scheduler can't place it — usually resources or nodeSelector |
| `0/3 replicas ready` | readinessProbe failing — check probe path + port |

---

## Summary

You can now:

- [ ] Write Deployments from scratch with the right strategy and replica count
- [ ] Perform and roll back image updates
- [ ] Tell when to use DaemonSet vs Deployment
- [ ] Write a Job and a CronJob
- [ ] Add appropriate probes and resource requests/limits

Drills: [`exercises.md`](exercises.md).
