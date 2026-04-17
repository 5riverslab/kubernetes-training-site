# Week 0 — Setting up K3s on Unraid

## Why K3s?

**K3s** is a production-grade, CNCF-certified Kubernetes distribution — but packaged as a single ~60 MB binary. It strips out legacy features (in-tree cloud providers, alpha APIs) and swaps etcd for SQLite by default. For our lab, that means:

- Fast start, low RAM (~512 MB per node is plenty)
- 100% `kubectl` compatible — everything you learn transfers to "real" Kubernetes
- Runs great as a container, which is what we want on Unraid

## Target architecture

We'll run a 3-node cluster as Docker containers on the Unraid host:

```
┌──────────────────── Unraid Host ────────────────────┐
│                                                     │
│   ┌────────────┐   ┌────────────┐   ┌────────────┐  │
│   │ k3s-server │   │ k3s-agent1 │   │ k3s-agent2 │  │
│   │ control    │   │ worker     │   │ worker     │  │
│   │ plane + API│◄──┤            │   │            │  │
│   └─────┬──────┘   └────────────┘   └────────────┘  │
│         │                                           │
│   Port  ▼ 6443 exposed on host                      │
│                                                     │
└─────────────────────────────────────────────────────┘
```

You'll talk to the cluster from your laptop using `kubectl` pointing at `https://<unraid-ip>:6443`.

---

## Step 1 — Prep Unraid

On Unraid you need the **Docker service enabled** and the **Community Applications plugin** installed (you probably already have both).

**SSH into Unraid:**

```bash
ssh root@<your-unraid-ip>
```

**Make a folder for the lab:**

```bash
mkdir -p /mnt/user/appdata/k8s-lab
cd /mnt/user/appdata/k8s-lab
```

> Using `/mnt/user/appdata/...` keeps the cluster data on the Unraid array and survives reboots.

---

## Step 2 — Drop in the compose file and scripts

Copy the three files from this folder (`docker-compose.yml`, `setup.sh`, `verify.sh`) into `/mnt/user/appdata/k8s-lab/` on Unraid.

Easiest way from your laptop (replace `<unraid-ip>`):

```bash
scp docker-compose.yml setup.sh verify.sh root@<unraid-ip>:/mnt/user/appdata/k8s-lab/
```

---

## Step 3 — Start the cluster

Back on the Unraid SSH session:

```bash
cd /mnt/user/appdata/k8s-lab
chmod +x setup.sh verify.sh
./setup.sh
```

`setup.sh` will:

1. Pull the `rancher/k3s` image
2. Start `k3s-server` (control plane) and wait for it to be healthy
3. Start `k3s-agent1` and `k3s-agent2` and join them to the server
4. Print the kubeconfig path

You should see 3 containers in `docker ps`:

```
NAMES         STATUS
k3s-server    Up (healthy)
k3s-agent1    Up
k3s-agent2    Up
```

---

## Step 4 — Get kubectl talking to the cluster

### 4a. Install kubectl on your laptop

- **macOS:** `brew install kubectl`
- **Windows:** `winget install Kubernetes.kubectl` (or grab the `.exe` from kubernetes.io)
- **Linux:** see https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/

Verify:
```bash
kubectl version --client
```

### 4b. Pull the kubeconfig off Unraid

```bash
# from your laptop
mkdir -p ~/.kube
scp root@<unraid-ip>:/mnt/user/appdata/k8s-lab/kubeconfig.yaml ~/.kube/unraid-k3s.yaml
```

### 4c. Rewrite the server address

The kubeconfig will have `server: https://127.0.0.1:6443` inside — that IP is relative to Unraid. Change it to the Unraid LAN IP:

```bash
# macOS/Linux
sed -i.bak "s/127.0.0.1/<unraid-ip>/" ~/.kube/unraid-k3s.yaml
```

On Windows, open the file in Notepad and replace `127.0.0.1` with your Unraid IP.

### 4d. Point kubectl at it

```bash
export KUBECONFIG=~/.kube/unraid-k3s.yaml   # add to .bashrc/.zshrc to persist
kubectl get nodes
```

Expected:
```
NAME         STATUS   ROLES                  AGE   VERSION
k3s-server   Ready    control-plane,master   2m    v1.29.x+k3s1
k3s-agent1   Ready    <none>                 1m    v1.29.x+k3s1
k3s-agent2   Ready    <none>                 1m    v1.29.x+k3s1
```

🎉 That's a real Kubernetes cluster.

---

## Step 5 — Tab completion & aliases (do this now, thank yourself in Week 4)

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
alias k=kubectl
source <(kubectl completion bash)   # or: zsh
complete -o default -F __start_kubectl k
export do='--dry-run=client -o yaml'   # used constantly on the exam
export now='--grace-period=0 --force'  # delete fast
```

On the CKA exam every second counts — `k` saves about 2,000 keystrokes over 2 hours.

---

## Run the verification script

```bash
./verify.sh
```

It deploys a test Nginx pod, hits it, and cleans up. If it prints `✅ Cluster is healthy`, you're done with Week 0.

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `k3s-agent` keeps restarting | Check `K3S_TOKEN` matches server (setup.sh generates it for you) |
| `kubectl` hangs | Firewall — open port 6443 on Unraid, or confirm `<unraid-ip>` in kubeconfig |
| Nodes `NotReady` | `docker logs k3s-server` — usually waiting on CNI (wait 30s) |
| Tear it all down | `docker compose down -v` in the lab folder |

---

Next up: [Week 1 — Foundations](../week-01/lab.md).
