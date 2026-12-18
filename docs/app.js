(function () {
  'use strict';

  var root = document.documentElement;
  var themeBtn = document.getElementById('theme-toggle');

  function prefersReducedMotion() {
    return window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  }

  function currentTheme() {
    var attr = root.getAttribute('data-theme');
    if (attr === 'dark' || attr === 'light') return attr;
    return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  }

  function syncThemeLabel() {
    if (!themeBtn) return;
    var t = currentTheme();
    var nextLabel = t === 'dark' ? 'Light mode' : 'Dark mode';
    themeBtn.textContent = nextLabel;
    themeBtn.setAttribute('aria-label', 'Switch to ' + nextLabel.toLowerCase());
    themeBtn.setAttribute('aria-pressed', t === 'dark' ? 'true' : 'false');
  }

  syncThemeLabel();

  /* motion-kit themeWipe: circular ink reveal from toggle origin; instant under reduced motion */
  function applyThemeWithWipe(next, event) {
    var apply = function () {
      root.setAttribute('data-theme', next);
      syncThemeLabel();
    };
    if (prefersReducedMotion() || typeof document.startViewTransition !== 'function') {
      apply();
      return;
    }
    var rect = themeBtn ? themeBtn.getBoundingClientRect() : { left: innerWidth - 40, top: 30, width: 0, height: 0 };
    var x = (event && event.clientX > 0) ? event.clientX : rect.left + rect.width / 2;
    var y = (event && event.clientY > 0) ? event.clientY : rect.top + rect.height / 2;
    var r = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
    root.classList.add('mk-wiping');
    var transition = document.startViewTransition(apply);
    transition.ready
      .then(function () {
        root.animate(
          { clipPath: ['circle(0px at ' + x + 'px ' + y + 'px)', 'circle(' + r + 'px at ' + x + 'px ' + y + 'px)'] },
          { duration: 460, easing: 'cubic-bezier(0.65, 0, 0.35, 1)', pseudoElement: '::view-transition-new(root)' }
        );
      })
      .catch(function () {});
    transition.finished
      .catch(function () {})
      .finally(function () { root.classList.remove('mk-wiping'); });
  }

  if (themeBtn) {
    themeBtn.addEventListener('click', function (ev) {
      applyThemeWithWipe(currentTheme() === 'dark' ? 'light' : 'dark', ev);
    });
  }

  /* motion-kit drawCheck: draw hero PREFLIGHT PASS checkmark cleanly on paint */
  var heroCheck = document.getElementById('hero-pass-check');
  if (heroCheck) {
    if (prefersReducedMotion()) {
      heroCheck.classList.add('is-drawn');
    } else {
      requestAnimationFrame(function () {
        requestAnimationFrame(function () { heroCheck.classList.add('is-drawn'); });
      });
    }
  }

  /* Interactive Workbench presets */
  var presets = {
    bracket: {
      caption: 'measurement-intake multiplies a metal wall by 1.75x for PLA (2.5 mm -> 4.38 mm) and keeps the bend radius at 0.75x the wall or more.',
      inputLabel: 'measurements.yaml (example shelf bracket)',
      input: [
        'face_a_length: 45',
        'face_b_length: 40',
        'width: 22',
        'material_thickness: 2.5',
        'material_source: metal',
        'print_material: PLA',
        'hole_diameter: 6',
        'countersink_diameter: 12',
        'countersink_depth: 3',
        'hole_offset: 12',
        'slot_length: 18',
        'slot_width: 7',
        'slot_offset: 20'
      ].join('\n'),
      outputLabel: 'Output (real CLI run, trimmed)',
      output: [
        '$ node measurement-intake/src/index.js measurements.yaml',
        'Derived params:',
        '  face_a_length = 45',
        '  thickness = 4.38',
        '  bend_radius = 3.29',
        '  hole_diameter = 6',
        '  slot_length = 18',
        '  ...',
        'Notes:',
        '  - thickness bumped 2.5mm -> 4.38mm (metal->PLA, 1.75x ...)'
      ].join('\n')
    },
    panel: {
      caption: 'panel-gen converts inches or mm via lib/model-forge/panel.scad and splits oversized panels into bed-sized STL segments.',
      inputLabel: 'part.yaml (Playset Oven Front)',
      input: [
        'unit: in',
        'outer_width: 11.25        # 285.75 mm',
        'outer_height: 9.00        # 228.60 mm',
        'thickness_mm: 3',
        'bed_max_mm: 250',
        'rect_cutouts: [[1.5, 1.5, 8.25, 5.5]]'
      ].join('\n'),
      outputLabel: 'Output (real CLI run)',
      output: [
        '$ node panel-gen/src/index.js oven-front.yaml',
        'oven-front: 285.75mm x 228.60mm, 3mm thick',
        'Split into 2 segments (bed max 250mm):',
        '  output/oven-front-seg1-of-2.stl',
        '  output/oven-front-seg2-of-2.stl'
      ].join('\n')
    },
    preflight: {
      caption: 'preflight runs print-check (6-axis load retention, flat-floor seat, printability) and, when you pass a sliced plate, slice-check (bed temp, bounds, stale STLs).',
      inputLabel: 'checks.yaml (bunk rail clip, excerpt)',
      input: [
        'retention:',
        '  - name: clip on the top rail',
        '    fixed: [{scad: cup-holder.scad, part: rails}]',
        '    moving: {scad: cup-holder.scad, part: clips}',
        '    loads: [-z, +y, -y]',
        '    allow_free: [+x, -x]'
      ].join('\n'),
      outputLabel: 'Output (real CLI run, trimmed)',
      output: [
        '$ python3 pipeline/preflight/preflight.py --checks checks.yaml',
        'PASS  retention / clip on the top rail: holds against -z ...',
        'PASS  retention / clip on the top rail: holds against +y ...',
        'PASS  retention / clip on the top rail: holds against -y ...',
        '3 pass, 0 warn, 0 fail',
        'PREFLIGHT PASS: ready to print'
      ].join('\n')
    }
  };

  var wbBody = document.getElementById('wb-body');
  var wbTabs = document.querySelectorAll('[data-wb-tab]');
  var wbCaption = document.getElementById('wb-caption');
  var wbInLabel = document.getElementById('wb-in-label');
  var wbIn = document.getElementById('wb-in');
  var wbOutLabel = document.getElementById('wb-out-label');
  var wbOut = document.getElementById('wb-out');
  var wbSvgs = document.querySelectorAll('[data-wb-svg]');

  function selectWb(key) {
    var data = presets[key];
    if (!data) return;
    if (wbBody && !prefersReducedMotion()) {
      wbBody.classList.add('is-switching');
      setTimeout(function () { wbBody.classList.remove('is-switching'); }, 120);
    }
    wbTabs.forEach(function (btn) {
      var on = btn.getAttribute('data-wb-tab') === key;
      btn.setAttribute('aria-selected', on ? 'true' : 'false');
      btn.tabIndex = on ? 0 : -1;
    });
    wbSvgs.forEach(function (svg) {
      svg.hidden = svg.getAttribute('data-wb-svg') !== key;
    });
    if (wbCaption) wbCaption.textContent = data.caption;
    if (wbInLabel) wbInLabel.textContent = data.inputLabel;
    if (wbIn) wbIn.textContent = data.input;
    if (wbOutLabel) wbOutLabel.textContent = data.outputLabel;
    if (wbOut) wbOut.textContent = data.output;
  }

  wbTabs.forEach(function (btn) {
    btn.addEventListener('click', function () { selectWb(btn.getAttribute('data-wb-tab')); });
  });

  /* Quickstart tabs + copy button with drawCheck feedback */
  var qsModes = {
    install: {
      cmd: [
        'git clone https://github.com/mdostal/model-forge.git',
        'cd model-forge/pipeline',
        'npm ci && npm test',
        'node measurement-intake/src/index.js \\',
        '  ../projects/furniture-brackets/measurements.yaml'
      ].join('\n'),
      out: [
        'tests 28',
        'pass 28',
        'fail 0',
        '',
        'Derived params:',
        '  face_a_length = 21.7',
        '  thickness = 1.75',
        '  bend_radius = 1.31',
        '  ...',
        '(dry run — pass --output <file.stl> to render)'
      ].join('\n')
    },
    library: {
      cmd: [
        './scripts/install-openscad-lib.sh',
        '',
        '// Inside any OpenSCAD file:',
        'use <model-forge/panel.scad>',
        'panel_with_cutouts(285.75, 228.6, 3);'
      ].join('\n'),
      out: [
        'Linked ~/Documents/OpenSCAD/libraries/model-forge -> <checkout>/lib/model-forge',
        'Verify in OpenSCAD: Help > Library Info should list this under User Library Path.'
      ].join('\n')
    },
    preflight: {
      cmd: [
        'python3 pipeline/preflight/preflight.py \\',
        '  --checks projects/bunk-accessories/checks.yaml',
        '',
        '# add a sliced plate to also audit bed, bounds and stale STLs:',
        '#   ... plate.gcode.3mf --sources output/part.stl'
      ].join('\n'),
      out: [
        '96 pass, 0 warn, 0 fail',
        '',
        'PREFLIGHT PASS: ready to print'
      ].join('\n')
    }
  };

  var qsTabs = document.querySelectorAll('[data-qs-tab]');
  var qsCmd = document.getElementById('qs-cmd');
  var qsOut = document.getElementById('qs-out');
  var copyBtn = document.getElementById('copy-install-btn');
  var copyLabel = document.getElementById('copy-btn-label');
  var copyCheck = document.getElementById('copy-btn-check');
  var copyStatus = document.getElementById('copy-status');
  var activeQs = 'install';

  function selectQs(key) {
    var data = qsModes[key];
    if (!data) return;
    activeQs = key;
    qsTabs.forEach(function (btn) {
      var on = btn.getAttribute('data-qs-tab') === key;
      btn.setAttribute('aria-selected', on ? 'true' : 'false');
      btn.tabIndex = on ? 0 : -1;
    });
    if (qsCmd) qsCmd.textContent = data.cmd;
    if (qsOut) qsOut.textContent = data.out;
  }

  qsTabs.forEach(function (btn) {
    btn.addEventListener('click', function () { selectQs(btn.getAttribute('data-qs-tab')); });
  });

  if (copyBtn) {
    copyBtn.addEventListener('click', function () {
      var text = qsModes[activeQs].cmd;
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).catch(function () {});
      }
      if (copyLabel) copyLabel.textContent = 'Copied!';
      if (copyStatus) copyStatus.textContent = 'Commands copied to clipboard';
      if (copyCheck) {
        copyCheck.hidden = false;
        copyCheck.classList.remove('is-drawn');
        void copyCheck.getBoundingClientRect();
        requestAnimationFrame(function () { copyCheck.classList.add('is-drawn'); });
      }
      setTimeout(function () {
        if (copyLabel) copyLabel.textContent = 'Copy commands';
        if (copyCheck) {
          copyCheck.hidden = true;
          copyCheck.classList.remove('is-drawn');
        }
        if (copyStatus) copyStatus.textContent = '';
      }, 2000);
    });
  }


  /* Tab lists: arrow keys, Home and End move between tabs (roving tabindex) */
  document.querySelectorAll('[role="tablist"]').forEach(function (list) {
    var tabs = Array.prototype.slice.call(list.querySelectorAll('[role="tab"]'));
    tabs.forEach(function (t) { t.tabIndex = t.getAttribute('aria-selected') === 'true' ? 0 : -1; });
    list.addEventListener('keydown', function (ev) {
      var i = tabs.indexOf(document.activeElement);
      if (i < 0) return;
      var n = null;
      if (ev.key === 'ArrowRight') n = (i + 1) % tabs.length;
      else if (ev.key === 'ArrowLeft') n = (i - 1 + tabs.length) % tabs.length;
      else if (ev.key === 'Home') n = 0;
      else if (ev.key === 'End') n = tabs.length - 1;
      if (n === null) return;
      ev.preventDefault();
      tabs[n].focus();
      tabs[n].click();
    });
  });

  /* Scrollspy: mark the nav link of the section in view */
  var navLinks = document.querySelectorAll('.header-nav a[href^="#"]');
  if ('IntersectionObserver' in window && navLinks.length) {
    var spy = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (!en.isIntersecting) return;
        navLinks.forEach(function (a) {
          a.classList.toggle('is-active', a.getAttribute('href') === '#' + en.target.id);
        });
      });
    }, { rootMargin: '-35% 0px -55% 0px' });
    ['preview', 'capabilities', 'projects', 'quickstart'].forEach(function (id) {
      var el = document.getElementById(id);
      if (el) spy.observe(el);
    });
  }

  /* Keyboard shortcuts: 'q' jumps to Quickstart, 't' toggles theme */
  document.addEventListener('keydown', function (ev) {
    if (ev.metaKey || ev.ctrlKey || ev.altKey) return;
    var tag = (ev.target && ev.target.tagName) || '';
    if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
    if (ev.key === 'q') {
      var qs = document.getElementById('quickstart');
      if (qs) qs.scrollIntoView({ behavior: prefersReducedMotion() ? 'auto' : 'smooth' });
    } else if (ev.key === 't') {
      applyThemeWithWipe(currentTheme() === 'dark' ? 'light' : 'dark');
    }
  });
})();
