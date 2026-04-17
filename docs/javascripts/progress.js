/* 5 Rivers Lab — Kubernetes training site
 * Progress tracker (localStorage) for the dashboard page.
 * Works with Material's navigation.instant — re-initialises on DOM swap.
 */
(function () {
  "use strict";

  const STORAGE_KEY = "k8-5riverslab-progress-v1";
  const LAST_KEY    = "k8-5riverslab-lastactivity-v1";

  function loadState() {
    try {
      return JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}");
    } catch (_) {
      return {};
    }
  }
  function saveState(state) {
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); }
    catch (_) {}
  }
  function stamp() {
    try { localStorage.setItem(LAST_KEY, new Date().toISOString()); }
    catch (_) {}
  }
  function loadLast() {
    try { return localStorage.getItem(LAST_KEY); } catch (_) { return null; }
  }

  function humanAgo(iso) {
    if (!iso) return "—";
    const then = new Date(iso);
    const diff = (Date.now() - then.getTime()) / 1000;
    if (diff < 60) return "just now";
    if (diff < 3600) return Math.floor(diff / 60) + " min ago";
    if (diff < 86400) return Math.floor(diff / 3600) + " hr ago";
    const days = Math.floor(diff / 86400);
    if (days < 30) return days + " day" + (days === 1 ? "" : "s") + " ago";
    return then.toLocaleDateString();
  }

  function init() {
    const container = document.querySelector(".weeks");
    if (!container) return; // not the dashboard page

    const state = loadState();
    const boxes = container.querySelectorAll('input[type="checkbox"][data-key]');
    if (!boxes.length) return;

    boxes.forEach((box) => {
      const key = box.getAttribute("data-key");
      if (state[key]) box.checked = true;
      box.addEventListener("change", () => {
        const s = loadState();
        if (box.checked) { s[key] = true; } else { delete s[key]; }
        saveState(s);
        stamp();
        render();
      });
    });

    const resetBtn = document.getElementById("reset-progress");
    if (resetBtn) {
      resetBtn.addEventListener("click", () => {
        if (!confirm("Reset all progress? This clears your local tracker.")) return;
        localStorage.removeItem(STORAGE_KEY);
        localStorage.removeItem(LAST_KEY);
        boxes.forEach((b) => (b.checked = false));
        render();
      });
    }

    render();

    function render() {
      const s = loadState();
      const total = boxes.length;
      const done = Array.from(boxes).filter((b) => b.checked).length;
      const pct = total ? Math.round((done / total) * 100) : 0;

      // Ring (circumference of r=52 circle)
      const C = 2 * Math.PI * 52; // ~326.7
      const fg = document.querySelector(".dashboard__ring-fg");
      if (fg) {
        fg.setAttribute("stroke-dasharray", C.toFixed(2));
        fg.setAttribute("stroke-dashoffset", (C * (1 - pct / 100)).toFixed(2));
      }
      const pctEl = document.getElementById("progress-pct");
      if (pctEl) pctEl.textContent = pct + "%";

      // Counts
      let labs = 0, ex = 0, weeksComplete = 0;
      container.querySelectorAll(".week").forEach((weekEl) => {
        const wBoxes = weekEl.querySelectorAll('input[type="checkbox"]');
        let weekDone = 0;
        wBoxes.forEach((b) => {
          const k = b.getAttribute("data-key") || "";
          if (b.checked) {
            weekDone++;
            if (k.includes("-lab")) labs++;
            if (k.includes("-ex") || k.includes("-mock")) ex++;
          }
        });
        if (wBoxes.length && weekDone === wBoxes.length) {
          weekEl.classList.add("week--complete");
          weeksComplete++;
        } else {
          weekEl.classList.remove("week--complete");
        }
      });

      const elLabs  = document.getElementById("count-labs");
      const elEx    = document.getElementById("count-ex");
      const elWeeks = document.getElementById("count-weeks");
      const elStreak= document.getElementById("streak");
      if (elLabs)  elLabs.textContent  = String(labs);
      if (elEx)    elEx.textContent    = String(ex);
      if (elWeeks) elWeeks.textContent = weeksComplete + " / 9";
      if (elStreak) elStreak.textContent = humanAgo(loadLast());
    }
  }

  // Material's navigation.instant swaps the document subtree; re-run on nav.
  if (typeof document$ !== "undefined" && document$.subscribe) {
    document$.subscribe(init);
  } else {
    if (document.readyState !== "loading") init();
    else document.addEventListener("DOMContentLoaded", init);
  }
})();
