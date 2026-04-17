---
hide:
  - navigation
  - toc
  - feedback
title: 5 Rivers Lab — Kubernetes Training
---

<div class="hero" markdown>

<div class="hero__badge">8-Week Hands-On Curriculum · CKA Prep</div>

# Kubernetes, learned by building it.

<p class="hero__lede">
A practical, lab-first path from zero to the <strong>Certified Kubernetes Administrator</strong> exam — run entirely on a K3s cluster inside your own Unraid server.
</p>

<div class="hero__cta">
  <a class="md-button md-button--primary hero__cta-primary" href="setup/unraid-k3s/">
    :octicons-rocket-16: &nbsp; Start with Week 0 — Set up K3s
  </a>
  <a class="md-button hero__cta-secondary" href="getting-started/">
    :octicons-book-16: &nbsp; How this course works
  </a>
</div>

<div class="hero__stats">
  <div class="hero__stat"><span class="hero__stat-n">8</span><span class="hero__stat-l">weeks</span></div>
  <div class="hero__stat"><span class="hero__stat-n">45+</span><span class="hero__stat-l">labs & exercises</span></div>
  <div class="hero__stat"><span class="hero__stat-n">3</span><span class="hero__stat-l">node cluster</span></div>
  <div class="hero__stat"><span class="hero__stat-n">100%</span><span class="hero__stat-l">self-hosted</span></div>
</div>

</div>

---

<section class="section" markdown>

## :material-compass-outline: The path

A CKA-shaped journey. Each week is one lab, one exercise set, and one solutions pack. Cadence is yours — weekend warrior or daily grind.

<div class="grid modules" markdown>

<div class="module module--setup" markdown>
<div class="module__week">Week&nbsp;0</div>
<div class="module__title">Set up K3s on Unraid</div>
<div class="module__desc">Spin up a 3-node K3s cluster in Docker, configure `kubectl`, and verify a smoke test.</div>
<div class="module__meta"><span class="module__time">45 min</span> · <span class="module__weight">Setup</span></div>
<a class="module__link" href="setup/unraid-k3s/">Open lab →</a>
</div>

<div class="module module--w1" markdown>
<div class="module__week">Week&nbsp;1</div>
<div class="module__title">Foundations</div>
<div class="module__desc">Pods, labels, namespaces. kubectl imperative workflow. Your first `$do` round-trip.</div>
<div class="module__meta"><span class="module__time">~3 hrs</span> · <span class="module__weight">CKA 25%</span></div>
<a class="module__link" href="week-01/lab/">Open lab →</a>
</div>

<div class="module module--w2" markdown>
<div class="module__week">Week&nbsp;2</div>
<div class="module__title">Workloads</div>
<div class="module__desc">Deployments, DaemonSets, Jobs, CronJobs. Rollouts, probes, and controller mental models.</div>
<div class="module__meta"><span class="module__time">~3 hrs</span> · <span class="module__weight">CKA 15%</span></div>
<a class="module__link" href="week-02/lab/">Open lab →</a>
</div>

<div class="module module--w3" markdown>
<div class="module__week">Week&nbsp;3</div>
<div class="module__title">Configuration</div>
<div class="module__desc">ConfigMaps, Secrets, env injection, ResourceQuota and LimitRange. Keep config out of images.</div>
<div class="module__meta"><span class="module__time">~3 hrs</span> · <span class="module__weight">CKA 15%</span></div>
<a class="module__link" href="week-03/lab/">Open lab →</a>
</div>

<div class="module module--w4" markdown>
<div class="module__week">Week&nbsp;4</div>
<div class="module__title">Services &amp; Networking</div>
<div class="module__desc">ClusterIP, NodePort, Ingress, NetworkPolicy. Debug with `endpoints` and a pod in another namespace.</div>
<div class="module__meta"><span class="module__time">~4 hrs</span> · <span class="module__weight">CKA 20%</span></div>
<a class="module__link" href="week-04/lab/">Open lab →</a>
</div>

<div class="module module--w5" markdown>
<div class="module__week">Week&nbsp;5</div>
<div class="module__title">Storage</div>
<div class="module__desc">PV/PVC lifecycle, StorageClass, StatefulSets with `volumeClaimTemplates`. Reclaim policies.</div>
<div class="module__meta"><span class="module__time">~3 hrs</span> · <span class="module__weight">CKA 10%</span></div>
<a class="module__link" href="week-05/lab/">Open lab →</a>
</div>

<div class="module module--w6" markdown>
<div class="module__week">Week&nbsp;6</div>
<div class="module__title">Security &amp; Scheduling</div>
<div class="module__desc">RBAC, ServiceAccounts, taints &amp; tolerations, affinity, topology spread, etcd backup, kubeadm upgrades.</div>
<div class="module__meta"><span class="module__time">~4 hrs</span> · <span class="module__weight">CKA 15%</span></div>
<a class="module__link" href="week-06/lab/">Open lab →</a>
</div>

<div class="module module--w7" markdown>
<div class="module__week">Week&nbsp;7</div>
<div class="module__title">Troubleshooting</div>
<div class="module__desc">The universal triage order. Three broken-scenario drills. Where time-pressured candidates lose points.</div>
<div class="module__meta"><span class="module__time">~4 hrs</span> · <span class="module__weight">CKA 30%</span></div>
<a class="module__link" href="week-07/lab/">Open lab →</a>
</div>

<div class="module module--w8" markdown>
<div class="module__week">Week&nbsp;8</div>
<div class="module__title">CKA Exam Prep</div>
<div class="module__desc">Two-hour mock exam. 18 weighted questions. Time-management drills. Go sit the exam.</div>
<div class="module__meta"><span class="module__time">~5 hrs</span> · <span class="module__weight">Capstone</span></div>
<a class="module__link" href="week-08/lab/">Open lab →</a>
</div>

</div>

</section>

---

<section class="section" markdown>

## :material-toolbox-outline: What you'll build

<div class="grid cards features" markdown>

-   :material-server-network: __A 3-node K3s cluster__

    ---

    Control plane + two workers, all running as Docker containers on your Unraid box. Real multi-node scheduling, real networking, zero cloud spend.

-   :material-console: __kubectl muscle memory__

    ---

    The full imperative toolkit — `$do`, `$now`, `create`, `expose`, `patch`, `rollout`, `drain`. The way CKA candidates actually solve tasks under time.

-   :material-file-tree: __45+ labs, exercises, and solutions__

    ---

    Every week has a guided lab, a question set that makes you *do it*, and a solutions pack so you can stop when you're stuck without losing a day.

-   :material-alert-octagon-outline: __Three broken-scenario drills__

    ---

    Purpose-built failure injection — a misconfigured apiserver, a busted service, a NotReady node — scripted so you can keep rehearsing them.

-   :material-book-check-outline: __A reference you'll keep after the exam__

    ---

    A kubectl cheat sheet, a starter YAML library, and an exam-day tips & gotchas page. Printable. Search across everything.

-   :material-progress-check: __A progress tracker__

    ---

    Click off each week as you finish. Persists in your browser so the dashboard always shows you where you are.

</div>

</section>

---

<section class="section section--cta" markdown>

<div class="cta-panel" markdown>

## Ready?

Week 0 is a 45-minute setup: a compose file, a shell script, a smoke test. At the end you'll have a real cluster to break and fix for the next 8 weeks.

[Start Week 0 — Set up K3s on Unraid](setup/unraid-k3s.md){ .md-button .md-button--primary }
[Browse the reference first](reference/kubectl-cheatsheet.md){ .md-button }

</div>

</section>
