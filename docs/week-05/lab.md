# Week 5 — Storage

**Time budget:** 4-5 hours | **CKA domain:** Storage (10%)

Smallest domain on the exam, but you'll see 2-3 storage questions. Master the PV/PVC dance.

## The three storage concepts

| Object | Owned by | Scope | Analogy |
|--------|----------|-------|---------|
| **Volume** | The Pod | Lifecycle of the pod | A mounted disk |
| **PersistentVolume (PV)** | Cluster admin | Cluster-wide | A disk available to the cluster |
| **PersistentVolumeClaim (PVC)** | User (namespaced) | Namespace | A request for a disk |

Flow: **User creates PVC → Kubernetes finds or provisions a matching PV → PVC is Bound → Pod references PVC**.

---

## 5.1 Plain Volumes (ephemeral, pod-lifecycle)

Shared scratch space between containers in a pod:

```yaml
spec:
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh","-c","while true; do date >> /data/out.log; sleep 5; done"]
    volumeMounts:
    - { name: scratch, mountPath: /data }
  - name: reader
    image: busybox:1.36
    command: ["sh","-c","tail -f /data/out.log"]
    volumeMounts:
    - { name: scratch, mountPath: /data }
  volumes:
  - name: scratch
    emptyDir: {}                # deleted when the pod dies
```

Other volume types: `hostPath` (node directory — rarely used in prod), `configMap`, `secret`, `projected`, `downwardAPI`.

---

## 5.2 PersistentVolumes (PV) — admin-provisioned

A cluster-scoped resource describing actual storage. Example using `local` volume on one of our nodes:

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pv-local-1
spec:
  capacity: { storage: 1Gi }
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath:
    path: /mnt/k3s-data/pv-local-1
```

### Access modes (memorize)

| Mode | Abbr | Meaning |
|------|------|---------|
| ReadWriteOnce | RWO | Mounted read-write by a single node |
| ReadWriteMany | RWX | Mounted read-write by many nodes |
| ReadOnlyMany | ROX | Mounted read-only by many nodes |
| ReadWriteOncePod | RWOP | Single pod exclusive |

Most block storage = RWO. File/NFS = RWX.

### Reclaim policies

- `Retain` — PV is kept after PVC is deleted (manual cleanup)
- `Delete` — PV is deleted with the PVC (dynamic provisioning default)
- `Recycle` *(deprecated)* — scrubbed and reused

---

## 5.3 PersistentVolumeClaims (PVC) — user-requested

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data, namespace: week5 }
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests: { storage: 500Mi }
  storageClassName: manual
```

The PVC is **Bound** when a matching PV is found. The match rules:
- `storageClassName` must match
- PV capacity ≥ PVC request
- Access modes compatible
- `selector` (optional) matches PV labels

---

## 5.4 Dynamic provisioning — StorageClasses

Writing PVs by hand is painful. A **StorageClass** lets users request storage and have PVs *provisioned on the fly* by a CSI driver.

K3s ships with a default StorageClass `local-path`:

```bash
kubectl get sc
# NAME                   PROVISIONER             RECLAIMPOLICY   DEFAULT
# local-path (default)   rancher.io/local-path   Delete          true
```

Just create a PVC without specifying a class — it uses the default:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: dyn }
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests: { storage: 1Gi }
```

A PV is auto-created and bound. Delete the PVC and the PV goes with it (Delete reclaim).

### Non-default StorageClasses

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: { name: fast-local }
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer    # don't bind until a Pod actually wants it
parameters:
  nodePath: /var/lib/fast
```

`WaitForFirstConsumer` is often the right choice for local storage — it waits until the Pod is scheduled so the PV ends up on the same node.

---

## 5.5 Using a PVC in a Pod

```yaml
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
    volumeMounts:
    - name: data
      mountPath: /usr/share/nginx/html
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: dyn
```

If the PVC isn't Bound yet, the Pod stays `Pending`.

---

## 5.6 StatefulSets — pets, not cattle

StatefulSet is like Deployment but gives each pod:
- Stable **name** (`mysql-0`, `mysql-1`, `mysql-2`)
- Stable **network identity** (headless service + per-pod DNS)
- Stable **storage** (per-pod PVC via `volumeClaimTemplates`)

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata: { name: db }
spec:
  serviceName: db                # must reference a headless service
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
        env:
        - { name: MYSQL_ROOT_PASSWORD, value: root }
        volumeMounts:
        - { name: data, mountPath: /var/lib/mysql }
  volumeClaimTemplates:
  - metadata: { name: data }
    spec:
      accessModes: [ReadWriteOnce]
      resources: { requests: { storage: 1Gi } }
```

Creates: `db-0`, `db-1`, `db-2` plus `data-db-0`, `data-db-1`, `data-db-2` PVCs (each with its own PV). Pods come up **in order** and terminate in **reverse order**.

---

## 5.7 Expanding a PVC

If the StorageClass has `allowVolumeExpansion: true`:

```bash
kubectl edit pvc dyn          # change resources.requests.storage to a bigger value
```

Some volume types need a pod restart to pick up the new size.

---

## 5.8 subPath — mount a specific key or folder

```yaml
volumeMounts:
- name: config
  mountPath: /etc/nginx/conf.d/default.conf
  subPath: default.conf         # mount single file, not whole directory
```

Without `subPath`, mounting a ConfigMap at a path shadows everything under it.

---

## Summary

- [ ] Write Volume / PV / PVC YAML from memory
- [ ] Know the 4 access modes and when to use each
- [ ] Explain reclaim policies
- [ ] Use dynamic provisioning via StorageClass
- [ ] Build a StatefulSet with `volumeClaimTemplates`
- [ ] Debug a PVC stuck in `Pending`

Drills: [`exercises.md`](exercises.md).
