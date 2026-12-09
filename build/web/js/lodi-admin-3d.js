(function () {
    function init() {
        const body = document.body;
        const menu = document.getElementById("lodiAdminSidebar");
        if (!menu || body.dataset.lodiAdmin3dReady === "true") return;
        body.dataset.lodiAdmin3dReady = "true";

        const toggle = document.createElement("button");
        toggle.type = "button";
        toggle.className = "lodi-admin-menu-toggle";
        toggle.setAttribute("aria-expanded", "false");
        toggle.setAttribute("aria-controls", "lodiAdminSidebar");
        toggle.setAttribute("aria-label", "Mở menu quản trị");
        toggle.innerHTML = '<span class="lodi-admin-menu-label">MENU</span><span class="lodi-admin-menu-icon" aria-hidden="true"><i></i><i></i><i></i></span>';
        body.appendChild(toggle);

        menu.classList.add("lodi-admin-3d-menu");
        menu.setAttribute("aria-hidden", "true");
        menu.setAttribute("inert", "");
        body.appendChild(menu);

        const stage = document.createElement("div");
        stage.id = "lodi-admin-stage";
        const viewport = document.createElement("div");
        viewport.id = "lodi-admin-viewport";
        stage.appendChild(viewport);
        body.insertBefore(stage, body.firstChild);

        Array.from(body.children).forEach(function (child) {
            if (child === stage || child === menu || child === toggle ||
                child.tagName === "SCRIPT" || child.tagName === "STYLE" ||
                child.tagName === "LINK") return;
            viewport.appendChild(child);
        });

        body.classList.add("lodi-admin-ready");

        function closeMenu() {
            body.classList.remove("lodi-admin-3d-open");
            toggle.classList.remove("is-open");
            toggle.setAttribute("aria-expanded", "false");
            toggle.setAttribute("aria-label", "Mở menu quản trị");
            menu.setAttribute("aria-hidden", "true");
            menu.setAttribute("inert", "");
        }

        function openMenu() {
            body.classList.add("lodi-admin-3d-open");
            toggle.classList.add("is-open");
            toggle.setAttribute("aria-expanded", "true");
            toggle.setAttribute("aria-label", "Đóng menu quản trị");
            menu.setAttribute("aria-hidden", "false");
            menu.removeAttribute("inert");
        }

        toggle.addEventListener("click", function (event) {
            event.stopPropagation();
            if (body.classList.contains("lodi-admin-3d-open")) closeMenu();
            else openMenu();
        });

        stage.addEventListener("click", function (event) {
            if (!body.classList.contains("lodi-admin-3d-open")) return;
            event.preventDefault();
            closeMenu();
        });

        function navigateWithTransition(event, link) {
            if (event.defaultPrevented || event.button !== 0 || event.metaKey ||
                event.ctrlKey || event.shiftKey || event.altKey ||
                (link.target && link.target !== "_self") ||
                link.hasAttribute("download")) return;
            const destination = new URL(link.href, window.location.href);
            if (destination.origin !== window.location.origin ||
                (destination.pathname === window.location.pathname &&
                 destination.search === window.location.search)) return;

            event.preventDefault();
            closeMenu();
            body.classList.add("lodi-admin-leaving");
            window.setTimeout(function () {
                window.location.assign(destination.href);
            }, 200);
        }

        menu.querySelectorAll("a[href]").forEach(function (link) {
            link.addEventListener("click", function (event) {
                navigateWithTransition(event, link);
            });
        });

        document.addEventListener("click", function (event) {
            if (!event.target.closest) return;
            const link = event.target.closest("a[href]");
            if (!link || link.closest("#lodiAdminSidebar")) return;
            navigateWithTransition(event, link);
        });

        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape") closeMenu();
        });

        window.addEventListener("pageshow", function () {
            body.classList.remove("lodi-admin-leaving");
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
