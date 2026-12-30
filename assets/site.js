// Home page: a simulated EEG trace and the part of it inside a chosen band.
// All data is simulated; it illustrates the idea and is not a research result.
(function () {
  const slider = document.getElementById("freq");
  if (!slider) return;
  const HALF_WIDTH = 1.5, SECONDS = 4, POINTS = 480;

  let seed = 11;
  function rand() {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  }

  // Background noise that weakens with frequency, plus two short bursts.
  const parts = [];
  for (let f = 1; f <= 36; f += 0.25) parts.push({ f, a: 1 / Math.sqrt(f), p: 2 * Math.PI * rand() });
  function burst(centre, time, width, size) {
    for (let f = centre - 3; f <= centre + 3; f += 0.25) {
      const a = size * Math.exp(-0.5 * ((f - centre) / width) ** 2);
      parts.push({ f, a, p: -2 * Math.PI * f * time });
    }
  }
  burst(10, 1.2, 0.8, 0.7);
  burst(22, 2.9, 1, 0.45);

  function path(list, middle) {
    let d = "";
    for (let i = 0; i <= POINTS; i++) {
      const t = (i / POINTS) * SECONDS;
      let v = 0;
      for (const c of list) v += c.a * Math.cos(2 * Math.PI * c.f * t + c.p);
      d += (i ? "L" : "M") + i + " " + (middle - v * 5).toFixed(1);
    }
    return d;
  }
  const bandName = (f) => f < 4 ? "delta" : f < 8 ? "theta" : f < 13 ? "alpha / mu" : f < 30 ? "beta" : "gamma";

  document.getElementById("raw").setAttribute("d", path(parts, 65));
  function draw() {
    const f = Number(slider.value);
    const kept = parts.filter((c) => Math.abs(c.f - f) <= HALF_WIDTH);
    const range = `${f - HALF_WIDTH} to ${f + HALF_WIDTH} Hz`;
    document.getElementById("band").setAttribute("d", path(kept, 185));
    document.getElementById("band-label").textContent = `Only ${range}`;
    document.getElementById("readout").textContent = `Keeping ${range}, centred in the ${bandName(f)} range.`;
  }
  slider.addEventListener("input", draw);
  draw();
})();

// Publications page: topic buttons and text search.
(function () {
  const bar = document.querySelector(".filters");
  if (!bar) return;
  const buttons = [...bar.querySelectorAll("button")];
  const search = bar.querySelector("input");
  const items = [...document.querySelectorAll("li[data-topic]")];
  const count = document.getElementById("count");
  let topic = "all";
  bar.hidden = false;

  function apply() {
    const q = search.value.trim().toLowerCase();
    let shown = 0;
    items.forEach(function (li) {
      const ok = (topic === "all" || li.dataset.topic === topic) &&
        li.textContent.toLowerCase().replace(/\s+/g, " ").includes(q);
      li.hidden = !ok;
      if (ok) shown++;
    });
    document.querySelectorAll("[data-group]").forEach(function (g) {
      g.hidden = !g.querySelector("li:not([hidden])");
    });
    buttons.forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.filter === topic)));
    count.textContent = shown
      ? `Showing ${shown} of ${items.length} publications`
      : "No publications match. Try another topic or a shorter search.";
  }
  buttons.forEach((b) => b.addEventListener("click", function () { topic = b.dataset.filter; apply(); }));
  search.addEventListener("input", apply);

  // Links such as publications.html#eeg open with that topic selected.
  function fromHash() {
    const h = location.hash.slice(1);
    if (buttons.some((b) => b.dataset.filter === h)) topic = h;
    apply();
  }
  addEventListener("hashchange", fromHash);
  fromHash();
})();
