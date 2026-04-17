# Week 7 — Solutions

### Ex 7.1 — ImagePullBackOff
```bash
kubectl describe pod p1 | tail
# Events: Failed to pull image "nginxx:latest": ... manifest unknown
kubectl set image pod/p1 c=nginx:1.27-alpine
# OR: kubectl edit pod p1 -> change image (most fields allowed on Pod)
```
Alternative if image field not editable: `kubectl delete pod p1; <apply fixed manifest>`.

### Ex 7.2 — CrashLoopBackOff
```bash
kubectl logs p2 --previous
# (nothing informative — just `echo starting`)
kubectl describe pod p2 | grep -A2 "Last State"
# Exit Code: 1
# Fix: edit command to stay alive
kubectl edit pod p2         # change command to ["sh","-c","sleep 3600"]
```
(Pod `command` is mutable on an existing Pod *if* you edit before the manifest is re-applied — often you'll need to recreate. The point is identifying the exit code.)

### Ex 7.3 — Wrong probe port
```bash
kubectl describe pod <p3-pod> | grep -A3 Readiness
# HTTP probe failed: dial tcp ...:8080: connect refused
kubectl edit deploy p3     # change probe port from 8080 to 80
```

### Ex 7.4 — Service selector
```bash
kubectl get ep p4-svc      # <none>
kubectl describe svc p4-svc
# Selector: application=p4
# Pods have label: app=p4
kubectl patch svc p4-svc -p '{"spec":{"selector":{"app":"p4"}}}'
kubectl get ep p4-svc      # 2 endpoint IPs
```

### Ex 7.5 — Pending resources
```bash
kubectl describe pod p5 | tail
# Events: 0/3 nodes are available: 3 Insufficient cpu, 3 Insufficient memory
kubectl edit pod p5    # requests: cpu 100m, memory 64Mi
```
(Resource requests are mutable on pod spec in many cases — but easiest is to re-apply with the fix.)

### Ex 7.6 — OOMKilled
```bash
kubectl get pod p6       # State: OOMKilled, reason Memory limit
kubectl edit pod p6      # raise limits.memory to 256Mi
```

### Ex 7.7 — RBAC
```bash
kubectl create sa dev
kubectl create role pods-ro --verb=get,list --resource=pods
kubectl create rolebinding dev-pods-ro --role=pods-ro --serviceaccount=week7:dev

kubectl run kctl --image=bitnami/kubectl:1.29 --serviceaccount=dev --command -- sleep 3600
kubectl exec -it kctl -- kubectl get pods
```

### Ex 7.8 — Taint + nodeSelector
```bash
kubectl taint node k3s-agent1 critical=yes:NoSchedule
kubectl label node k3s-agent1 critical=yes
```
```yaml
# p8.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: p8 }
spec:
  replicas: 2
  selector: { matchLabels: { app: p8 } }
  template:
    metadata: { labels: { app: p8 } }
    spec:
      nodeSelector: { critical: "yes" }
      tolerations:
      - { key: critical, operator: Equal, value: "yes", effect: NoSchedule }
      containers:
      - { name: n, image: nginx:1.27-alpine }
```

### Ex 7.9 — Ingress 404
```bash
kubectl describe ingress <name>
# rules show /wrong → backend-service
kubectl edit ingress <name>     # change path: /wrong -> /
```

### Ex 7.10 — K3s node inspection
- **User:** root (inside container)
- **PID 1:** the `k3s agent` / `k3s server` binary — kubelet/kube-proxy/containerd are all *threads inside that one process*
- **Kubelet logs:** embedded into the k3s agent stderr — `docker logs k3s-agent1`
- In a "real" (kubeadm) cluster, `journalctl -u kubelet` is the command.

### Ex 7.11
```bash
kubectl delete ns week7
kubectl taint node k3s-agent1 critical-
kubectl label node k3s-agent1 critical-
```
