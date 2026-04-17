# Week 6 — Exercises

> 75 minutes. Namespace: `week6`.

### Ex 6.1 — ServiceAccount + Role + RoleBinding (15 min)
In `week6`:
- Create ServiceAccount `viewer-sa`
- Create Role `viewer` that allows `get`,`list`,`watch` on `pods` and `services`
- Create RoleBinding binding `viewer` to `viewer-sa`
- Verify with:
  ```bash
  kubectl auth can-i list pods -n week6 --as=system:serviceaccount:week6:viewer-sa
  kubectl auth can-i delete pods -n week6 --as=system:serviceaccount:week6:viewer-sa
  ```
  Expect `yes` then `no`.

### Ex 6.2 — Use the SA in a pod (10 min)
Deploy a pod `probe` (image `bitnami/kubectl:1.29`) that runs `["sleep","3600"]` and uses `viewer-sa`. Exec into the pod and from inside run:
```
kubectl get pods
kubectl delete pods probe    # should fail
```

### Ex 6.3 — Taint/toleration drill (10 min)
Taint `k3s-agent1` with `workload=batch:NoSchedule`.

Create a Deployment `plain` (3 replicas, nginx) with *no* tolerations. Confirm no pods land on `k3s-agent1`.

Create a second Deployment `batch` (3 replicas, nginx) with a toleration for that taint. Confirm pods land on both agents.

Remove the taint at the end.

### Ex 6.4 — nodeAffinity (10 min)
Label `k3s-agent2` with `disktype=ssd`. Create a Deployment `fast-only` with a *required* nodeAffinity rule for `disktype=ssd`. All pods must land on `k3s-agent2`.

### Ex 6.5 — Topology spread (10 min)
Create a Deployment `spread` (4 replicas, nginx) with a `topologySpreadConstraints` rule so that `maxSkew=1` across hostnames. Verify pods are split roughly evenly between `k3s-agent1` and `k3s-agent2`.

### Ex 6.6 — Drain & uncordon (8 min)
1. Drain `k3s-agent1` (ignore daemonsets, delete emptyDir).
2. `kubectl get pods -o wide` — confirm nothing runs on `k3s-agent1` except daemonsets.
3. Uncordon it.

### Ex 6.7 — ClusterRoleBinding for a user (7 min)
Create a ClusterRoleBinding named `mani-admin` that grants cluster-admin to user `mani`. Then verify:
```bash
kubectl auth can-i '*' '*' --all-namespaces --as=mani
```

### Ex 6.8 — Clean up (2 min)
```bash
kubectl delete ns week6
kubectl label node k3s-agent2 disktype-
kubectl delete clusterrolebinding mani-admin
```

Solutions: [`solutions.md`](solutions.md).
