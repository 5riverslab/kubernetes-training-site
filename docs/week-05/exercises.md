# Week 5 — Exercises

> 50 minutes. Namespace: `week5`.

### Ex 5.1 — emptyDir shared volume (8 min)
Create a pod `twin` with two busybox containers:
- `writer`: `sh -c "i=0; while true; do echo line-$i >> /shared/out.log; i=$((i+1)); sleep 2; done"`
- `reader`: `sh -c "tail -f /shared/out.log"`

They share an `emptyDir` at `/shared`. Verify reader sees writer's output:
```bash
kubectl logs twin -c reader
```

### Ex 5.2 — Static PV + PVC (15 min)
Create:
- A PV `pv-static` — 500Mi, RWO, `storageClassName: manual`, `hostPath: /tmp/pv-static`
- A PVC `pvc-static` — 300Mi, RWO, `storageClassName: manual`
Verify the PVC goes `Bound` to `pv-static`.

Mount `pvc-static` in a pod `data-user` (image `busybox:1.36`, sleep 3600) at `/data`. Write `hello` to `/data/greeting.txt`, delete the pod, recreate it, confirm the file is still there.

### Ex 5.3 — Dynamic PVC (5 min)
Create a PVC `pvc-dyn` (1Gi, RWO) without a `storageClassName`. Verify:
- A PV was created automatically
- Status is `Bound`
- The SC in use is `local-path`

### Ex 5.4 — Debug a stuck PVC (10 min)
Apply this bad PVC:
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: pvc-bad, namespace: week5 }
spec:
  accessModes: [ReadWriteMany]
  resources: { requests: { storage: 10Gi } }
  storageClassName: manual
```
It will stay `Pending`. Explain why in one sentence, then fix it by adjusting either the PVC or by creating a matching PV.

### Ex 5.5 — StatefulSet with per-pod storage (12 min)
Create:
- Headless service `nginx-h` (`clusterIP: None`, selector `app: nginx`, port 80)
- StatefulSet `nginx` — 3 replicas of `nginx:1.27-alpine`, `volumeClaimTemplates` requesting 256Mi at `/usr/share/nginx/html`

Verify:
- Pods are named `nginx-0`, `nginx-1`, `nginx-2` and come up in order
- PVCs `www-nginx-0`, `www-nginx-1`, `www-nginx-2` exist
- Write different content into each pod's `/usr/share/nginx/html/index.html` and confirm each pod serves its own content.

### Ex 5.6 — Clean up (1 min)
```bash
kubectl delete ns week5
kubectl get pv    # Retain PVs remain — clean up manually if so
```

Solutions: [`solutions.md`](solutions.md).
