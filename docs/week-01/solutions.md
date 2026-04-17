# Week 1 — Solutions

### Ex 1.1

```bash
kubectl create namespace week1
kubectl config set-context --current --namespace=week1
```

### Ex 1.2

```bash
kubectl run shell --image=busybox:1.36 --command -- sleep infinity
kubectl get pod shell
```

> Note the `--command --` separator. Without it, busybox tries to exec `sleep` as an arg.

### Ex 1.3

```bash
kubectl run web --image=nginx:1.27-alpine --port=80 \
  --dry-run=client -o yaml > web.yaml
```

### Ex 1.4

```bash
kubectl apply -f web.yaml
kubectl label pod web tier=frontend env=dev
```

### Ex 1.5

```bash
kubectl get pods -l tier=frontend --show-labels
```

### Ex 1.6

```bash
kubectl logs web
kubectl exec -it web -- sh
  nginx -v
  exit
```

### Ex 1.7

```bash
kubectl run broken --image=nginx:this-tag-does-not-exist
kubectl get pod broken                 # STATUS: ErrImagePull or ImagePullBackOff
kubectl describe pod broken | tail -20 # Events show: Failed to pull image... manifest unknown
```

Answer: phase `Pending`, container waiting state `ImagePullBackOff`, reason "manifest unknown" / "not found".

### Ex 1.8

```bash
kubectl delete pod broken --grace-period=0 --force
# or, with your alias:
kubectl delete pod broken $now
```

### Ex 1.9

```yaml
# multi.yaml
apiVersion: v1
kind: Pod
metadata:
  name: multi
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
  - name: helper
    image: busybox:1.36
    command: ["sleep", "3600"]
```

```bash
kubectl apply -f multi.yaml
kubectl get pod multi              # READY 2/2
kubectl logs multi -c helper       # -c selects the container
```

### Ex 1.10

```bash
kubectl delete namespace week1
```

This is the fastest way to clean up — deleting a namespace cascades to every object in it.

---

**If anything surprised you**, re-read the relevant section of [`lab.md`](lab.md). Muscle memory is the goal.
