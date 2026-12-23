(function () {
    let host;
    let navigationObserver;

    function updateHostPosition() {
        if (!host) return;
        const navigation = document.querySelector('.site-nav');
        const top = navigation ? navigation.getBoundingClientRect().bottom + 12 : 16;
        host.style.setProperty('--notification-top', Math.max(12, top) + 'px');
    }

    function getHost() {
        if (host) return host;

        host = document.createElement('div');
        host.className = 'toast-host';
        host.setAttribute('role', 'region');
        host.setAttribute('aria-label', 'Notifications');
        document.body.appendChild(host);
        updateHostPosition();

        window.addEventListener('resize', updateHostPosition);
        window.addEventListener('scroll', updateHostPosition, { passive: true });

        const navigation = document.querySelector('.site-nav');
        if (navigation && 'ResizeObserver' in window) {
            navigationObserver = new ResizeObserver(updateHostPosition);
            navigationObserver.observe(navigation);
        }

        return host;
    }

    window.showAppNotification = function (message, type, duration) {
        const text = String(message || '').trim();
        if (!text) return null;

        const level = type === 'error' ? 'error' : type === 'info' ? 'info' : 'success';
        const notification = document.createElement('div');
        notification.className = 'app-toast app-toast-' + level;
        notification.setAttribute('role', level === 'error' ? 'alert' : 'status');
        notification.setAttribute('aria-live', level === 'error' ? 'assertive' : 'polite');
        notification.setAttribute('aria-atomic', 'true');

        const content = document.createElement('span');
        content.textContent = text;

        const close = document.createElement('button');
        close.type = 'button';
        close.className = 'app-toast-close';
        close.setAttribute('aria-label', 'Dismiss notification');
        close.textContent = '×';

        notification.append(content, close);
        const toastHost = getHost();
        toastHost.appendChild(notification);

        while (toastHost.children.length > 4) {
            toastHost.firstElementChild.remove();
        }

        let timer;
        let remaining = duration || (level === 'error' ? 7000 : 4500);
        let startedAt;

        function dismiss() {
            if (!notification.isConnected) return;
            window.clearTimeout(timer);
            notification.classList.add('is-leaving');
            window.setTimeout(function () {
                notification.remove();
            }, 150);
        }

        function pause() {
            if (!timer) return;
            window.clearTimeout(timer);
            timer = null;
            remaining -= Date.now() - startedAt;
        }

        function resume() {
            if (timer || !notification.isConnected) return;
            startedAt = Date.now();
            timer = window.setTimeout(dismiss, Math.max(500, remaining));
        }

        close.addEventListener('click', dismiss);
        notification.addEventListener('mouseenter', pause);
        notification.addEventListener('mouseleave', resume);
        notification.addEventListener('focusin', pause);
        notification.addEventListener('focusout', function (event) {
            if (!notification.contains(event.relatedTarget)) resume();
        });
        resume();

        return notification;
    };
}());
