---
title: Print View — Cheat Sheet + Templates
description: A single printable page combining the kubectl cheat sheet and YAML templates. Print double-sided.
hide:
  - navigation
  - toc
  - feedback
---

# :material-printer: Exam day print pack

This page merges the **kubectl cheat sheet** and the **YAML templates** into a single printable document. Nothing extra — just the material you'll want in front of you during practice.

!!! tip "How to print"
    Use your browser's print dialog (`Ctrl/⌘ + P`). Recommended: **A4 or Letter, landscape or portrait, margins: minimum, background graphics: on**. Everything below is styled for a 2-column print layout so it fits cleanly.

<div class="print-note no-print" markdown>
For the best readability on paper: switch to **light mode** in the theme toggle before printing.
</div>

<hr class="print-divider">

<!--
  The content below is intentionally duplicated from the reference pages so the
  print version is a single self-contained document. Keep in sync with:
    - reference/kubectl-cheatsheet.md
    - reference/yaml-templates.md
-->

# kubectl Cheat Sheet

## Setup (top of every exam task)

```bash
alias k=kubectl
complete -F __start_kubectl k
export do='--dry-run=client -o yaml'
export now='--grace-period=0 --force'
kubectl config use-context <given-context>
kubectl config set-context --current --namespace=<ns>
```

## Context & config

```bash
kubectl config get-contexts
kubectl config current-context
kubectl config use-context <name>
kubectl config view --minify
```

## Get / describe

```bash
k get <kind> [name] -n <ns>
k get <kind> -A                       # all namespaces
k get <kind> -o wide                  # extra columns
k get <kind> -o yaml                  # full YAML
k get <kind> -o jsonpath='{.items[*].metadata.name}'
k get <kind> -l app=web,tier=front    # label selector
k describe <kind> <name>
```

## Create imperatively

```bash
k run web --image=nginx $do > pod.yaml
k create deploy web --image=nginx --replicas=3 $do > deploy.yaml
k create ns foo
k create cm app --from-literal=FOO=bar
k create secret generic db --from-literal=u=a --from-literal=p=b
k create role r --verb=get,list --resource=pods
k create rolebinding rb --role=r --serviceaccount=ns:bob
k expose deploy web --port=80 --target-port=80
k create ingress ing --rule="web.local/*=web:80"
```

## Apply / edit / patch

```bash
k apply -f file.yaml
k edit <kind> <name>
k patch <kind> <name> -p '{"spec":{"replicas":5}}'
k replace --force -f file.yaml
```

## Scale & rollout

```bash
k scale deploy/web --replicas=5
k set image deploy/web nginx=nginx:1.28
k rollout status deploy/web
k rollout history deploy/web
k rollout undo deploy/web
k rollout restart deploy/web
```

## Logs, exec, debug

```bash
k logs <pod> -c <container> --previous
k exec -it <pod> -- sh
k cp <pod>:/path ./local
k port-forward svc/web 8080:80
k top pods -A
k debug -it <pod> --image=nicolaka/netshoot --target=<c>
```

## Events & troubleshooting

```bash
k get events --sort-by=.lastTimestamp
k get ep <svc>                         # no endpoints => selector mismatch
k auth can-i <verb> <resource> --as=<user|sa>
k explain pod.spec.containers --recursive
```

## Node admin

```bash
k cordon <node>
k drain <node> --ignore-daemonsets --delete-emptydir-data
k uncordon <node>
k taint node <n> key=value:NoSchedule
k taint node <n> key-
k label node <n> disktype=ssd
```

## Etcd backup

```bash
ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /data/backup.db

ETCDCTL_API=3 etcdctl snapshot restore /data/backup.db \
  --data-dir /var/lib/etcd-new
```

## Kubeadm upgrade (short form)

```bash
# Control plane
kubeadm upgrade plan
apt install -y kubeadm=<v>-00
kubeadm upgrade apply v<v>
apt install -y kubelet=<v>-00 kubectl=<v>-00
systemctl daemon-reload && systemctl restart kubelet

# Workers
kubectl drain <node> --ignore-daemonsets
apt install -y kubeadm=<v>-00 && kubeadm upgrade node
apt install -y kubelet=<v>-00
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon <node>
```

<hr class="print-divider">

<div style="page-break-before: always;"></div>

# YAML Templates

## Pod

```yaml
apiVersion: v1
kind: Pod
metadata: { name: my-pod, labels: { app: my-pod } }
spec:
  containers:
  - name: main
    image: nginx:1.27-alpine
    ports: [{ containerPort: 80 }]
    resources:
      requests: { cpu: "100m", memory: "128Mi" }
      limits:   { cpu: "500m", memory: "256Mi" }
```

## Deployment (with probes)

```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: web }
spec:
  replicas: 3
  selector: { matchLabels: { app: web } }
  template:
    metadata: { labels: { app: web } }
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        readinessProbe:
          httpGet: { path: /, port: 80 }
          initialDelaySeconds: 5
        livenessProbe:
          tcpSocket: { port: 80 }
          initialDelaySeconds: 15
```

## Service / Ingress

```yaml
apiVersion: v1
kind: Service
metadata: { name: web }
spec:
  selector: { app: web }
  ports: [{ name: http, port: 80, targetPort: 80 }]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: { name: web }
spec:
  ingressClassName: nginx
  rules:
  - host: web.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend: { service: { name: web, port: { number: 80 } } }
```

## ConfigMap + Secret

```yaml
apiVersion: v1
kind: ConfigMap
metadata: { name: cfg }
data: { APP_ENV: production }
---
apiVersion: v1
kind: Secret
metadata: { name: s }
type: Opaque
stringData: { username: admin, password: s3cr3t }
```

## PV / PVC / StorageClass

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

## StatefulSet (with volumeClaimTemplates)

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata: { name: db }
spec:
  serviceName: db
  replicas: 3
  selector: { matchLabels: { app: db } }
  template:
    metadata: { labels: { app: db } }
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

## NetworkPolicy (default deny + allow from labeled pods)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny }
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-frontend }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: [Ingress]
  ingress:
  - from: [{ podSelector: { matchLabels: { app: frontend } } }]
    ports: [{ protocol: TCP, port: 8080 }]
```

## RBAC (SA + Role + RoleBinding)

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
      target: { type: Utilization, averageUtilization: 70 }
```

---

<div class="no-print" markdown>
[← Back to site home](../index.md){ .md-button } [Full reference pages](../reference/kubectl-cheatsheet.md){ .md-button .md-button--primary }
</div>
