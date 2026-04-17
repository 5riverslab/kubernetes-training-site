# Week 3 — Configuration

**Time budget:** 4-5 hours | **CKA domain:** Workloads & Scheduling (remaining bits)

## The problem

Hard-coding config in your container image is terrible. You'd rebuild for every environment change. Kubernetes gives you three primitives to inject config at runtime:

| Primitive | What it holds | Mounted or env? |
|-----------|---------------|-----------------|
| **ConfigMap** | Plain-text config | Both |
| **Secret** | Base64-encoded sensitive data | Both |
| **Downward API** | Info *about* the pod (name, labels, node) | Both |

---

## 3.1 ConfigMaps

### Three ways to create

```bash
# 1. From literals
kubectl create configmap app-config \
  --from-literal=APP_ENV=production \
  --from-literal=LOG_LEVEL=info

# 2. From a file (key = filename, value = contents)
kubectl create configmap nginx-conf --from-file=./nginx.conf

# 3. From an env-file (key=value per line)
kubectl create configmap env-config --from-env-file=./app.env
```

Inspect:
```bash
kubectl get cm app-config -o yaml
kubectl describe cm app-config
```

### Consume in a pod — three patterns

**Pattern A: individual env vars**
```yaml
env:
- name: APP_ENV
  valueFrom:
    configMapKeyRef:
      name: app-config
      key: APP_ENV
```

**Pattern B: import all keys as env vars**
```yaml
envFrom:
- configMapRef:
    name: app-config
```

**Pattern C: mount as files (one file per key)**
```yaml
volumeMounts:
- name: config-volume
  mountPath: /etc/app-config
volumes:
- name: config-volume
  configMap:
    name: app-config
```

**Important:** env-var injection is done at pod start — updating the ConfigMap does NOT update existing pods. Mounted ConfigMaps, on the other hand, are updated in the pod within ~60 seconds (kubelet sync).

---

## 3.2 Secrets

Same shape as ConfigMaps but values are base64-encoded and treated as sensitive. Note: base64 is *not* encryption — anyone with `get secret` permission sees the plaintext.

```bash
# Generic (opaque)
kubectl create secret generic db-creds \
  --from-literal=username=admin \
  --from-literal=password='s3cr3t!'

# Docker registry
kubectl create secret docker-registry ghcr-pull \
  --docker-server=ghcr.io \
  --docker-username=<user> \
  --docker-password=<token> \
  --docker-email=<email>

# TLS
kubectl create secret tls tls-cert \
  --cert=./server.crt --key=./server.key
```

### Consume

```yaml
env:
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: db-creds
      key: password
# or mounted as files
volumes:
- name: creds
  secret:
    secretName: db-creds
    defaultMode: 0400
```

### Pulling from private registries

```yaml
spec:
  imagePullSecrets:
  - name: ghcr-pull
  containers:
  - ...
```

---

## 3.3 The Downward API

Inject pod metadata into the container:

```yaml
env:
- name: MY_POD_NAME
  valueFrom:
    fieldRef:
      fieldPath: metadata.name
- name: MY_NODE_NAME
  valueFrom:
    fieldRef:
      fieldPath: spec.nodeName
- name: MY_POD_IP
  valueFrom:
    fieldRef:
      fieldPath: status.podIP
- name: MY_CPU_REQUEST
  valueFrom:
    resourceFieldRef:
      containerName: app
      resource: requests.cpu
```

Useful for logs (which pod emitted this?) and sharding (which replica am I?).

---

## 3.4 Environment variables: all the shapes

```yaml
env:
# 1. Plain
- name: APP_NAME
  value: "myapp"
# 2. From ConfigMap
- name: LOG_LEVEL
  valueFrom: { configMapKeyRef: { name: app-config, key: LOG_LEVEL } }
# 3. From Secret
- name: DB_PASS
  valueFrom: { secretKeyRef: { name: db-creds, key: password } }
# 4. From Downward API
- name: POD_IP
  valueFrom: { fieldRef: { fieldPath: status.podIP } }
# 5. Interpolation (previous env vars with $())
- name: CONNECTION
  value: "postgres://$(DB_USER):$(DB_PASS)@db:5432/mydb"
```

---

## 3.5 Mounting ConfigMap/Secret keys selectively

Sometimes a ConfigMap has many keys but you want only one in a specific path:

```yaml
volumes:
- name: nginx-config
  configMap:
    name: nginx-conf
    items:
    - key: nginx.conf
      path: default.conf       # will end up at /etc/nginx/conf.d/default.conf
```

---

## 3.6 Resource requests & limits (revisited)

Already seen in Week 2, but they live conceptually with configuration:

```yaml
resources:
  requests: { cpu: "250m", memory: "256Mi" }
  limits:   { cpu: "500m", memory: "512Mi" }
```

### LimitRange — per-namespace defaults

```yaml
apiVersion: v1
kind: LimitRange
metadata: { name: default-limits, namespace: week3 }
spec:
  limits:
  - type: Container
    default: { cpu: "500m", memory: "256Mi" }        # applied as limit
    defaultRequest: { cpu: "100m", memory: "64Mi" }  # applied as request
    max: { cpu: "2", memory: "2Gi" }
```

Any pod created in `week3` without explicit requests/limits gets these.

### ResourceQuota — total caps per namespace

```yaml
apiVersion: v1
kind: ResourceQuota
metadata: { name: team-quota, namespace: week3 }
spec:
  hard:
    requests.cpu: "4"
    requests.memory: "8Gi"
    limits.cpu: "8"
    limits.memory: "16Gi"
    pods: "20"
```

These are CKA favorites — you'll see at least one LimitRange/ResourceQuota question.

---

## Summary

- [ ] Create ConfigMaps and Secrets three ways each
- [ ] Consume them as env vars, envFrom, and volume mounts
- [ ] Know which consumption styles auto-update and which don't
- [ ] Use the Downward API for pod-self-awareness
- [ ] Write a LimitRange and ResourceQuota

Drills: [`exercises.md`](exercises.md).
