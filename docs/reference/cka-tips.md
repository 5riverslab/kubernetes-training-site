# CKA Exam — Tips & Gotchas

A collection of time-savers, known pitfalls, and exam-day psychology. Skim this the night before.

---

## Before the exam

- **Verify your ID matches your registration name exactly.** Mismatches cause same-day cancellations.
- **Test the PSI browser a full day before.** Their installer sometimes needs kernel modules on Linux.
- **Clear desk, close curtains, remove headphones.** Proctors will ask — preempting saves minutes.
- **Single monitor.** Second monitor disqualifies.
- **Water in a clear container** with no label.
- **Have your passport or driver's license ready.**

## Environment quirks

- You get a remote Linux workstation in-browser. Copy-paste works **with the exam's copy button** — your OS's clipboard can be flaky.
- The browser allows only `kubernetes.io/docs`, `kubernetes.io/blog`, `github.com/kubernetes`. No other tabs.
- Terminals are tmux-friendly. `Ctrl-B %` splits vertically if you need two panes on one cluster.
- Each task specifies a `kubectl config use-context` command. **RUN IT EVERY TIME.** Wrong context = 0 points for that task, no partial credit.

## Time budget

- 120 minutes / 17 tasks (on average) = ~7 minutes each.
- Hard tasks (etcd restore, upgrade) are worth ~12%. Budget 12-15 min.
- Easy tasks (create a ConfigMap) are worth 2%. Budget 2-3 min.
- If stuck >5 min on a low-value task, move on and return at the end.

## Must-know commands cold (no docs)

1. `kubectl create <kind> ... $do > file.yaml`
2. `kubectl explain <kind>.spec.<field>`
3. `kubectl auth can-i`
4. `kubectl drain <node> --ignore-daemonsets --delete-emptydir-data`
5. `kubectl taint node <n> key=value:NoSchedule` (and `key-` to remove)
6. `kubectl rollout status/history/undo`
7. `kubectl port-forward`
8. `kubectl logs --previous`
9. `kubectl get events --sort-by=.lastTimestamp`
10. Etcd snapshot save/restore (full command, memorize)

## Things to read from docs (not memorize)

- NetworkPolicy YAML with multiple `from` sources
- Ingress with TLS and path-based rules
- HPA with custom metrics
- StorageClass parameters
- Pod Security Admission labels
- CSR (CertificateSigningRequest) workflow

Know where these pages are. Bookmark them pre-exam.

## Common mistakes to catch yourself making

- **Forgot context switch.** Tattoo this on your brain.
- **Created in wrong namespace.** `-n <ns>` on every command, or set default.
- **Typo in label selector** — service → deployment mismatch. `get endpoints` is your friend.
- **Assumed YAML generated with `$do` was right.** Always read it before applying.
- **Used `kubectl run` for a Deployment.** `run` makes a Pod. `create deploy` makes a Deployment.
- **Skipped verification.** You might *think* it works. Verify with `kubectl get` or a curl.
- **Deleted and recreated** when the task says "edit in place." Partial credit gets docked.

## Speed hacks

- `k get po -o yaml <pod> > fix.yaml && vim fix.yaml && k replace --force -f fix.yaml`
   — full round-trip to edit any object.
- `k edit <obj>` if just fixing one field.
- Use `-o yaml | kubectl apply -f -` to pipe.
- `grep -A` and `grep -B` in events output to get context.
- Vim: `:set nu paste` before pasting from docs; `:%!yq` if yq is installed.

## Etcd backup — the canned answer

Run this and fill in the path:

```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/backup.db
```

The 3 cert paths never change in CKA. You can type this in 20 seconds after 3-4 runs of practice.

## Kubeadm upgrade — the canned answer

On a control-plane node:
```bash
kubectl drain <node> --ignore-daemonsets
apt update && apt install -y kubeadm=<ver>-00
kubeadm upgrade plan
kubeadm upgrade apply v<ver>
apt install -y kubelet=<ver>-00 kubectl=<ver>-00
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon <node>
```

On worker:
```bash
kubectl drain <node> --ignore-daemonsets
apt install -y kubeadm=<ver>-00
kubeadm upgrade node
apt install -y kubelet=<ver>-00
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon <node>
```

## Static pod troubleshooting

If kube-apiserver won't start, kubelet can't talk to the API. So:
- `ssh` to the control-plane node
- `ls /etc/kubernetes/manifests/`
- Edit the offending manifest (usually `kube-apiserver.yaml`)
- Kubelet watches this dir — save, wait 10-30s, done

If kubelet itself is down: `systemctl status kubelet`, `journalctl -u kubelet -n 200`.

## The day of

- **Eat.** Brain needs glucose. Oatmeal, banana, something simple.
- **Hydrate** but not so much you need a break — you can't.
- **Arrive early** to the PSI site (10 min before). ID check takes time.
- **Breathe.** The first task is always easy; use it to settle.
- **Flag and skip** anything that smells like a time sink. Come back.
- **Double-check context switches** even if you think you already did.
- **Submit before time** — verification jobs run after your terminal closes; don't cut it close.

---

## If you fail

- Retake is free within 12 months of registration.
- You'll get a domain score breakdown. Drill the worst domain for 2 weeks and retake.
- Most common fail reason: time management on troubleshooting. Week 7 of this curriculum, twice.

---

## After you pass

- Your CKA is valid 2 years.
- Renewable by passing CKA, CKAD, KCSA, or earning PSCA credits.
- Next logical step: **CKS** (Certified Kubernetes Security Specialist). CKA is prerequisite.
- CKAD (App Developer) is easier if you prefer that angle, and has significant overlap with CKA.

Go get it.
