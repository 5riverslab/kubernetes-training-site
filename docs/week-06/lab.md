# Week 6 — Security & Scheduling

**Time budget:** 6-8 hours | **CKA domain:** Cluster Architecture (remaining bits — this domain is 25%)

Two big topics this week. They're separate concepts but often tested together.

---

# Part 1 — RBAC

## 6.1 The four RBAC objects

| Object | Scope | Holds |
|--------|-------|-------|
| **Role** | Namespace | Permissions inside one namespace |
| **ClusterRole** | Cluster | Permissions cluster-wide, or on cluster-scoped resources |
| **RoleBinding** | Namespace | Binds a Role (or ClusterRole) to a subject, limited to namespace |
| **ClusterRoleBinding** | Cluster | Binds a ClusterRole to a subject cluster-wide |

**Subjects** can be: ServiceAccounts, Users, or Groups.

## 6.2 A Role

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { namespace: week6, name: pod-reader }
rules:
- apiGroups: [""]                  # "" = core API group (pods, services, etc.)
  resources: ["pods", "pods/log"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["apps"]
  resources: ["deployments"]
  verbs: ["get", "list"]
```

Imperative shortcut:
```bash
kubectl create role pod-reader -n week6 \
  --verb=get,list,watch --resource=pods,pods/log $do
```

## 6.3 A RoleBinding

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { namespace: week6, name: alice-reads-pods }
subjects:
- kind: User
  name: alice
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
```

## 6.4 ServiceAccounts

Every pod runs as a ServiceAccount (SA). If you don't specify one, it's `default` in the pod's namespace.

```bash
kubectl create serviceaccount app-sa -n week6
```

Bind a Role to it:

```yaml
subjects:
- kind: ServiceAccount
  name: app-sa
  namespace: week6
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
```

Use it in a pod:

```yaml
spec:
  serviceAccountName: app-sa
  containers: [...]
```

Pods then get a projected token at `/var/run/secrets/kubernetes.io/serviceaccount/token` they can use to call the API server.

## 6.5 Checking permissions

```bash
kubectl auth can-i get pods --as=alice -n week6
kubectl auth can-i delete nodes --as=system:serviceaccount:week6:app-sa
kubectl auth can-i --list --as=alice -n week6
```

Use these constantly on the exam to verify your bindings.

## 6.6 ClusterRole with resource aggregation

To build a read-only admin, you often aggregate existing ClusterRoles via `aggregationRule`. Not commonly tested, but worth knowing:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: { name: monitoring-reader }
aggregationRule:
  clusterRoleSelectors:
  - matchLabels: { rbac.example.com/aggregate-to-monitoring: "true" }
rules: []    # aggregated in automatically
```

---

# Part 2 — Scheduling

## 6.7 How the scheduler picks a node

For each new Pod:
1. **Filter** — eliminate nodes that can't run the pod (no capacity, taint mismatch, nodeSelector mismatch, volume node affinity, etc.)
2. **Score** — rank remaining candidates (least-loaded, best-fit, etc.)
3. Pick highest score, call kubelet on that node.

You can influence each step.

## 6.8 nodeSelector (simplest)

```yaml
spec:
  nodeSelector:
    disktype: ssd
```

Label a node first:
```bash
kubectl label node k3s-agent1 disktype=ssd
```

## 6.9 Affinity & anti-affinity (more powerful)

**nodeAffinity** — soft or hard rules on node labels:

```yaml
spec:
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions:
          - key: disktype
            operator: In
            values: [ssd, nvme]
      preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 10
        preference:
          matchExpressions:
          - key: zone
            operator: In
            values: [us-east-1a]
```

**podAntiAffinity** — "don't land me where a matching pod already is" (spread replicas):

```yaml
affinity:
  podAntiAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
    - labelSelector:
        matchLabels: { app: web }
      topologyKey: kubernetes.io/hostname    # one per node
```

## 6.10 Taints & tolerations

A **taint** on a node repels pods that don't tolerate it. Our control-plane node has one:

```bash
kubectl describe node k3s-server | grep Taint
# Taints: node-role.kubernetes.io/control-plane:NoSchedule
```

**Taint effects:**
- `NoSchedule` — new pods without toleration can't land here
- `PreferNoSchedule` — avoid, but allowed
- `NoExecute` — also evicts running pods without toleration

Add/remove a taint:
```bash
kubectl taint node k3s-agent1 gpu=true:NoSchedule
kubectl taint node k3s-agent1 gpu-              # remove
```

**Toleration** in pod spec:
```yaml
spec:
  tolerations:
  - key: "gpu"
    operator: "Equal"       # or "Exists" to match any value
    value: "true"
    effect: "NoSchedule"
```

A toleration *permits* a pod to land on a tainted node — it doesn't *force* it there. Combine with nodeSelector/affinity to actually target.

## 6.11 Topology Spread Constraints (modern replacement for antiAffinity)

```yaml
spec:
  topologySpreadConstraints:
  - maxSkew: 1
    topologyKey: kubernetes.io/hostname
    whenUnsatisfiable: DoNotSchedule
    labelSelector:
      matchLabels: { app: web }
```

"Don't let one node have more than 1 more `app=web` pod than any other." Great for spreading replicas evenly.

## 6.12 Pod priority & preemption

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: { name: critical }
value: 1000000
globalDefault: false
```

Pods with a higher `priorityClassName` can **preempt** (evict) lower-priority pods if the cluster is full.

## 6.13 Manual scheduling with `nodeName`

```yaml
spec:
  nodeName: k3s-agent2
```

Bypasses the scheduler entirely — kubelet on that exact node runs the pod. Useful when the scheduler is broken (actual CKA failure scenario).

---

# Part 3 — Cluster admin essentials

## 6.14 Draining a node for maintenance

```bash
kubectl cordon k3s-agent1                 # no new pods
kubectl drain k3s-agent1 --ignore-daemonsets --delete-emptydir-data
# ...do maintenance...
kubectl uncordon k3s-agent1
```

Drain evicts all pods (respecting PodDisruptionBudgets) so you can safely reboot the node.

## 6.15 `kubeadm` cluster ops (for CKA awareness)

K3s hides this, but CKA often asks about `kubeadm`-based clusters. Memorize the commands even if you don't run them:

```bash
kubeadm init                                   # bootstrap a control plane
kubeadm join <endpoint> --token ... --discovery-token-ca-cert-hash ...
kubeadm upgrade plan
kubeadm upgrade apply v1.30.0
kubeadm token create --print-join-command      # get a new join command
```

Upgrading a node:
```bash
# on the node
apt-mark unhold kubeadm
apt install -y kubeadm=1.30.0-00
apt-mark hold kubeadm
kubeadm upgrade node
apt install -y kubelet=1.30.0-00 kubectl=1.30.0-00
systemctl daemon-reload && systemctl restart kubelet
```

## 6.16 Backing up etcd (known CKA task)

```bash
ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /backup/etcd-$(date +%F).db
```

Restore:
```bash
ETCDCTL_API=3 etcdctl snapshot restore /backup/etcd-2026-04-17.db \
  --data-dir=/var/lib/etcd-restore
# then update the static pod manifest to point at the new data-dir
```

In our K3s lab, etcd isn't the default — K3s uses SQLite. That's fine, just know the commands for the exam.

---

## Summary

- [ ] Write a Role and RoleBinding from memory
- [ ] Use `kubectl auth can-i`
- [ ] Attach a ServiceAccount to a pod
- [ ] Use nodeSelector, nodeAffinity, and podAntiAffinity
- [ ] Add/remove taints and write matching tolerations
- [ ] Drain a node safely
- [ ] Describe how to back up etcd

Drills: [`exercises.md`](exercises.md).
