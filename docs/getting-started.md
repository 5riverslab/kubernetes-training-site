---
title: Getting Started
description: How this course is structured, what you need, and how to use it.
---

# Getting started

Welcome. This page is the five-minute orientation — what you need, how the curriculum is shaped, and the smallest possible "how to use this site" guide so you can stop reading it and start `kubectl`-ing.

## Who this is for

This course assumes you are new to Kubernetes. It does **not** assume you've touched a container orchestrator before. It does assume:

- You're comfortable in a Linux shell.
- You have an Unraid server (or any Linux host with Docker).
- You can commit ~4 hours a week for 8 weeks.

If any of those don't hold, the curriculum still works — you'll just translate around the "run this on Unraid" bits.

## What you'll need

| Thing | Why |
|---|---|
| **Unraid (or Linux + Docker)** | Host for the K3s cluster |
| **~8 GB free RAM** | Three K3s nodes in Docker |
| **~15 GB free disk** | Images + PVC data |
| **SSH access to the host** | All labs run from a shell on the host |
| **A browser** | For this site, and later the exam portal |
| **A Linux-friendly editor** | `vim`, `nano`, or VS Code Remote-SSH |

Nothing else. No cloud account, no paid tools, no Kubernetes-as-a-service.

!!! tip "Already have a cluster?"
    If you have a running K3s/k8s cluster elsewhere, you can skip [Week 0 setup](setup/unraid-k3s.md). Every lab in weeks 1–8 is cluster-agnostic — it only needs `kubectl` pointed at *something*.

## How each week is shaped

Each week has three pages:

<div class="grid cards" markdown>

-   :material-school-outline: __Lab__

    ---

    A guided walkthrough. Read it top-to-bottom, run every block, and you'll finish the week's objectives. The lab teaches the concept.

-   :material-clipboard-edit-outline: __Exercises__

    ---

    Questions that make you *do it* without the steps. Most take 10–30 minutes each. This is where the learning actually sticks.

-   :material-check-all: __Solutions__

    ---

    The answer key. Peek when stuck — but try the exercise for real first. Getting unstuck yourself is the whole point of the exam.

</div>

**Default cadence:** lab on day 1, exercises on day 2, review solutions on day 3. But do what works for you.

## The CKA weighting

The Certified Kubernetes Administrator exam is weighted:

| Domain | Weight | Covered in |
|---|---|---|
| Cluster Architecture, Installation & Configuration | 25% | Weeks 1, 6 |
| Workloads & Scheduling | 15% | Weeks 2, 6 |
| Services & Networking | 20% | Week 4 |
| Storage | 10% | Week 5 |
| Troubleshooting | 30% | Week 7 |

Week 8 is a weighted mock exam that mirrors this distribution.

## How to use the site

- **Top nav** jumps between sections; the side nav shows the week you're in.
- **`Ctrl/⌘ + K`** opens search — it's fast, fuzzy, and indexes every code block.
- **The copy button** on every code block puts the command straight in your clipboard.
- **Dark/light toggle** in the top right. There's a system-theme mode too.
- **Progress tracker** on the [Dashboard](dashboard.md) — tick off each week, it saves in your browser.
- **Print view** at [Reference → Print View](print/index.md) combines the cheat sheet and YAML templates into a single page you can print double-sided and fold into a desk-side artifact.

## A note on cluster safety

Everything in this course runs on K3s-in-Docker on your Unraid host. It is **not production**, and nothing in the labs should ever touch a production cluster. When an exercise says "drain the node" or "delete the namespace," it means *this* cluster — you can blow it away and rebuild in minutes.

## Ready

[Go set up your cluster (Week 0)](setup/unraid-k3s.md){ .md-button .md-button--primary }
[Skip ahead to Week 1](week-01/lab.md){ .md-button }
