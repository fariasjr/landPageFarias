document.documentElement.classList.add("js");

const menuButton = document.querySelector(".menu-button");
const navLinks = document.querySelector(".nav-links");

const closeMenu = () => {
  if (!navLinks) return;
  navLinks.classList.remove("open");
  if (menuButton) {
    menuButton.setAttribute("aria-expanded", "false");
    menuButton.setAttribute("aria-label", "Abrir menu");
  }
};

if (menuButton && navLinks) {
  menuButton.addEventListener("click", () => {
    const isOpen = navLinks.classList.toggle("open");
    menuButton.setAttribute("aria-expanded", String(isOpen));
    menuButton.setAttribute("aria-label", isOpen ? "Fechar menu" : "Abrir menu");
  });

  navLinks.querySelectorAll("a").forEach((link) => {
    link.addEventListener("click", closeMenu);
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && navLinks.classList.contains("open")) {
      closeMenu();
      menuButton.focus();
    }
  });

  document.addEventListener("click", (event) => {
    if (!navLinks.classList.contains("open")) return;
    if (navLinks.contains(event.target) || menuButton.contains(event.target)) return;
    closeMenu();
  });
}

const revealElements = document.querySelectorAll(".reveal");

if (!("IntersectionObserver" in window)) {
  revealElements.forEach((element) => element.classList.add("visible"));
} else {
  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("visible");
          observer.unobserve(entry.target);
        }
      });
    },
    { threshold: 0.12 }
  );

  revealElements.forEach((element) => observer.observe(element));
}

const year = document.getElementById("year");
if (year) year.textContent = new Date().getFullYear();

/* Cabeçalho com sombra ao rolar + barra de progresso da leitura */
const header = document.querySelector(".header");
const progress = document.querySelector(".scroll-progress");
let ticking = false;

const updateScrollUI = () => {
  const scrollTop = window.scrollY || document.documentElement.scrollTop;
  if (header) header.classList.toggle("scrolled", scrollTop > 8);

  if (progress) {
    const max =
      document.documentElement.scrollHeight - document.documentElement.clientHeight;
    const ratio = max > 0 ? Math.min(scrollTop / max, 1) : 0;
    progress.style.width = `${ratio * 100}%`;
  }

  ticking = false;
};

const requestScrollUpdate = () => {
  if (ticking) return;
  ticking = true;
  window.requestAnimationFrame(updateScrollUI);
};

window.addEventListener("scroll", requestScrollUpdate, { passive: true });
window.addEventListener("resize", requestScrollUpdate);
updateScrollUI();

/* Fecha o menu ao voltar para o layout de desktop */
const desktopQuery = window.matchMedia("(min-width: 881px)");
if (desktopQuery.addEventListener) {
  desktopQuery.addEventListener("change", (event) => {
    if (event.matches) closeMenu();
  });
} else if (desktopQuery.addListener) {
  desktopQuery.addListener((event) => {
    if (event.matches) closeMenu();
  });
}
