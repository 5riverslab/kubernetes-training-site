# Week 8 — Mock Exam Solutions

**Target timings per question are in parentheses.**

### Q1 (3-4 min)
```bash
kubectl create deploy frontend --image=nginx:1.27-alpine --replicas=3 -n exam $do > fe.yaml
```
Edit `fe.yaml` to add probe + resources; apply.

### Q2 (30 sec)
```bash
kubectl expose deploy frontend -n exam --port=80
```

### Q3 (2 min)
```bash
kubectl create cm feconfig -n exam --from-literal=APP_ENV=prod --from-literal=LOG_LEVEL=warn
kubectl set env deploy/frontend -n exam --from=configmap/feconfig
# OR edit Deployment spec and add envFrom
kubectl rollout status deploy/frontend -n exam
```

### Q4 (3 min)
```bash
kubectl create secret generic tls -n exam \
  --from-literal=tls.crt=dummy-crt --from-literal=tls.key=dummy-key
kubectl edit deploy frontend -n exam
# add volume + volumeMount with readOnly: true
```

### Q5 (20 sec)
```bash
kubectl scale deploy/frontend -n exam --replicas=5
```

### Q6 (2 min)
```bash
kubectl set image deploy/frontend -n exam nginx=nginx:1.28-alpine
kubectl rollout status deploy/frontend -n exam
kubectl rollout undo deploy/frontend -n exam
```

### Q7 (3 min)
```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata: { name: logger, namespace: exam }
spec:
  selector: { matchLabels: { app: logger } }
  template:
    metadata: { labels: { app: logger } }
    spec:
      containers:
      - name: log
        image: busybox:1.36
        command: ["sh","-c","while true; do date; sleep 60; done"]
```

### Q8 (3 min)
```yaml
apiVersion: batch/v1
kind: CronJob
metadata: { name: backup-stub, namespace: exam }
spec:
  schedule: "*/3 * * * *"
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: b
            image: busybox:1.36
            command: ["sh","-c","echo backup done at $(date)"]
```

### Q9 (4 min)
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data, namespace: exam }
spec:
  accessModes: [ReadWriteOnce]
  resources: { requests: { storage: 500Mi } }
---
apiVersion: v1
kind: Pod
metadata: { name: recorder, namespace: exam }
spec:
  containers:
  - name: r
    image: busybox:1.36
    command: ["sh","-c","while true; do date >> /data/log; sleep 10; done"]
    volumeMounts: [{ name: d, mountPath: /data }]
  volumes:
  - name: d
    persistentVolumeClaim: { claimName: data }
```
Test:
```bash
kubectl exec recorder -n exam -- tail -3 /data/log
kubectl delete pod recorder -n exam
kubectl apply -f recorder.yaml
kubectl exec recorder -n exam -- tail -5 /data/log
```

### Q10 (3 min)
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: { name: frontend-ing, namespace: exam }
spec:
  ingressClassName: nginx
  rules:
  - host: exam.lab.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend: { service: { name: frontend, port: { number: 80 } } }
```

### Q11 (4 min)
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny, namespace: exam }
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-lb, namespace: exam }
spec:
  podSelector: { matchLabels: { app: frontend } }
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: { matchLabels: { role: loadbalancer } }
    ports: [{ protocol: TCP, port: 80 }]
```

### Q12 (3 min)
```bash
kubectl create sa readonly -n exam
kubectl create role ro --verb=get,list,watch --resource=pods,services,deployments -n exam
kubectl create rolebinding ro-b --role=ro --serviceaccount=exam:readonly -n exam
kubectl auth can-i list pods -n exam --as=system:serviceaccount:exam:readonly
```

### Q13 (4 min)
```bash
kubectl taint node k3s-agent1 reserved=critical:NoSchedule
kubectl label node k3s-agent1 role=critical --overwrite
```
```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: critical-app, namespace: exam }
spec:
  replicas: 2
  selector: { matchLabels: { app: ca } }
  template:
    metadata: { labels: { app: ca } }
    spec:
      nodeSelector: { role: critical }
      tolerations:
      - { key: reserved, operator: Equal, value: critical, effect: NoSchedule }
      containers:
      - { name: n, image: nginx:1.27-alpine }
```

### Q14 (2 min)
```yaml
apiVersion: v1
kind: ResourceQuota
metadata: { name: exam-quota, namespace: exam }
spec:
  hard:
    pods: "10"
    requests.cpu: "2"
    requests.memory: 4Gi
```

### Q15 (1 min)
```yaml
apiVersion: v1
kind: Pod
metadata: { name: pinned, namespace: exam }
spec:
  nodeName: k3s-agent2
  containers:
  - { name: n, image: nginx:1.27-alpine }
```

### Q16 (5 min)
Most likely issue in `cka-mock-A.yaml`: readiness probe points at wrong port OR env var references missing ConfigMap. Use triage flow:
```bash
kubectl describe pod broken-api -n exam | tail -30
kubectl logs broken-api -n exam --previous
```
Fix with `kubectl edit pod broken-api` or patch.

### Q17 (6 min)
```bash
kubectl get ep web-svc -n exam
# no endpoints → check selector
kubectl describe svc web-svc -n exam
kubectl get pods -n exam --show-labels
# fix the selector or the pod labels to match
kubectl patch svc web-svc -n exam --type=merge -p '{"spec":{"selector":{"app":"web"}}}'
```

### Q18 (7 min)
`cka-mock-C.sh` stops the agent's container runtime. Fix:
```bash
docker exec k3s-agent2 ps aux | grep k3s   # is the process running?
docker restart k3s-agent2                  # simplest: restart the k3s-agent container
kubectl get nodes                          # wait for Ready
```
If restart is not allowed, connect into the container and start k3s-agent by hand. For a real (kubeadm) cluster, the equivalent is `systemctl start kubelet`.

---

## Scoring
- 0-66 pts: keep drilling
- 66-80 pts: pass but tight — redo Weeks 4 & 7
- 80+ pts: register for the exam this week
