---
title: Progress Dashboard
description: Track your progress through the 8-week CKA curriculum.
hide:
  - toc
---

# Progress dashboard

Your progress is saved in **this browser** (localStorage). Clear your browser data and it resets. Nothing is sent to a server.

<div class="dashboard" markdown>

<div class="dashboard__summary" markdown>
  <div class="dashboard__ring" id="progress-ring" aria-label="Overall progress">
    <svg viewBox="0 0 120 120" width="120" height="120" role="img">
      <circle class="dashboard__ring-bg" cx="60" cy="60" r="52" />
      <circle class="dashboard__ring-fg" cx="60" cy="60" r="52"
              stroke-dasharray="326.7" stroke-dashoffset="326.7" />
    </svg>
    <div class="dashboard__ring-label">
      <span class="dashboard__ring-pct" id="progress-pct">0%</span>
      <span class="dashboard__ring-sub">complete</span>
    </div>
  </div>

  <div class="dashboard__counts" markdown>
  <div class="dashboard__count"><span id="count-labs" class="dashboard__count-n">0</span><span class="dashboard__count-l">labs done</span></div>
  <div class="dashboard__count"><span id="count-ex" class="dashboard__count-n">0</span><span class="dashboard__count-l">exercises done</span></div>
  <div class="dashboard__count"><span id="count-weeks" class="dashboard__count-n">0 / 9</span><span class="dashboard__count-l">weeks complete</span></div>
  <div class="dashboard__count"><span id="streak" class="dashboard__count-n">—</span><span class="dashboard__count-l">last activity</span></div>
  </div>
</div>

<div class="dashboard__actions">
  <button class="md-button" type="button" id="reset-progress">Reset progress</button>
</div>

</div>

## Weekly checklist

Tick off each item as you go. The ring above updates live.

<div class="weeks" markdown>

<div class="week" data-week="0">
  <div class="week__head"><span class="week__badge">Week 0</span><span class="week__title">Set up K3s on Unraid</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w0-setup"> Cluster up, `kubectl get nodes` shows 3 Ready</label></li>
    <li><label><input type="checkbox" data-key="w0-verify"> `verify.sh` smoke test passes</label></li>
  </ul>
  <a class="week__link" href="../setup/unraid-k3s/">Open lab →</a>
</div>

<div class="week" data-week="1">
  <div class="week__head"><span class="week__badge">Week 1</span><span class="week__title">Foundations</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w1-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w1-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w1-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-01/lab/">Open lab →</a>
</div>

<div class="week" data-week="2">
  <div class="week__head"><span class="week__badge">Week 2</span><span class="week__title">Workloads</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w2-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w2-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w2-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-02/lab/">Open lab →</a>
</div>

<div class="week" data-week="3">
  <div class="week__head"><span class="week__badge">Week 3</span><span class="week__title">Configuration</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w3-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w3-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w3-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-03/lab/">Open lab →</a>
</div>

<div class="week" data-week="4">
  <div class="week__head"><span class="week__badge">Week 4</span><span class="week__title">Services & Networking</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w4-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w4-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w4-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-04/lab/">Open lab →</a>
</div>

<div class="week" data-week="5">
  <div class="week__head"><span class="week__badge">Week 5</span><span class="week__title">Storage</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w5-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w5-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w5-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-05/lab/">Open lab →</a>
</div>

<div class="week" data-week="6">
  <div class="week__head"><span class="week__badge">Week 6</span><span class="week__title">Security & Scheduling</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w6-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w6-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w6-review"> Reviewed solutions</label></li>
  </ul>
  <a class="week__link" href="../week-06/lab/">Open lab →</a>
</div>

<div class="week" data-week="7">
  <div class="week__head"><span class="week__badge">Week 7</span><span class="week__title">Troubleshooting</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w7-lab"> Lab</label></li>
    <li><label><input type="checkbox" data-key="w7-ex"> Exercises</label></li>
    <li><label><input type="checkbox" data-key="w7-review"> Reviewed solutions</label></li>
    <li><label><input type="checkbox" data-key="w7-mockA"> Mock A (broken scenario)</label></li>
    <li><label><input type="checkbox" data-key="w7-mockB"> Mock B (broken scenario)</label></li>
    <li><label><input type="checkbox" data-key="w7-mockC"> Mock C (broken scenario)</label></li>
  </ul>
  <a class="week__link" href="../week-07/lab/">Open lab →</a>
</div>

<div class="week" data-week="8">
  <div class="week__head"><span class="week__badge">Week 8</span><span class="week__title">CKA Exam Prep</span></div>
  <ul class="week__tasks">
    <li><label><input type="checkbox" data-key="w8-lab"> Lab review</label></li>
    <li><label><input type="checkbox" data-key="w8-mock"> 2-hour mock exam (timed)</label></li>
    <li><label><input type="checkbox" data-key="w8-review"> Reviewed solutions</label></li>
    <li><label><input type="checkbox" data-key="w8-book"> Booked the real exam</label></li>
  </ul>
  <a class="week__link" href="../week-08/lab/">Open lab →</a>
</div>

</div>

---

!!! tip "After you pass"
    Your CKA is valid for 2 years. The natural next step is **CKS** (Security Specialist) — it requires an active CKA. CKAD (App Developer) also has heavy overlap and is a shorter exam.
