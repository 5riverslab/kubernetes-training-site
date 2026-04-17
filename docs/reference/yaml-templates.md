# YAML Templates — copy/paste ready

Starter blocks for the objects you'll write most often. Each one is minimally complete. Edit field-by-field to match the task.

## Namespace

```yaml
apiVersion: v1
kind: Namespace
metadata: { name: my-ns }
```

## Pod (single container)

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: my-pod
  namespace: default
  labels: { app: my-pod }
spec:
  containers:
  - name: main
    image: nginx:1.27-alpine
    ports: [{ containerPort: 80 }]
    resources:
      requests: { cpu: "100m", memory: "128Mi" }
      limits:   { cpu: "500m", memory: "256Mi" }
```

## Multi-container pod

```yaml
apiVersion: v1
kind: Pod
metadata: { name: multi }
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
  - name: sidecar
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
```

## Init container

```yaml
spec:
  initContainers:
  - name: wait-for-db
    image: busybox:1.36
    command: ["sh","-c","until nslookup db; do sleep 2; done"]
  containers:
  - name: app
    image: my-app
```

## Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate: { maxUnavailable: 1, maxSurge: 1 }
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        resources:
          requests: { cpu: "100m", memory: "128Mi" }
          limits:   { cpu: "500m", memory: "256Mi" }
        readinessProbe:
          httpGet: { path: /, port: 80 }
          initialDelaySeconds: 5
          periodSeconds: 10
        livenessProbe:
          tcpSocket: { port: 80 }
          initialDelaySeconds: 15
          periodSeconds: 20
```

## DaemonSet

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata: { name: logger }
spec:
  selector: { matchLabels: { app: logger } }
  template:
    metadata: { labels: { app: logger } }
    spec:
      containers:
      - name: c
        image: fluent/fluent-bit:3.0
```

## StatefulSet

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata: { name: db }
spec:
  serviceName: db
  replicas: 3
  selector:
    matchLabels: { app: db }
  template:
    metadata:
      labels: { app: db }
    spec:
      containers:
      - name: mysql
        image: mysql:8.4
        env: [{ name: MYSQL_ROOT_PASSWORD, value: root }]
        volumeMounts: [{ name: data, mountPath: /var/lib/mysql }]
  volumeClaimTemplates:
  - metadata: { name: data }
    spec:
      accessModes: [ReadWriteOnce]
      resources: { requests: { storage: 1Gi } }
```

## Job

```yaml
apiVersion: batch/v1
kind: Job
metadata: { name: one-off }
spec:
  backoffLimit: 4
  completions: 1
  parallelism: 1
  template:
    spec:
      restartPolicy: OnFailure
      containers:
      - { name: j, image: busybox:1.36, command: ["sh","-c","echo hi"] }
```

## CronJob

```yaml
apiVersion: batch/v1
kind: CronJob
metadata: { name: every-5 }
spec:
  schedule: "*/5 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - { name: c, image: busybox:1.36, command: ["sh","-c","date"] }
```

## Service (ClusterIP)

```yaml
apiVersion: v1
kind: Service
metadata: { name: web }
spec:
  selector: { app: web }
  ports:
  - { name: http, port: 80, targetPort: 80 }
```

## Service (NodePort)

```yaml
apiVersion: v1
kind: Service
metadata: { name: web }
spec:
  type: NodePort
  selector: { app: web }
  ports:
  - { port: 80, targetPort: 80, nodePort: 30080 }
```

## Headless Service

```yaml
apiVersion: v1
kind: Service
metadata: { name: db }
spec:
  clusterIP: None
  selector: { app: db }
  ports: [{ port: 3306 }]
```

## Ingress

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  tls:
  - hosts: [web.example.com]
    secretName: tls-cert
  rules:
  - host: web.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web
            port: { number: 80 }
```

## ConfigMap

```yaml
apiVersion: v1
kind: ConfigMap
metadata: { name: cfg }
data:
  APP_ENV: production
  config.yaml: |
    server:
      port: 8080
```

## Secret

```yaml
apiVersion: v1
kind: Secret
metadata: { name: s }
type: Opaque
stringData:
  username: admin
  password: s3cr3t
```

## PersistentVolume / PersistentVolumeClaim

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: { name: pv-1 }
spec:
  capacity: { storage: 1Gi }
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: { path: /mnt/data/pv-1 }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: pvc-1 }
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: { requests: { storage: 500Mi } }
```

## StorageClass

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: { name: fast }
provisioner: kubernetes.io/no-provisioner    # for manual/local
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

## NetworkPolicy — default deny ingress

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny }
spec:
  podSelector: {}
  policyTypes: [Ingress]
```

## NetworkPolicy — allow from labeled pods

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-frontend }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: { matchLabels: { app: frontend } }
    ports: [{ protocol: TCP, port: 8080 }]
```

## ServiceAccount + Role + RoleBinding

```yaml
apiVersion: v1
kind: ServiceAccount
metadata: { name: reader }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { name: pod-reader }
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get","list","watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: reader-rb }
subjects:
- kind: ServiceAccount
  name: reader
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
```

## ResourceQuota + LimitRange

```yaml
apiVersion: v1
kind: ResourceQuota
metadata: { name: quota }
spec:
  hard:
    pods: "20"
    requests.cpu: "4"
    requests.memory: 8Gi
    limits.cpu: "8"
    limits.memory: 16Gi
---
apiVersion: v1
kind: LimitRange
metadata: { name: defaults }
spec:
  limits:
  - type: Container
    default: { cpu: 500m, memory: 256Mi }
    defaultRequest: { cpu: 100m, memory: 64Mi }
    max: { cpu: "2", memory: 2Gi }
```

## HorizontalPodAutoscaler

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: { name: web }
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```
