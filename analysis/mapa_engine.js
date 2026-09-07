
(function () {
  "use strict";

  // ---------- data ----------
  var STATUS = {
    core:       { label: "núcleo (P/E)",          mark: "",  color: "var(--accent-core)" },
    proven:     { label: "demostrado",             mark: "⊢", color: "var(--proven)" },
    conjecture: { label: "conjetura",              mark: "~", color: "var(--conjecture)" },
    heuristic:  { label: "heurística / analogía",  mark: "≈", color: "var(--heuristic)" },
    open:       { label: "abierto",                mark: "∅", color: "var(--open)" },
    refuted:    { label: "revisado y refutado",    mark: "—", color: "var(--refuted)" }
  };

  var CLUSTERS = [
    { id: "nucleo",    label: "Núcleo" },
    { id: "etapa4",    label: "Etapa 4 (J=S+A)" },
    { id: "clifford",  label: "Clifford / bivector" },
    { id: "discreto",  label: "Discreto / AC" },
    { id: "info",      label: "Información" },
    { id: "frontera",  label: "Frontera abierta" },
    { id: "meta",      label: "Meta / formal" }
  ];

                                                                                            
  var nodes = [
  ];
  var edges = [
  ];


  // ---------- graph setup ----------
  var byId = {};
  nodes.forEach(function (n) {
    n.deg = 0;
  });
  edges.forEach(function (e) {
    var a = e[0], b_ = e[1];
    var na = nodes.find(function (n) { return n.id === a; });
    var nb = nodes.find(function (n) { return n.id === b_; });
    if (na) na.deg++;
    if (nb) nb.deg++;
  });
  nodes.forEach(function (n) { byId[n.id] = n; });

  var canvas = document.getElementById("graph");
  var ctx = canvas.getContext("2d");
  var shell = document.querySelector(".canvas-shell");
  var tooltip = document.getElementById("tooltip");
  var detailEl = document.getElementById("detail");
  var detailHeading = document.getElementById("detail-heading");

  var DPR = Math.min(window.devicePixelRatio || 1, 2);
  var W = 0, H = 0;

  function resize() {
    var r = shell.getBoundingClientRect();
    W = r.width; H = r.height;
    canvas.width = W * DPR;
    canvas.height = H * DPR;
    canvas.style.width = W + "px";
    canvas.style.height = H + "px";
    ctx.setTransform(DPR, 0, 0, DPR, 0, 0);
  }

  // seed positions by cluster, radial
  var clusterAngle = {};
  CLUSTERS.forEach(function (c, i) {
    clusterAngle[c.id] = (i / CLUSTERS.length) * Math.PI * 2;
  });

  function seedPositions() {
    var cx = W / 2, cy = H / 2;
    var R = Math.min(W, H) * 0.34;
    nodes.forEach(function (n) {
      if (n.status === "core") {
        n.x = cx + (n.id === "P" ? -40 : 40);
        n.y = cy + (Math.random() - 0.5) * 20;
      } else {
        var a = clusterAngle[n.cluster] + (Math.random() - 0.5) * 0.9;
        var r = R * (0.55 + Math.random() * 0.55);
        n.x = cx + Math.cos(a) * r;
        n.y = cy + Math.sin(a) * r;
      }
      n.vx = 0; n.vy = 0;
    });
  }

  // ---------- force simulation ----------
  var dragging = null;
  var pinned = {};
  var hovered = null;
  var focused = null; // clicked node id
  var activeStatus = {}; // status filters, all true by default
  var activeCluster = "all";

  Object.keys(STATUS).forEach(function (k) { activeStatus[k] = true; });

  function nodeVisible(n) {
    if (!activeStatus[n.status]) return false;
    if (activeCluster !== "all" && n.cluster !== activeCluster) return false;
    return true;
  }
  function edgeVisible(e) {
    var na = byId[e[0]], nb = byId[e[1]];
    if (!na || !nb) return false;
    if (!nodeVisible(na) || !nodeVisible(nb)) return false;
    if (!activeStatus[e[2]]) return false;
    return true;
  }

  function step() {
    var k = 0.012;          // spring stiffness
    var restLen = 90;
    var repulse = 2600;
    var center = 0.0006;
    var damping = 0.86;
    var cx = W / 2, cy = H / 2;

    // repulsion
    for (var i = 0; i < nodes.length; i++) {
      var a = nodes[i];
      if (!nodeVisible(a)) continue;
      for (var j = i + 1; j < nodes.length; j++) {
        var b_ = nodes[j];
        if (!nodeVisible(b_)) continue;
        var dx = a.x - b_.x, dy = a.y - b_.y;
        var d2 = dx * dx + dy * dy + 0.01;
        var d = Math.sqrt(d2);
        var f = repulse / d2;
        var fx = (dx / d) * f, fy = (dy / d) * f;
        a.vx += fx; a.vy += fy;
        b_.vx -= fx; b_.vy -= fy;
      }
      // cluster cohesion (weak pull toward cluster ray)
      if (a.status !== "core") {
        var ang = clusterAngle[a.cluster];
        var R = Math.min(W, H) * 0.34;
        var tx = cx + Math.cos(ang) * R, ty = cy + Math.sin(ang) * R;
        a.vx += (tx - a.x) * 0.0016;
        a.vy += (ty - a.y) * 0.0016;
      }
      // center pull
      a.vx += (cx - a.x) * center;
      a.vy += (cy - a.y) * center;
    }

    // springs
    edges.forEach(function (e) {
      var na = byId[e[0]], nb = byId[e[1]];
      if (!nodeVisible(na) || !nodeVisible(nb)) return;
      var dx = nb.x - na.x, dy = nb.y - na.y;
      var d = Math.sqrt(dx * dx + dy * dy) + 0.01;
      var diff = (d - restLen) * k;
      var fx = (dx / d) * diff, fy = (dy / d) * diff;
      na.vx += fx; na.vy += fy;
      nb.vx -= fx; nb.vy -= fy;
    });

    nodes.forEach(function (n) {
      if (n === dragging || pinned[n.id]) { n.vx = 0; n.vy = 0; return; }
      n.vx *= damping; n.vy *= damping;
      n.x += n.vx; n.y += n.vy;
      var pad = 26;
      n.x = Math.max(pad, Math.min(W - pad, n.x));
      n.y = Math.max(pad, Math.min(H - pad, n.y));
    });
  }

  function resolveColor(varName) {
    return getComputedStyle(document.documentElement).getPropertyValue(varName.replace("var(", "").replace(")", "")).trim() || varName;
  }

  var colorCache = {};
  function statusColor(status) {
    if (!colorCache[status]) {
      var cssVar = STATUS[status].color;
      colorCache[status] = resolveColor(cssVar);
    }
    return colorCache[status];
  }
  function refreshColorCache() { colorCache = {}; }

  function nodeRadius(n) {
    var base = n.status === "core" ? 15 : 6.5;
    return base + Math.min(n.deg, 8) * 0.9;
  }

  function neighborSet(id) {
    var set = {};
    set[id] = true;
    edges.forEach(function (e) {
      if (e[0] === id) set[e[1]] = true;
      if (e[1] === id) set[e[0]] = true;
    });
    return set;
  }

  function draw() {
    ctx.clearRect(0, 0, W, H);
    var dim = focused ? neighborSet(focused) : null;

    // edges
    edges.forEach(function (e) {
      if (!edgeVisible(e)) return;
      var na = byId[e[0]], nb = byId[e[1]];
      var status = e[2];
      var isDim = dim && !(dim[e[0]] && dim[e[1]]);
      ctx.save();
      ctx.globalAlpha = isDim ? 0.08 : (status === "open" ? 0.45 : 0.75);
      ctx.strokeStyle = statusColor(status);
      ctx.lineWidth = status === "refuted" ? 1.6 : (status === "proven" ? 1.5 : 1.3);
      if (status === "conjecture") ctx.setLineDash([6, 4]);
      else if (status === "heuristic") ctx.setLineDash([1.6, 3.4]);
      else if (status === "open") ctx.setLineDash([2, 5]);
      else if (status === "refuted") ctx.setLineDash([7, 3]);
      else ctx.setLineDash([]);
      ctx.beginPath();
      ctx.moveTo(na.x, na.y);
      ctx.lineTo(nb.x, nb.y);
      ctx.stroke();
      if (status === "refuted") {
        var mx = (na.x + nb.x) / 2, my = (na.y + nb.y) / 2;
        var dx = nb.x - na.x, dy = nb.y - na.y;
        var len = Math.sqrt(dx * dx + dy * dy) || 1;
        var ux = -dy / len, uy = dx / len;
        ctx.setLineDash([]);
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(mx - ux * 6 - uy * 6, my - uy * 6 + ux * 6);
        ctx.lineTo(mx + ux * 6 + uy * 6, my + uy * 6 - ux * 6);
        ctx.stroke();
      }
      ctx.restore();
    });

    // nodes
    nodes.forEach(function (n) {
      if (!nodeVisible(n)) return;
      var isDim = dim && !dim[n.id];
      var r = nodeRadius(n);
      var col = n.status === "core" ? resolveColor("var(--accent-core)") : statusColor(n.status);
      ctx.save();
      ctx.globalAlpha = isDim ? 0.18 : 1;

      if (n.status === "core") {
        var grad = ctx.createRadialGradient(n.x, n.y, 0, n.x, n.y, r * 2.4);
        grad.addColorStop(0, col + "55");
        grad.addColorStop(1, col + "00");
        ctx.fillStyle = grad;
        ctx.beginPath(); ctx.arc(n.x, n.y, r * 2.4, 0, Math.PI * 2); ctx.fill();
      }

      ctx.beginPath();
      ctx.arc(n.x, n.y, r, 0, Math.PI * 2);
      ctx.fillStyle = resolveColor("var(--surface)");
      ctx.fill();
      ctx.lineWidth = n.id === hovered || n.id === focused ? 2.6 : 1.8;
      ctx.strokeStyle = col;
      ctx.stroke();

      if (n.status !== "core") {
        ctx.fillStyle = col;
        ctx.font = "700 " + Math.max(9, r * 0.85) + "px 'Nimbus Mono PS', monospace";
        ctx.textAlign = "center";
        ctx.textBaseline = "middle";
        ctx.fillText(STATUS[n.status].mark, n.x, n.y + 0.5);
      }

      ctx.font = (n.status === "core" ? "700 13px" : "400 11.5px") + " 'Nimbus Roman', Georgia, serif";
      ctx.fillStyle = resolveColor("var(--ink)");
      ctx.textAlign = "center";
      ctx.textBaseline = "top";
      ctx.fillText(n.label, n.x, n.y + r + 4);
      ctx.restore();
    });
  }

  var animId;
  var settleFrames = 0;
  function tick() {
    if (settleFrames < 420) { step(); settleFrames++; }
    else if (dragging) { step(); }
    draw();
    animId = requestAnimationFrame(tick);
  }

  // ---------- interaction ----------
  function nodeAt(px, py) {
    for (var i = nodes.length - 1; i >= 0; i--) {
      var n = nodes[i];
      if (!nodeVisible(n)) continue;
      var r = nodeRadius(n) + 3;
      var dx = px - n.x, dy = py - n.y;
      if (dx * dx + dy * dy <= r * r) return n;
    }
    return null;
  }

  function localPos(evt) {
    var r = canvas.getBoundingClientRect();
    var cx = (evt.touches ? evt.touches[0].clientX : evt.clientX) - r.left;
    var cy = (evt.touches ? evt.touches[0].clientY : evt.clientY) - r.top;
    return { x: cx, y: cy };
  }

  canvas.addEventListener("pointerdown", function (evt) {
    var p = localPos(evt);
    var n = nodeAt(p.x, p.y);
    if (n) {
      dragging = n;
      pinned[n.id] = true;
      canvas.classList.add("dragging");
      canvas.setPointerCapture(evt.pointerId);
    }
  });
  canvas.addEventListener("pointermove", function (evt) {
    var p = localPos(evt);
    if (dragging) {
      dragging.x = p.x; dragging.y = p.y;
      hideTooltip();
      return;
    }
    var n = nodeAt(p.x, p.y);
    hovered = n ? n.id : null;
    canvas.style.cursor = n ? "pointer" : "grab";
    if (n) showTooltip(n, p); else hideTooltip();
  });
  window.addEventListener("pointerup", function (evt) {
    if (dragging) {
      canvas.classList.remove("dragging");
      dragging = null;
    }
  });
  canvas.addEventListener("pointerleave", function () { hovered = null; hideTooltip(); });
  canvas.addEventListener("click", function (evt) {
    var p = localPos(evt);
    var n = nodeAt(p.x, p.y);
    if (n) {
      focused = (focused === n.id) ? null : n.id;
      renderDetail(focused ? byId[focused] : null);
    } else {
      focused = null;
      renderDetail(null);
    }
  });

  function showTooltip(n, p) {
    var s = STATUS[n.status];
    var chipBg = n.status === "core" ? "transparent" : "color-mix(in srgb, " + s.color + " 22%, transparent)";
    var html = '<div class="t-label"><span class="t-mark" style="background:' + chipBg + ';color:' + (n.status === "core" ? "var(--accent-core)" : s.color) + '">' + (s.mark || "★") + '</span>' + n.label + '</div><div class="t-body">' + n.note + '</div><div class="t-ref">' + n.ref + '</div>';
    tooltip.innerHTML = html;
    var tw = 300, th = tooltip.offsetHeight || 90;
    var x = p.x + 16, y = p.y + 12;
    if (x + tw > W) x = p.x - tw - 16;
    if (y + th > H) y = H - th - 10;
    tooltip.style.left = x + "px";
    tooltip.style.top = y + "px";
    tooltip.classList.add("show");
  }
  function hideTooltip() { tooltip.classList.remove("show"); }

  function renderDetail(n) {
    if (!n) {
      detailHeading.textContent = "Selección";
      detailEl.innerHTML = '<span class="empty">Ningún nodo seleccionado — tocá cualquier punto del mapa.</span>';
      return;
    }
    detailHeading.textContent = n.label;
    var s = STATUS[n.status];
    var chipColor = n.status === "core" ? "var(--accent-core)" : s.color;
    var lines = [];
    edges.forEach(function (e) {
      if (e[0] === n.id || e[1] === n.id) {
        var otherId = e[0] === n.id ? e[1] : e[0];
        var other = byId[otherId];
        if (!other) return;
        lines.push('<li><b>' + STATUS[e[2]].mark + '</b> ' + other.label + ' — ' + e[3] + '</li>');
      }
    });
    detailEl.innerHTML =
      '<div class="d-status" style="color:' + chipColor + ';background:color-mix(in srgb,' + chipColor + ' 16%, transparent);border:1px solid color-mix(in srgb,' + chipColor + ' 55%, transparent)">' +
      (n.status === "core" ? "★ núcleo" : s.mark + " " + s.label) + '</div>' +
      '<div>' + n.note + '</div>' +
      '<div class="t-ref" style="margin-top:0.4rem">' + n.ref + '</div>' +
      (lines.length ? '<ul>' + lines.join("") + '</ul>' : '');
  }

  // ---------- legend / filters ----------
  var legendStatusEl = document.getElementById("legend-status");
  Object.keys(STATUS).forEach(function (key) {
    var s = STATUS[key];
    var btn = document.createElement("button");
    btn.className = "legend-row";
    btn.type = "button";
    btn.setAttribute("aria-pressed", "true");
    var swatch = key === "core"
      ? '<span class="legend-swatch" style="color:var(--accent-core)"></span>'
      : '<span class="legend-mark" style="color:' + s.color + '">' + s.mark + '</span>';
    btn.innerHTML = swatch + '<span>' + s.label + '</span>';
    btn.addEventListener("click", function () {
      activeStatus[key] = !activeStatus[key];
      btn.setAttribute("aria-pressed", String(activeStatus[key]));
    });
    legendStatusEl.appendChild(btn);
  });

  var tabsEl = document.getElementById("tabs-cluster");
  var allTab = document.createElement("button");
  allTab.className = "tab"; allTab.type = "button"; allTab.textContent = "Todos";
  allTab.setAttribute("aria-pressed", "true");
  tabsEl.appendChild(allTab);
  var clusterTabs = [allTab];
  CLUSTERS.forEach(function (c) {
    var t = document.createElement("button");
    t.className = "tab"; t.type = "button"; t.textContent = c.label;
    t.setAttribute("aria-pressed", "false");
    t.addEventListener("click", function () {
      activeCluster = c.id;
      clusterTabs.forEach(function (x) { x.setAttribute("aria-pressed", String(x === t)); });
    });
    tabsEl.appendChild(t);
    clusterTabs.push(t);
  });
  allTab.addEventListener("click", function () {
    activeCluster = "all";
    clusterTabs.forEach(function (x) { x.setAttribute("aria-pressed", String(x === allTab)); });
  });

  document.getElementById("btn-reset").addEventListener("click", function () {
    pinned = {};
    focused = null;
    renderDetail(null);
    settleFrames = 0;
    seedPositions();
  });

  // theme change needs color cache refresh
  var mq = window.matchMedia("(prefers-color-scheme: dark)");
  mq.addEventListener && mq.addEventListener("change", refreshColorCache);
  new MutationObserver(refreshColorCache).observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });

  window.addEventListener("resize", function () {
    var oldW = W, oldH = H;
    resize();
    if (oldW && oldH) {
      var sx = W / oldW, sy = H / oldH;
      nodes.forEach(function (n) { n.x *= sx; n.y *= sy; });
    }
  });

  resize();
  seedPositions();
  tick();
})();
