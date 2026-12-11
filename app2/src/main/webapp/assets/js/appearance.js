(() => {
    const root = document.documentElement;
    const key = 'jalsetu_theme';
    const system = matchMedia('(prefers-color-scheme: dark)');
    const reduced = matchMedia('(prefers-reduced-motion: reduce)');
    let transition;

    function savedChoice() {
        try { return localStorage.getItem(key); } catch { return null; }
    }

    let choice = savedChoice();
    function currentTheme() {
        return choice === 'dark' || choice === 'light' ? choice : system.matches ? 'dark' : 'light';
    }
    function apply() {
        root.dataset.theme = currentTheme();
        const button = document.getElementById('theme-toggle');
        if (button) {
            const dark = root.dataset.theme === 'dark';
            button.hidden = false;
            button.setAttribute('aria-pressed', String(dark));
            button.title = dark ? 'Switch to light mode' : 'Switch to dark mode';
        }
    }
    function refresh() {
        choice = savedChoice();
        apply();
    }

    apply();
    document.addEventListener('DOMContentLoaded', apply);
    if (system.addEventListener) system.addEventListener('change', apply);
    else system.addListener(apply);
    window.addEventListener('storage', event => {
        if (event.key === key || event.key === null) refresh();
    });
    window.addEventListener('pageshow', event => { if (event.persisted) refresh(); });

    document.addEventListener('click', event => {
        const button = event.target.closest('#theme-toggle');
        if (!button) return;
        choice = currentTheme() === 'dark' ? 'light' : 'dark';
        try { localStorage.setItem(key, choice); } catch { /* The page still switches without storage. */ }
        if (transition) {
            transition.skipTransition();
            apply();
            return;
        }
        if (reduced.matches || typeof document.startViewTransition !== 'function') {
            apply();
            return;
        }
        const rect = button.getBoundingClientRect();
        const x = rect.left + rect.width / 2;
        const y = rect.top + rect.height / 2;
        const radius = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
        root.style.setProperty('--reveal-origin', x + 'px ' + y + 'px');
        root.style.setProperty('--reveal-radius', Math.ceil(radius) + 'px');
        root.classList.add('theme-reveal');
        function finish() {
            transition = null;
            root.classList.remove('theme-reveal');
            apply();
        }
        try {
            transition = document.startViewTransition(apply);
            transition.ready.catch(() => {}); // A second click can skip the animation.
            transition.finished.then(finish, finish);
        } catch {
            finish();
        }
    });
})();
