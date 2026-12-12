/* Changayi — shared header behaviour.
   Small, dependency-free, and safe when the header is absent. */
(function () {
  "use strict";

  var header = document.getElementById("site-header");
  if (!header) return;

  var toggle = document.getElementById("nav-toggle");
  var nav = document.getElementById("primary-nav");
  var firstLink = nav ? nav.querySelector("a") : null;

  function setOpen(open) {
    header.classList.toggle("is-open", open);
    if (toggle) {
      toggle.setAttribute("aria-expanded", String(open));
      toggle.setAttribute("aria-label", open ? "മെനു അടയ്ക്കുക" : "മെനു തുറക്കുക");
    }
    if (open && firstLink) firstLink.focus({ preventScroll: true });
  }

  function close(returnFocus) {
    if (!header.classList.contains("is-open")) return;
    setOpen(false);
    if (returnFocus && toggle) toggle.focus({ preventScroll: true });
  }

  if (toggle) {
    toggle.addEventListener("click", function () {
      setOpen(!header.classList.contains("is-open"));
    });
  }

  if (nav) {
    nav.addEventListener("click", function (event) {
      if (event.target.closest("a")) close(false);
    });
  }

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape") close(true);
  });

  document.addEventListener("pointerdown", function (event) {
    if (!header.classList.contains("is-open")) return;
    if (!header.contains(event.target)) close(false);
  });

  /* Mark the current page in the nav. */
  var path = window.location.pathname.replace(/\/+$/, "") || "/";
  header.querySelectorAll("a[href]").forEach(function (link) {
    var href = link.getAttribute("href");
    if (!href || href.charAt(0) === "#") return;
    var target = href.replace(/\/+$/, "") || "/";
    if (target === path) link.setAttribute("aria-current", "page");
  });
})();
