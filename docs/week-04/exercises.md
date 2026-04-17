# Week 4 — Exercises

> 70 minutes. Namespace: `week4`.

### Ex 4.1 — ClusterIP service (7 min)
Deploy 3 replicas of `hashicorp/http-echo:1.0` (args `-text=v1`, port 5678). Expose as ClusterIP Service `echo` on port 80 → targetPort 5678. Verify with a temp curl pod.

### Ex 4.2 — Fix a broken Service (10 min)
Apply this intentionally-broken manifest:
```yaml
apiVersion: v1
kind: Service
metadata: { name: web-broken, namespace: week4 }
spec:
  selector: { app: webzzz }              # typo!
  ports: [{ port: 80, targetPort: 80 }]
```
Without deleting or recreating, fix it in-place and show that `kubectl get endpoints web-broken` now has IPs.

### Ex 4.3 — NodePort (7 min)
Change the `echo` Service from Ex 4.1 to NodePort on port 30500. Port-forward to it and confirm the response is still `v1`.

### Ex 4.4 — Headless service (5 min)
Create a headless service `echo-h` selecting the same pods. DNS-query it from a netshoot pod and verify you get *three A records* (one per pod), not a single VIP.

### Ex 4.5 — Ingress (15 min)
Install ingress-nginx (see lab). Deploy two apps:
- `app-a`: `hashicorp/http-echo:1.0 -text=A`, port 5678, Service `app-a`
- `app-b`: `hashicorp/http-echo:1.0 -text=B`, port 5678, Service `app-b`

Write an Ingress that routes:
- `Host: demo.lab.local` `/a*` → `app-a`
- `Host: demo.lab.local` `/b*` → `app-b`

Test with curl and custom `Host:` header.

### Ex 4.6 — NetworkPolicy — deny all then allow (15 min)
In a namespace `week4-np`:
1. Deploy a pod `server` (`nginx:1.27-alpine`) labeled `role=server`.
2. Deploy a pod `client-allowed` (`busybox:1.36`, `sleep 3600`) labeled `role=client-ok`.
3. Deploy a pod `client-denied` (`busybox:1.36`, `sleep 3600`) labeled `role=client-bad`.
4. Write a default-deny ingress NetworkPolicy for the namespace.
5. Write a second NetworkPolicy allowing ingress to `role=server` from `role=client-ok` only.

(If your CNI doesn't enforce, still submit correct YAML — `kubectl apply` should succeed and resources should match the intent.)

### Ex 4.7 — Service DNS shortcuts (5 min)
From a temp pod inside `week4`, confirm that ALL of these resolve to the same VIP:
- `echo`
- `echo.week4`
- `echo.week4.svc.cluster.local`

### Ex 4.8 — Clean up (1 min)
`kubectl delete ns week4 week4-np`.

Solutions: [`solutions.md`](solutions.md).
