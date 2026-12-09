(function () {
    function init() {
        const toggle = document.getElementById("lodi3dMenuToggle");
        const menu = document.getElementById("lodi3dMenu");
        if (!toggle || !menu) return;

        let stage = document.getElementById("lodi-page-stage");
        let viewport = document.getElementById("lodi-page-viewport");
        if (!stage) {
            stage = document.createElement("div");
            stage.id = "lodi-page-stage";
            viewport = document.createElement("div");
            viewport.id = "lodi-page-viewport";
            document.body.insertBefore(stage, menu);
            stage.appendChild(viewport);

            Array.from(document.body.children).forEach(function (child) {
                if (child === stage || child === menu ||
                    child.tagName === "SCRIPT" ||
                    child.tagName === "LINK") return;
                if (child.tagName === "HEADER" || child.tagName === "MAIN" ||
                    child.tagName === "FOOTER" || child.classList.contains("back-top")) {
                    viewport.appendChild(child);
                }
            });
        }

        function openMenu() {
            document.body.classList.add("lodi-3d-open");
            toggle.classList.add("is-open");
            toggle.setAttribute("aria-expanded", "true");
            toggle.setAttribute("aria-label", "Đóng menu");
            menu.setAttribute("aria-hidden", "false");
        }

        function closeMenu() {
            document.body.classList.remove("lodi-3d-open");
            toggle.classList.remove("is-open");
            toggle.setAttribute("aria-expanded", "false");
            toggle.setAttribute("aria-label", "Mở menu");
            menu.setAttribute("aria-hidden", "true");
        }

        toggle.addEventListener("click", function (event) {
            event.stopPropagation();
            document.body.classList.contains("lodi-3d-open") ? closeMenu() : openMenu();
        });

        stage.addEventListener("click", function (event) {
            if (document.body.classList.contains("lodi-3d-open")) {
                event.preventDefault();
                closeMenu();
            }
        });

        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape") closeMenu();
        });

        menu.querySelectorAll("a").forEach(function (link) {
            link.addEventListener("click", closeMenu);
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
