// Spacing self-check for a rendered page (ui-design skill). Plain JS, no dependencies. Reports, never fails.
//   Playwright: await page.addScriptTag({path: '.agents/skills/ui-design/spacing-check.js'});
//               const findings = await page.evaluate(() => spacingCheck({overlay: true}))
//   Or paste the file into the devtools console, then run spacingCheck({overlay: true}).
// Options: root (document.body), headingRatio (2), minGap (4 px), overlay (false). spacingCheck.clear() removes the overlay.
// Rules: heading (more space below than above), inside-between (padding >= gap between cards), touch (a box touching a neighbour, or text its own edge).
function spacingCheck(opts) {
  var o = Object.assign({ root: document.body, headingRatio: 2, minGap: 4, overlay: false }, opts || {});
  var out = [], flagged = [];
  var px = function (v) { return parseFloat(v) || 0; };
  var cs = function (e) { return getComputedStyle(e); };
  function visible(e) {
    var s = cs(e), r = e.getBoundingClientRect();
    return s.display !== 'none' && s.visibility !== 'hidden' && r.width > 0 && r.height > 0;
  }
  function sel(e) {
    var parts = [];
    for (var i = 0; e && e.nodeType === 1 && i < 3; i++, e = e.parentElement) {
      var c = typeof e.className === 'string' ? e.className.trim().split(/\s+/).filter(Boolean).join('.') : '';
      parts.unshift(e.tagName.toLowerCase() + (e.id ? '#' + e.id : '') + (c ? '.' + c : ''));
    }
    return parts.join(' > ');
  }
  function add(rule, e, detail) { out.push({ rule: rule, selector: sel(e), detail: detail }); flagged.push(e); }
  function sibs(e, dir) {
    for (var n = dir < 0 ? e.previousElementSibling : e.nextElementSibling; n; n = dir < 0 ? n.previousElementSibling : n.nextElementSibling)
      if (visible(n) && cs(n).position !== 'absolute' && cs(n).position !== 'fixed') return n;
    return null;
  }
  function boxed(e) {
    var s = cs(e), p = cs(e.parentElement);
    var border = ['Top', 'Right', 'Bottom', 'Left'].some(function (k) { return px(s['border' + k + 'Width']) > 0 && s['border' + k + 'Style'] !== 'none'; });
    var bg = s.backgroundColor !== 'rgba(0, 0, 0, 0)' && s.backgroundColor !== p.backgroundColor;
    return border || bg || s.backgroundImage !== 'none';
  }
  var gapV = function (a, b) { return b.getBoundingClientRect().top - a.getBoundingClientRect().bottom; };
  function gapBetween(a, b) {
    var ra = a.getBoundingClientRect(), rb = b.getBoundingClientRect();
    var v = Math.max(rb.top - ra.bottom, ra.top - rb.bottom), h = Math.max(rb.left - ra.right, ra.left - rb.right);
    return Math.max(v, h);
  }
  var all = Array.prototype.filter.call(o.root.querySelectorAll('*'), visible);

  // a. headings and labels: closer to what they introduce than to what came before
  all.filter(function (e) { return e.matches('h1,h2,h3,h4,h5,h6,legend,label,[role=heading]'); }).forEach(function (e) {
    var prev = sibs(e, -1), next = sibs(e, 1);
    var above = prev ? gapV(prev, e) : null, below = next ? gapV(e, next) : null;
    if (e.tagName === 'LABEL') {
      var ctl = e.control || e.querySelector('input,select,textarea');
      if (!ctl || e.contains(ctl) || !prev || !visible(ctl)) return;
      var toCtl = Math.abs(gapBetween(e, ctl)), toPrev = Math.abs(gapBetween(prev, e));
      if (toCtl >= toPrev) add('heading', e, 'label is ' + Math.round(toCtl) + 'px from its control, ' + Math.round(toPrev) + 'px from the previous element');
    } else if (above !== null && below !== null && above < below * o.headingRatio) {
      add('heading', e, 'gap above ' + Math.round(above) + 'px, below ' + Math.round(below) + 'px (want above >= ' + o.headingRatio + 'x below)');
    }
  });

  // b. cards: inner padding must stay smaller than the gap between cards
  all.forEach(function (p) {
    var kids = Array.prototype.filter.call(p.children, function (k) { return visible(k) && boxed(k); });
    if (kids.length < 2) return;
    var min = Infinity;
    for (var i = 1; i < kids.length; i++) min = Math.min(min, Math.abs(gapBetween(kids[i - 1], kids[i])));
    kids.forEach(function (k) {
      var s = cs(k), pad = Math.max(px(s.paddingTop), px(s.paddingRight), px(s.paddingBottom), px(s.paddingLeft));
      if (pad >= min) add('inside-between', k, 'padding ' + pad + 'px is not smaller than the ' + Math.round(min) + 'px gap between boxes');
    });
  });

  // c. touching: siblings closer than minGap, and boxed text with no padding
  var blockish = function (e) { return cs(e).display !== 'inline'; };
  all.forEach(function (e) {
    if (!e.parentElement || !blockish(e)) return;
    var next = sibs(e, 1);
    if (next && blockish(next) && (boxed(e) || boxed(next))) {
      var g = gapBetween(e, next);
      if (g < o.minGap) add('touch', e, (g < 0 ? 'overlaps' : 'only ' + Math.round(g) + 'px from') + ' ' + sel(next));
    }
    var hasText = Array.prototype.some.call(e.childNodes, function (n) { return n.nodeType === 3 && n.textContent.trim(); });
    var s = cs(e);
    if (hasText && boxed(e) && ['Top', 'Right', 'Bottom', 'Left'].some(function (k) { return px(s['padding' + k]) === 0; }))
      add('touch', e, 'text touches its own edge (padding 0 on a bordered or filled box)');
  });

  spacingCheck.clear();
  if (o.overlay) {
    var tint = function (r, l, t, w, h, c) {
      var d = document.createElement('div');
      d.className = 'spacing-overlay';
      d.style.cssText = 'position:absolute;pointer-events:none;z-index:2147483647;background:' + c + ';left:' + (r.left + scrollX + l) + 'px;top:' + (r.top + scrollY + t) + 'px;width:' + w + 'px;height:' + h + 'px';
      document.body.appendChild(d);
    };
    all.filter(blockish).forEach(function (e) {
      var s = cs(e), r = e.getBoundingClientRect(), m = ['Top', 'Right', 'Bottom', 'Left'].map(function (k) { return px(s['margin' + k]); });
      var p = ['Top', 'Right', 'Bottom', 'Left'].map(function (k) { return px(s['padding' + k]); });
      var orange = 'rgba(255,140,0,.25)', green = 'rgba(0,160,0,.25)';
      tint(r, 0, -m[0], r.width, m[0], orange); tint(r, 0, r.height, r.width, m[2], orange);
      tint(r, -m[3], 0, m[3], r.height, orange); tint(r, r.width, 0, m[1], r.height, orange);
      tint(r, 0, 0, r.width, p[0], green); tint(r, 0, r.height - p[2], r.width, p[2], green);
      tint(r, 0, 0, p[3], r.height, green); tint(r, r.width - p[1], 0, p[1], r.height, green);
    });
    flagged.forEach(function (e) { e.style.outline = '2px solid red'; e.setAttribute('data-spacing-flagged', ''); });
  }
  return out;
}
spacingCheck.clear = function () {
  document.querySelectorAll('.spacing-overlay').forEach(function (n) { n.remove(); });
  document.querySelectorAll('[data-spacing-flagged]').forEach(function (n) { n.style.outline = ''; n.removeAttribute('data-spacing-flagged'); });
};
