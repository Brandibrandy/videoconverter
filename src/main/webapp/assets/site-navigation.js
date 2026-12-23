(function () {
    const toggle = document.querySelector('.site-nav-toggle');
    const menu = document.getElementById('site-nav-links');
    if (!toggle || !menu) return;

    function setMenuOpen(open) {
        toggle.setAttribute('aria-expanded', String(open));
        toggle.setAttribute('aria-label', open ? 'Close navigation menu' : 'Open navigation menu');
        menu.classList.toggle('is-open', open);
    }

    toggle.addEventListener('click', function () {
        setMenuOpen(toggle.getAttribute('aria-expanded') !== 'true');
    });

    menu.addEventListener('click', function (event) {
        if (event.target.closest('a')) setMenuOpen(false);
    });

    document.addEventListener('click', function (event) {
        if (!toggle.contains(event.target) && !menu.contains(event.target)) setMenuOpen(false);
    });

    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && toggle.getAttribute('aria-expanded') === 'true') {
            setMenuOpen(false);
            toggle.focus();
        }
    });

    window.addEventListener('resize', function () {
        if (window.matchMedia('(min-width: 641px)').matches) setMenuOpen(false);
    });
}());
