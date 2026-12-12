(function () {
    function init() {
        const toggle = document.getElementById("lodi3dMenuToggle");
        const menu = document.getElementById("lodi3dMenu");
        const backdrop = document.getElementById("lodi3dMenuBackdrop");
        const closeButton = document.getElementById("lodi3dMenuClose");
        if (!toggle || !menu || !backdrop) return;

        const sideButtons = Array.from(menu.querySelectorAll("[data-menu-side-choice]"));
        let returnFocus = null;

        function setSide(side, persist) {
            const normalizedSide = side === "right" ? "right" : "left";
            menu.dataset.side = normalizedSide;
            sideButtons.forEach(function (button) {
                button.setAttribute("aria-pressed", String(button.dataset.menuSideChoice === normalizedSide));
            });
            if (persist) {
                try { window.localStorage.setItem("lodi-menu-side", normalizedSide); } catch (error) { /* Storage may be disabled. */ }
            }
        }

        let savedSide = "right";
        try { savedSide = window.localStorage.getItem("lodi-menu-side") || "right"; } catch (error) { /* Use the default side. */ }
        setSide(savedSide, false);

        function openMenu() {
            returnFocus = document.activeElement;
            document.body.classList.add("lodi-3d-open");
            toggle.classList.add("is-open");
            toggle.setAttribute("aria-expanded", "true");
            toggle.setAttribute("aria-label", "Đóng menu");
            menu.setAttribute("aria-hidden", "false");
            backdrop.setAttribute("aria-hidden", "false");
            if (closeButton) closeButton.focus({ preventScroll: true });
        }

        function closeMenu(restoreFocus) {
            document.body.classList.remove("lodi-3d-open");
            toggle.classList.remove("is-open");
            toggle.setAttribute("aria-expanded", "false");
            toggle.setAttribute("aria-label", "Mở menu");
            menu.setAttribute("aria-hidden", "true");
            backdrop.setAttribute("aria-hidden", "true");
            if (restoreFocus && returnFocus && typeof returnFocus.focus === "function") {
                returnFocus.focus({ preventScroll: true });
            }
        }

        toggle.addEventListener("click", function (event) {
            event.stopPropagation();
            document.body.classList.contains("lodi-3d-open") ? closeMenu(false) : openMenu();
        });
        backdrop.addEventListener("click", function () { closeMenu(true); });
        if (closeButton) closeButton.addEventListener("click", function () { closeMenu(true); });

        sideButtons.forEach(function (button) {
            button.addEventListener("click", function () {
                setSide(button.dataset.menuSideChoice, true);
            });
        });

        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape" && document.body.classList.contains("lodi-3d-open")) {
                closeMenu(true);
            }
        });

        menu.querySelectorAll("a[href]").forEach(function (link) {
            link.addEventListener("click", function () { closeMenu(false); });
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
