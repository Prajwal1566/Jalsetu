// JalSetu UI enhancements: password eye, stat count-up, interactive admin donut chart.
(function () {
    // Native disclosure handles touch and keyboard. Keep desktop hover available.
    const services = document.querySelector('details.has-sub');
    if (services) {
        let hoverOnly = false;
        services.addEventListener('pointerenter', event => {
            if (event.pointerType === 'mouse' && !services.open && matchMedia('(min-width: 1025px)').matches) {
                hoverOnly = true;
                services.open = true;
            }
        });
        services.querySelector('summary').addEventListener('click', event => {
            if (hoverOnly && event.detail > 0) event.preventDefault();
            hoverOnly = false;
        });
        services.addEventListener('pointerleave', () => {
            if (hoverOnly && !services.contains(document.activeElement)) services.open = false;
            hoverOnly = false;
        });
        document.addEventListener('click', event => {
            if (!services.contains(event.target)) services.open = false;
        });
        document.addEventListener('keydown', event => {
            if (event.key === 'Escape' && services.open) {
                event.preventDefault();
                services.open = false;
                if (services.contains(document.activeElement)) services.querySelector('summary').focus();
            }
        });
    }

    const menuToggle = document.getElementById('menu-toggle');
    if (menuToggle) {
        const nav = menuToggle.closest('nav');
        document.addEventListener('click', event => {
            if (!nav.contains(event.target)) menuToggle.checked = false;
        });
        document.addEventListener('keydown', event => {
            if (event.key === 'Escape' && !event.defaultPrevented && menuToggle.checked) {
                menuToggle.checked = false;
                menuToggle.focus();
            }
        });
    }

    // 1. Show / hide password toggle
    var EYE = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></svg>';
    var EYE_OFF = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17.9 17.9A10.9 10.9 0 0 1 12 20C5 20 1 12 1 12a18.5 18.5 0 0 1 5.1-5.9M9.9 4.2A9.1 9.1 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.2 3.2M1 1l22 22"/></svg>';
    document.querySelectorAll('input[type=password]').forEach(function (inp) {
        var wrap = document.createElement('span');
        wrap.className = 'pw-wrap';
        inp.parentNode.insertBefore(wrap, inp);
        wrap.appendChild(inp);
        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'pw-eye';
        btn.setAttribute('aria-label', 'Show password');
        btn.innerHTML = EYE;
        wrap.appendChild(btn);
        btn.addEventListener('click', function () {
            var show = inp.type === 'password';
            inp.type = show ? 'text' : 'password';
            btn.innerHTML = show ? EYE_OFF : EYE;
            btn.classList.toggle('on', show);
            btn.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
        });
    });

    // 2. Subtle stat number count-up (respects reduced motion)
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (!reduceMotion) {
        document.querySelectorAll('.stat strong').forEach(function (el) {
            var target = parseInt(el.textContent.trim(), 10);
            if (!target || target <= 0) return;
            var start = 0;
            var duration = 420;
            var t0 = performance.now();
            function tick(now) {
                var p = Math.min((now - t0) / duration, 1);
                var eased = 1 - Math.pow(1 - p, 3);
                el.textContent = Math.round(start + (target - start) * eased);
                if (p < 1) requestAnimationFrame(tick);
            }
            requestAnimationFrame(tick);
        });
    }

    // 3. Interactive SVG Donut Chart on Admin Dashboard
    var chartHost = document.getElementById('cat-donut-chart');
    if (chartHost) {
        var rows = Array.prototype.slice.call(chartHost.querySelectorAll('[data-label]'));
        var data = rows.map(function (r) {
            return { label: r.getAttribute('data-label'), val: parseInt(r.getAttribute('data-val'), 10) || 0 };
        }).filter(function (d) { return d.val > 0; });

        var total = data.reduce(function (a, b) { return a + b.val; }, 0);
        if (total > 0) {
            var colors = ['var(--info)', 'var(--coral)', 'var(--success)', 'var(--violet)', 'var(--chart-gold)'];
            var radius = 58;
            var circ = 2 * Math.PI * radius;
            var offset = 0;

            var wrap = document.createElement('div');
            wrap.className = 'chart-wrap';

            var svgNS = 'http://www.w3.org/2000/svg';
            var svg = document.createElementNS(svgNS, 'svg');
            svg.setAttribute('viewBox', '0 0 160 160');
            svg.className.baseVal = 'chart-svg';

            var centerNum = document.createElementNS(svgNS, 'text');
            centerNum.setAttribute('x', '80');
            centerNum.setAttribute('y', '74');
            centerNum.setAttribute('class', 'chart-center-num');
            centerNum.textContent = total;

            var centerLbl = document.createElementNS(svgNS, 'text');
            centerLbl.setAttribute('x', '80');
            centerLbl.setAttribute('y', '98');
            centerLbl.setAttribute('class', 'chart-center-lbl');
            centerLbl.textContent = 'Total';

            var legend = document.createElement('div');
            legend.className = 'chart-legend';

            var slices = [];
            var legendItems = [];

            data.forEach(function (d, idx) {
                var pct = d.val / total;
                var dash = pct * circ;
                var color = colors[idx % colors.length];

                var circle = document.createElementNS(svgNS, 'circle');
                circle.setAttribute('cx', '80');
                circle.setAttribute('cy', '80');
                circle.setAttribute('r', String(radius));
                circle.setAttribute('stroke', color);
                circle.setAttribute('stroke-dasharray', dash + ' ' + circ);
                circle.setAttribute('stroke-dashoffset', String(-offset));
                circle.setAttribute('transform', 'rotate(-90 80 80)');
                circle.setAttribute('class', 'chart-slice');
                offset += dash;

                var item = document.createElement('div');
                item.className = 'legend-item';
                item.innerHTML =
                    '<span class="legend-left"><i class="legend-dot" style="background:' + color + '"></i><span class="legend-name"></span></span>' +
                    '<span class="legend-val">' + d.val + '<span>(' + Math.round(pct * 100) + '%)</span></span>';
                item.querySelector('.legend-name').textContent = d.label;

                function activate(on) {
                    slices.forEach(function (s, j) { s.style.opacity = on && j !== idx ? '0.35' : '1'; });
                    circle.classList.toggle('active', on);
                    item.classList.toggle('active', on);
                    if (on) {
                        centerNum.textContent = d.val;
                        centerLbl.textContent = d.label.slice(0, 12);
                    } else {
                        centerNum.textContent = total;
                        centerLbl.textContent = 'Total';
                    }
                }

                circle.addEventListener('mouseenter', function () { activate(true); });
                circle.addEventListener('mouseleave', function () { activate(false); });
                item.addEventListener('mouseenter', function () { activate(true); });
                item.addEventListener('mouseleave', function () { activate(false); });

                slices.push(circle);
                legendItems.push(item);
                svg.appendChild(circle);
                legend.appendChild(item);
            });

            svg.appendChild(centerNum);
            svg.appendChild(centerLbl);
            wrap.appendChild(svg);
            wrap.appendChild(legend);

            chartHost.innerHTML = '';
            chartHost.appendChild(wrap);
        }
    }
})();
