# Week 3 — Solutions

### Ex 3.1
```bash
kubectl create ns week3 && kubectl config set-context --current --namespace=week3
kubectl create cm app-config \
  --from-literal=APP_ENV=staging \
  --from-literal=MAX_CONNS=100 \
  --from-literal=GREETING=hello-from-k8s
```

### Ex 3.2
```yaml
apiVersion: v1
kind: Pod
metadata: { name: reader }
spec:
  containers:
  - name: r
    image: busybox:1.36
    command: ["sh","-c","env | grep -E 'APP_ENV|MAX_CONNS|GREETING'; sleep 3600"]
    envFrom:
    - configMapRef: { name: app-config }
```
```bash
kubectl apply -f reader.yaml
kubectl exec reader -- env | grep GREETING
```

### Ex 3.3
```bash
cat > default.conf <<'EOF'
server {
  listen 80;
  location / { return 200 "hi from configmap\n"; }
}
EOF
kubectl create cm nginx-site --from-file=default.conf
```
```yaml
# site.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: site }
spec:
  replicas: 1
  selector: { matchLabels: { app: site } }
  template:
    metadata:
      labels: { app: site }
    spec:
      containers:
      - name: n
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        volumeMounts:
        - name: conf
          mountPath: /etc/nginx/conf.d
      volumes:
      - name: conf
        configMap: { name: nginx-site }
```
```bash
kubectl apply -f site.yaml
kubectl port-forward deploy/site 8080:80 &
curl localhost:8080
```

### Ex 3.4
```bash
kubectl create secret generic db-creds \
  --from-literal=username=admin \
  --from-literal=password='Passw0rd!'
```
```yaml
# client.yaml
apiVersion: v1
kind: Pod
metadata: { name: client }
spec:
  containers:
  - name: c
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    env:
    - name: DB_USER
      valueFrom: { secretKeyRef: { name: db-creds, key: username } }
    - name: DB_PASS
      valueFrom: { secretKeyRef: { name: db-creds, key: password } }
```

### Ex 3.5
```yaml
apiVersion: v1
kind: Pod
metadata: { name: whoami }
spec:
  containers:
  - name: w
    image: busybox:1.36
    command: ["sh","-c","echo POD=$POD_NAME NODE=$NODE_NAME IP=$POD_IP; sleep 3600"]
    env:
    - name: POD_NAME
      valueFrom: { fieldRef: { fieldPath: metadata.name } }
    - name: NODE_NAME
      valueFrom: { fieldRef: { fieldPath: spec.nodeName } }
    - name: POD_IP
      valueFrom: { fieldRef: { fieldPath: status.podIP } }
```

### Ex 3.6
```yaml
# quota.yaml
apiVersion: v1
kind: ResourceQuota
metadata: { name: week3-quota }
spec:
  hard:
    requests.cpu: "2"
    requests.memory: "2Gi"
    pods: "10"
```

Attempt:
```bash
kubectl create deployment big --image=nginx --replicas=20
```
Only 10 pods schedule; the ReplicaSet reports `FailedCreate` events for the rest.

Fix: `kubectl scale deploy/big --replicas=8`, or remove the quota.

### Ex 3.7
```bash
kubectl delete namespace week3
```
