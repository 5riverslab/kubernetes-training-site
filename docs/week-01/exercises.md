# Week 1 — Exercises

> Time-box yourself: ~45 minutes total. Don't peek at `solutions.md` until you've genuinely tried.
> These mimic the CKA exam style: short tasks, terminal-only, no GUI.

---

### Ex 1.1 — Namespaces (5 min)

Create a namespace called `week1`. Set it as your current namespace so you don't need `-n` for the rest of the exercises.

### Ex 1.2 — Run a pod imperatively (5 min)

In namespace `week1`, run a pod named `shell` from image `busybox:1.36` that sleeps forever (`sleep infinity`). Verify it's Running.

### Ex 1.3 — Generate YAML without applying (5 min)

Generate (but don't apply) a YAML manifest for a pod called `web` using image `nginx:1.27-alpine` with container port 80. Save it as `web.yaml`.

### Ex 1.4 — Apply and label (5 min)

Apply `web.yaml`. Then add two labels to the pod: `tier=frontend` and `env=dev`.

### Ex 1.5 — Filtered list (3 min)

List all pods in `week1` that have label `tier=frontend`, showing labels in the output.

### Ex 1.6 — Logs and exec (5 min)

1. Tail the logs of the `web` pod.
2. Open a shell inside the `web` pod and run `nginx -v`, then exit.

### Ex 1.7 — Describe and diagnose (5 min)

Create a pod called `broken` using image `nginx:this-tag-does-not-exist`. It will fail to start. Using only `kubectl` (no Google), identify:
- The pod phase
- The container state
- The exact reason it's not running

### Ex 1.8 — Delete safely (2 min)

Delete the `broken` pod using `--grace-period=0 --force` so it's removed immediately.

### Ex 1.9 — Multi-container pod (10 min)

Create a pod manifest `multi.yaml` for a pod named `multi` with **two** containers:
- `nginx` — image `nginx:1.27-alpine`, port 80
- `helper` — image `busybox:1.36`, runs `sleep 3600`

Apply it and verify both containers are Running. Then view logs for *only* the `helper` container.

### Ex 1.10 — Clean up (2 min)

Delete everything in the `week1` namespace in a single command.

---

**When you're done:** check your work against [`solutions.md`](solutions.md). Note any commands you had to look up — those are the ones to drill tomorrow.
