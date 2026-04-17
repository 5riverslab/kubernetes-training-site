# Week 2 — Solutions

### Ex 2.1

```bash
kubectl create ns week2 && kubectl config set-context --current --namespace=week2
kubectl create deployment api --image=hashicorp/http-echo:1.0 --replicas=4 $do > api.yaml
```

Edit `api.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: week2
spec:
  replicas: 4
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
      maxSurge: 1
  selector:
    matchLabels: { app: api }
  template:
    metadata:
      labels: { app: api }
    spec:
      containers:
      - name: http-echo
        image: hashicorp/http-echo:1.0
        args: ["-text=hello"]
        ports: [{ containerPort: 5678 }]
        resources:
          requests: { cpu: "50m", memory: "64Mi" }
```

```bash
kubectl apply -f api.yaml
kubectl rollout status deployment/api
```

### Ex 2.2

```bash
kubectl set image deployment/api http-echo=hashicorp/http-echo:1.0.0
kubectl rollout status deployment/api        # will hang — Ctrl-C
kubectl rollout undo deployment/api
kubectl rollout status deployment/api
kubectl get deploy api                         # 4/4 Ready
```

### Ex 2.3

```yaml
# daemonset.yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-time
spec:
  selector: { matchLabels: { app: node-time } }
  template:
    metadata:
      labels: { app: node-time }
    spec:
      containers:
      - name: t
        image: busybox:1.36
        command: ["sh","-c","while true; do date; sleep 60; done"]
```

```bash
kubectl apply -f daemonset.yaml
kubectl get ds,po -o wide
```

You should see 2 pods (on agent1 and agent2). Server node is tainted, so no pod lands there by default.

### Ex 2.4

```yaml
# job.yaml
apiVersion: batch/v1
kind: Job
metadata: { name: batch-work }
spec:
  completions: 6
  parallelism: 3
  backoffLimit: 2
  template:
    spec:
      restartPolicy: OnFailure
      containers:
      - name: w
        image: busybox:1.36
        command: ["sh","-c","echo task $(hostname); sleep 5"]
```

```bash
kubectl apply -f job.yaml
kubectl get jobs,pods --watch
# Expect "batch-work   6/6" when done
```

### Ex 2.5

```yaml
# cronjob.yaml
apiVersion: batch/v1
kind: CronJob
metadata: { name: cleanup }
spec:
  schedule: "*/2 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: c
            image: busybox:1.36
            command: ["sh","-c","echo running at $(date)"]
```

```bash
kubectl apply -f cronjob.yaml
kubectl get cj,jobs
```

### Ex 2.6

```yaml
# probed.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: probed }
spec:
  replicas: 2
  selector: { matchLabels: { app: probed } }
  template:
    metadata:
      labels: { app: probed }
    spec:
      containers:
      - name: n
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        readinessProbe:
          httpGet: { path: /, port: 80 }
          initialDelaySeconds: 5
          periodSeconds: 10
        livenessProbe:
          tcpSocket: { port: 80 }
          initialDelaySeconds: 15
          periodSeconds: 20
```

### Ex 2.7

```bash
kubectl delete namespace week2
```
