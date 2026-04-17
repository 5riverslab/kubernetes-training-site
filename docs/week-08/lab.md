# Week 8 — CKA Exam Prep

**Time budget:** 8-10 hours across the week | **All domains**

By now you know the material. This week is about **speed, habits, and exam-day tactics**.

---

## 8.1 The exam format (current as of 2025-26)

- 15-20 performance-based tasks on up to 6 separate clusters
- 2 hours, no essays — every task is "make these resources exist and pass the verification"
- Open-book: docs at `kubernetes.io/docs`, `kubernetes.io/blog`, `github.com/kubernetes`
- Proctored remotely via PSI/ExamsLocal
- Passing = **66%**, scored automatically
- One free retake within 12 months of registration

---

## 8.2 Exam-day habits (build them this week)

### The 5 habits that save 15+ minutes

1. **Alias `k=kubectl`** on every exam cluster. First thing you do when you switch context:
   ```bash
   alias k=kubectl
   complete -o default -F __start_kubectl k
   export do='--dry-run=client -o yaml'
   export now='--grace-period=0 --force'
   ```
2. **Always `kubectl config use-context <given>` first.** Each task tells you the context. Switching is the #1 source of "I did it right but got 0 points."
3. **Imperative first, never YAML from scratch.** `k create ... $do > x.yaml`, then edit.
4. **Verify your fix.** `k get <thing>`, `k describe <thing>`, `k logs <thing>`. Don't assume.
5. **Skip hard ones.** If stuck >5 minutes, flag and move on. Come back at the end.

### Before you start (first 90 seconds)

```bash
# Terminal
alias k=kubectl
export do='--dry-run=client -o yaml'
export now='--grace-period=0 --force'
source <(kubectl completion bash)
complete -F __start_kubectl k

# Firefox
# Open tabs: kubernetes.io/docs/, k8s Concepts, kubectl cheatsheet
```

---

## 8.3 Speed drills — run these daily this week

Target: do each drill without docs in under the time budget. If you miss, note which command you looked up and drill it tomorrow.

### Drill set A — objects in 90 seconds each
Create and apply each of these from scratch in <90 seconds (use `$do`):

1. Deployment `web` in `drill-a`, nginx, 3 replicas, resource requests 100m/128Mi
2. Service `web-svc` type ClusterIP exposing `web` on port 80
3. ConfigMap `cfg` with keys `A=1` and `B=two`
4. Secret `secret` with `password=p@ss`
5. Role `reader` allowing get/list on pods, and a RoleBinding to SA `dev`
6. Ingress `web-ing` routing `Host: drill.local` to `web-svc`
7. StorageClass YAML (by hand — no `$do` shortcut)
8. NetworkPolicy denying all ingress in `drill-a`
9. CronJob running every 5 min, image busybox, command `date`

### Drill set B — troubleshooting, 5 min each

Apply a broken manifest from `manifests/cka-mock-A.yaml`, diagnose, fix. See `solutions.md` for timings.

### Drill set C — end-to-end scenarios

Do a full mock every other day (alternate with drills). Use `manifests/cka-mock-A.yaml`, `cka-mock-B.yaml`, `cka-mock-C.yaml`.

---

## 8.4 The open-book strategy

The CKA allows `kubernetes.io/docs` only. Practice this exact navigation so you're not searching during the exam:

| Need | Fast path |
|------|-----------|
| Pod YAML template | Docs → Search "pod-configmap" → copy the YAML |
| Service template | Docs → Tasks → Services |
| Ingress template | Docs → Concepts → Services-Networking → Ingress |
| NetworkPolicy template | Docs → Concepts → Services-Networking → NetworkPolicies |
| RBAC | Docs → Reference → Access Control → RBAC |
| kubectl cheatsheet | Docs → Reference → kubectl Cheat Sheet |

Pin these tabs before the exam starts.

---

## 8.5 Etcd backup — memorize cold

This shows up on the exam. Memorize the command:

```bash
ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /data/etcd-backup.db
```

Restore:
```bash
ETCDCTL_API=3 etcdctl snapshot restore /data/etcd-backup.db \
  --data-dir /var/lib/etcd-new
# then edit /etc/kubernetes/manifests/etcd.yaml to point volume at /var/lib/etcd-new
```

---

## 8.6 kubeadm upgrade — memorize cold

```bash
# 1. Drain the node
kubectl drain <node> --ignore-daemonsets

# 2. On the node: upgrade kubeadm
apt-mark unhold kubeadm
apt install -y kubeadm=1.30.0-00
apt-mark hold kubeadm

# 3. Plan & apply (control plane) or upgrade node (workers)
kubeadm upgrade plan
kubeadm upgrade apply v1.30.0      # control plane
# OR
kubeadm upgrade node               # worker

# 4. Upgrade kubelet & kubectl
apt-mark unhold kubelet kubectl
apt install -y kubelet=1.30.0-00 kubectl=1.30.0-00
apt-mark hold kubelet kubectl
systemctl daemon-reload
systemctl restart kubelet

# 5. Back on your workstation
kubectl uncordon <node>
```

---

## 8.7 The canonical question types

| Type | Example | Strategy |
|------|---------|----------|
| "Create X with these specs" | `Create a Deployment named X with Y replicas...` | Imperative + `$do`, edit YAML |
| "Scale X" | `Scale the deployment to 5 replicas` | `kubectl scale ...` |
| "Fix broken Y" | `Pods in ns foo are CrashLoopBackOff — fix` | Triage flow (Week 7) |
| "Take a backup" | `Back up etcd to /data/backup` | Memorized command |
| "Drain and upgrade" | `Upgrade node <n> to v1.30.0` | Drain → upgrade kubeadm/kubelet → uncordon |
| "Grant X access to Y" | `Allow SA X to list pods in namespace Y` | Role + RoleBinding |
| "Route traffic" | `Expose X as a NodePort on 30080` | `kubectl expose` + edit |
| "Schedule on specific node" | `Place pod on node with label zone=a` | nodeSelector / affinity |

---

## 8.8 Final 48 hours before the exam

- **Day -2:** Full mock (2 hrs). Review every wrong answer.
- **Day -1:** Run `cka-mock-A`, `cka-mock-B`, `cka-mock-C` (90 min each). Rest early.
- **Morning of:** Light warm-up (one fresh imperative drill). No last-minute new topics.
- **30 min before:** Test PSI environment. Use the bathroom. Water.
- **During:** Check context before every task. Flag hard ones. Verify after fixing.

---

## Files in this week

- [`exercises.md`](exercises.md) — full 2-hour mock exam with 18 questions
- [`solutions.md`](solutions.md) — worked answers with timings
- [`manifests/cka-mock-A.yaml`](manifests/cka-mock-A.yaml), B, C — broken-cluster scenarios

Good luck. You've got this.
