# Week 2 — Exercises

> Target time: 60 minutes. All work in namespace `week2`.

---

### Ex 2.1 — Deployment from YAML (8 min)

Create a Deployment `api` in namespace `week2`:
- image `hashicorp/http-echo:1.0` with args `["-text=hello"]`
- 4 replicas, container port 5678
- RollingUpdate with `maxUnavailable: 1`, `maxSurge: 1`
- CPU request `50m`, memory request `64Mi`

Write the YAML yourself (you can start from `kubectl create deployment ... $do`).

### Ex 2.2 — Rollout & rollback (10 min)

1. Change the image of `api` to `hashicorp/http-echo:1.0.0` (non-existent tag).
2. Observe that the rollout hangs.
3. Rollback to the previous revision.
4. Confirm all 4 replicas are Ready again.

### Ex 2.3 — DaemonSet (7 min)

Create a DaemonSet `node-time` that runs image `busybox:1.36` with command `["sh","-c","while true; do date; sleep 60; done"]`.

Verify there is one pod per worker node.

### Ex 2.4 — Parallel Job (10 min)

Create a Job `batch-work` that uses image `busybox:1.36` to run `["sh","-c","echo task $(hostname); sleep 5"]`. Requirements:
- `completions: 6`
- `parallelism: 3`
- `backoffLimit: 2`

Watch the pods and confirm the Job reports 6/6 completions.

### Ex 2.5 — CronJob (8 min)

Create a CronJob `cleanup` that runs every 2 minutes, image `busybox:1.36`, command `["sh","-c","echo running at $(date)"]`. After 5 minutes, confirm 2-3 Job objects have been created.

### Ex 2.6 — Probes (10 min)

Create a Deployment `probed` with image `nginx:1.27-alpine`, 2 replicas:
- `readinessProbe` → HTTP GET `/` on port 80, initial delay 5s, period 10s
- `livenessProbe` → TCP socket on port 80, initial delay 15s, period 20s

Verify both replicas become `READY`.

### Ex 2.7 — Clean up (2 min)

Delete the entire `week2` namespace.

---

**Stretch goal:** re-do Ex 2.1 using only `kubectl create deployment ... $do | kubectl patch -f - --patch ... | kubectl apply -f -`. This is overkill but builds fluency.

Solutions: [`solutions.md`](solutions.md).
