# Week 3 — Exercises

> 50 minutes. Namespace: `week3`.

### Ex 3.1 — ConfigMap from literals (5 min)

Create a ConfigMap `app-config` in `week3` with keys:
- `APP_ENV=staging`
- `MAX_CONNS=100`
- `GREETING=hello-from-k8s`

### Ex 3.2 — Consume as envFrom (10 min)

Create a pod `reader` from image `busybox:1.36` that runs
`["sh","-c","env | grep -E 'APP_ENV|MAX_CONNS|GREETING'; sleep 3600"]`.

All three ConfigMap keys should appear as environment variables (use `envFrom`).

Verify with `kubectl exec reader -- env | grep GREETING`.

### Ex 3.3 — Mount a ConfigMap as files (10 min)

Create a ConfigMap `nginx-site` with a single key `default.conf` containing:

```
server {
  listen 80;
  location / { return 200 "hi from configmap\n"; }
}
```

Create a Deployment `site` (image `nginx:1.27-alpine`, 1 replica) that mounts this ConfigMap at `/etc/nginx/conf.d/`. Port-forward and confirm you get `hi from configmap`.

### Ex 3.4 — Secret (7 min)

Create a Secret `db-creds` with `username=admin` and `password=Passw0rd!`. Then create a pod `client` from `busybox:1.36` that:
- exposes `DB_USER` and `DB_PASS` as env vars from the secret
- sleeps forever

Verify `kubectl exec client -- env | grep DB_`.

### Ex 3.5 — Downward API (8 min)

Create a pod `whoami` from `busybox:1.36` with command `["sh","-c","echo POD=$POD_NAME NODE=$NODE_NAME IP=$POD_IP; sleep 3600"]`. Wire `POD_NAME`, `NODE_NAME`, `POD_IP` via Downward API. Verify with `kubectl logs whoami`.

### Ex 3.6 — ResourceQuota (7 min)

Create a ResourceQuota in `week3` capping the namespace at:
- 2 CPU requests
- 2Gi memory requests
- 10 pods total

Try to schedule a Deployment with 20 replicas. What happens? Fix the Deployment to respect the quota.

### Ex 3.7 — Clean up (1 min)

```bash
kubectl delete namespace week3
```

Solutions: [`solutions.md`](solutions.md).
