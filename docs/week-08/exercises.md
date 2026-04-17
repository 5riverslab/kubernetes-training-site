# Week 8 — Full Mock Exam

> **Time: 2 hours. 18 tasks.** Real CKA format. No peeking at solutions.
> After: grade yourself with `solutions.md`, score / 18, and convert: 66% = 12/18 passing.

**Before you start:**
```bash
kubectl create ns exam
kubectl config set-context --current --namespace=exam
alias k=kubectl
export do='--dry-run=client -o yaml'
```

---

### Q1 (5 pts) Deployment with probes
Create a Deployment `frontend` in namespace `exam`:
- image `nginx:1.27-alpine`
- 3 replicas
- readinessProbe: HTTP GET `/` on port 80, initial delay 5s
- resource requests: 100m CPU, 128Mi memory

### Q2 (4 pts) Expose service
Expose `frontend` via a ClusterIP Service named `frontend` on port 80.

### Q3 (4 pts) ConfigMap envFrom
Create ConfigMap `feconfig` in `exam` with `APP_ENV=prod`, `LOG_LEVEL=warn`. Modify `frontend` so all pods have these as environment variables (envFrom).

### Q4 (5 pts) Secret mounted as files
Create Secret `tls` with:
- `tls.crt` — the literal string `dummy-crt`
- `tls.key` — the literal string `dummy-key`

Mount it into the `frontend` pods at `/etc/tls` read-only.

### Q5 (5 pts) Scale
Scale `frontend` to 5 replicas.

### Q6 (5 pts) Rolling update
Update the `frontend` image to `nginx:1.28-alpine`. Monitor the rollout. When complete, roll back to the previous image.

### Q7 (5 pts) DaemonSet
Create DaemonSet `logger` in `exam`, image `busybox:1.36`, command `["sh","-c","while true; do date; sleep 60; done"]`. Verify it runs exactly once per worker node.

### Q8 (6 pts) CronJob
Create CronJob `backup-stub` in `exam`:
- schedule: every 3 minutes
- image `busybox:1.36`
- command: `["sh","-c","echo backup done at $(date)"]`
- keep history: 2 successful, 1 failed.

### Q9 (5 pts) PVC and pod
Create PVC `data` in `exam` (500Mi, RWO, default SC). Create a pod `recorder` using this PVC mounted at `/data`, image `busybox:1.36`, command `["sh","-c","while true; do date >> /data/log; sleep 10; done"]`. Verify data persists across a pod delete+recreate.

### Q10 (6 pts) Ingress
Create Ingress `frontend-ing` (class `nginx`) routing:
- `Host: exam.lab.local` `/` → service `frontend` port 80

### Q11 (5 pts) NetworkPolicy
Create a default-deny ingress NetworkPolicy in `exam`, then a second policy allowing ingress to pods labeled `app=frontend` only from pods labeled `role=loadbalancer` on TCP 80.

### Q12 (5 pts) RBAC
Create ServiceAccount `readonly` in `exam`. Grant it permission to `get`,`list`,`watch` on `pods`, `services`, and `deployments` in `exam`. Verify with `kubectl auth can-i`.

### Q13 (5 pts) Taint and toleration
Taint `k3s-agent1` with `reserved=critical:NoSchedule`. Create a Deployment `critical-app` (2 replicas, nginx) that CAN schedule on any tainted node and MUST run on `k3s-agent1` specifically.

### Q14 (6 pts) Resource quota
Apply a ResourceQuota in `exam`: max 10 pods, 2 CPU requests, 4Gi memory requests.

### Q15 (5 pts) Scheduled pod to specific node
Place a pod `pinned` (image `nginx`) on node `k3s-agent2` without using the scheduler.

### Q16 (7 pts) Fix broken pod
Apply `manifests/cka-mock-A.yaml`. The pod `broken-api` is not Ready. Diagnose and fix.

### Q17 (8 pts) Fix broken Service
Apply `manifests/cka-mock-B.yaml`. Service `web-svc` has no endpoints even though `web` pods exist. Fix.

### Q18 (9 pts) Fix broken cluster node
`k3s-agent2` is reported as `NotReady` (simulate via the script in `manifests/cka-mock-C.sh`). Restore it without restarting the container.

---

**When you finish:**
- Score yourself with `solutions.md` (question weights add to 100 pts).
- 66 pts = pass.
- Anything under 80 pts = redo weak areas before registering.
