# Week 7 — Exercises (Troubleshooting Gauntlet)

> Time-box: 90 minutes. This is the hardest week. Apply each broken manifest, diagnose, and fix.
> **Don't recreate — diagnose and fix in place.**
> Namespace: `week7`.

```bash
kubectl create ns week7 && kubectl config set-context --current --namespace=week7
```

---

### Ex 7.1 — ImagePullBackOff (5 min)
Apply:
```yaml
apiVersion: v1
kind: Pod
metadata: { name: p1, namespace: week7 }
spec:
  containers:
  - { name: c, image: nginxx:latest }
```
Diagnose and fix. Leave the pod Running.

### Ex 7.2 — CrashLoopBackOff (5 min)
```yaml
apiVersion: v1
kind: Pod
metadata: { name: p2, namespace: week7 }
spec:
  containers:
  - name: c
    image: busybox:1.36
    command: ["sh","-c","exit 1"]
```
Find the exit code. Fix the command so the pod stays Running.

### Ex 7.3 — Wrong port in readinessProbe (10 min)
```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: p3 }
spec:
  replicas: 2
  selector: { matchLabels: { app: p3 } }
  template:
    metadata: { labels: { app: p3 } }
    spec:
      containers:
      - name: c
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        readinessProbe:
          httpGet: { path: /, port: 8080 }  # wrong port
          periodSeconds: 5
```
Why is `READY 0/2`? Fix.

### Ex 7.4 — Service selector typo (10 min)
```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: p4 }
spec:
  replicas: 2
  selector: { matchLabels: { app: p4 } }
  template:
    metadata: { labels: { app: p4 } }
    spec:
      containers:
      - { name: c, image: nginx:1.27-alpine, ports: [{ containerPort: 80 }] }
---
apiVersion: v1
kind: Service
metadata: { name: p4-svc }
spec:
  selector: { application: p4 }    # wrong key!
  ports: [{ port: 80, targetPort: 80 }]
```
Confirm endpoints empty. Fix without deleting either object.

### Ex 7.5 — Pending because of resources (10 min)
```yaml
apiVersion: v1
kind: Pod
metadata: { name: p5 }
spec:
  containers:
  - name: c
    image: nginx:1.27-alpine
    resources:
      requests: { cpu: "100", memory: "100Gi" }   # way too big
```
Explain with `describe` why it's Pending. Fix the request to reasonable values.

### Ex 7.6 — OOMKilled (10 min)
```yaml
apiVersion: v1
kind: Pod
metadata: { name: p6 }
spec:
  containers:
  - name: c
    image: polinux/stress
    command: ["stress","--vm","1","--vm-bytes","150M","--vm-hang","1"]
    resources:
      limits: { memory: "64Mi" }
```
Observe OOMKilled. Fix the limit so the pod runs steadily.

### Ex 7.7 — RBAC denied (10 min)
Create a ServiceAccount `dev` and a pod using it that runs `bitnami/kubectl:1.29` `sleep 3600`. From inside the pod, `kubectl get pods` returns Forbidden. Add the minimum RBAC to allow only `get`,`list` on pods in `week7`. Verify.

### Ex 7.8 — Wrong taint toleration (10 min)
Taint `k3s-agent1` with `critical=yes:NoSchedule`. Create a Deployment `p8` (2 replicas, nginx) that *must* run on `k3s-agent1`. It will stay Pending. Add the right toleration + nodeSelector so both pods land on `k3s-agent1`.

### Ex 7.9 — Ingress 404 (10 min)
Deploy an app, Service, and an Ingress. Deliberately: the Ingress path is `/wrong` but the Deployment serves `/`. Access returns 404. Diagnose with `kubectl describe ingress` and fix.

### Ex 7.10 — kubelet journey (10 min, reading only)
On Unraid, run:
```bash
docker exec k3s-agent1 ps aux | grep k3s
docker exec k3s-agent1 cat /var/lib/rancher/k3s/agent/kubelet.log 2>/dev/null || \
  docker logs k3s-agent1 --tail=100
```
Identify:
- What user does k3s run as?
- What is its PID 1?
- Where are the kubelet logs in K3s? (hint: they don't go to a separate file — they're in the agent's stderr)

This isn't a fix; it's about knowing where to look when a node is broken.

### Ex 7.11 — Clean up (2 min)
```bash
kubectl delete ns week7
kubectl taint node k3s-agent1 critical-
```

Solutions: [`solutions.md`](solutions.md).
