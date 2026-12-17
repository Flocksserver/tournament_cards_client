// Vendored from Flocksserver/tt-hub (site/shell/tt-shell.js). Edit there, then copy here.
// Shared header/footer for all table tennis tools.
//
// Usage in any page (vanilla, Flutter web, Svelte, ...):
//   <meta name="tt-hub" content="https://…/">   (optional, see below)
//   <script type="module" src="…/shell/tt-shell.js"></script>
//   <tt-header active="training|turnier|regeln"></tt-header>
//   ...
//   <tt-footer></tt-footer>          (compact: one slim line, for apps with a fixed footer)
//
// Styles: shell/tokens.css (and shell/ui.css for tool pages) before this script, see
// docs/design-system.md.
//
// Hub URL: taken from <meta name="tt-hub">, otherwise the folder above this
// script. An empty meta content means "no hub yet": the brand is not linked
// and the rules entry (which only exists on the hub) is hidden.
//
// Language: the shell owns `document.documentElement.lang` ("de" | "en"),
// persists it in localStorage and fires `tt-lang` on window when it changes.
// Tools with their own i18n bridge both ways:
//   window.addEventListener("tt-lang", e => myI18n.setLang(e.detail.lang));
//   if (TTShell.hasPreference()) myI18n.setLang(TTShell.getLang());
//   else TTShell.setLang(myI18n.lang);

const hubMeta = document.querySelector('meta[name="tt-hub"]');
const HUB = hubMeta ? hubMeta.content.trim() : new URL("../", import.meta.url).href;

const BRAND = { de: "TT-Hub", en: "TT-Hub" };

// The tools live on the hub (/training/, /turnier/); pages without a hub link to the live one.
const SITE = HUB || "https://tt.flocksserver.de/";

const NAV = [
  { id: "training", href: `${SITE}training/`, de: "Training", en: "Training" },
  { id: "turnier", href: `${SITE}turnier/`, de: "Turnier", en: "Tournament" },
  { id: "regeln", href: HUB && `${HUB}#spielbetrieb`, de: "Spielbetrieb", en: "Leagues" },
].filter(n => n.href);

const FOOTER = [
  { href: "https://flocksserver.de/impressum.html", de: "Impressum", en: "Imprint" },
  { href: "https://flocksserver.de/datenschutz.html", de: "Datenschutz", en: "Privacy" },
  { href: "https://github.com/Flocksserver", de: "GitHub", en: "GitHub" },
  { href: "mailto:flocksserver@gmail.com?subject=Feedback%20TT-Hub", de: "Feedback", en: "Feedback" },
];

const SUPPORT = "https://www.buymeacoffee.com/flocksservK";

const STORAGE_KEY = "tt-lang";

function preferredLang() {
  const url = new URLSearchParams(location.search).get("lang");
  if (url === "de" || url === "en") return url;
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    if (stored === "de" || stored === "en") return stored;
  } catch (_) { /* storage blocked */ }
  return null;
}

function initialLang() {
  return preferredLang() ?? ((navigator.language || "de").toLowerCase().startsWith("de") ? "de" : "en");
}

/** True if the language came from ?lang= or an earlier choice, not the browser default. */
export function hasPreference() {
  return preferredLang() !== null;
}

// The shell keeps its own state: tools may write <html lang> themselves.
let current = initialLang();

export function getLang() {
  return current;
}

export function setLang(lang) {
  if (lang !== "de" && lang !== "en") return;
  current = lang;
  document.documentElement.lang = lang;
  try { localStorage.setItem(STORAGE_KEY, lang); } catch (_) { /* ignore */ }
  window.dispatchEvent(new CustomEvent("tt-lang", { detail: { lang } }));
}

const LOGO = `
<svg viewBox="0 0 32 32" width="28" height="28" aria-hidden="true">
  <circle cx="13" cy="13" r="10" fill="var(--tt-brand, #33cc00)"/>
  <rect x="19.5" y="18" width="5" height="11" rx="2.5" transform="rotate(-45 22 23.5)" fill="var(--tt-ink, #1a1f24)"/>
  <circle cx="25.5" cy="6.5" r="3.2" fill="#fff" stroke="var(--tt-ink, #1a1f24)" stroke-width="1.4"/>
</svg>`;

const BASE_CSS = `
  :host { display: block; font-family: var(--tt-font, system-ui, sans-serif); color: var(--tt-ink, #1a1f24); }
  a { color: inherit; text-decoration: none; }
  a:focus-visible, button:focus-visible { outline: 2px solid var(--tt-brand, #33cc00); outline-offset: 2px; border-radius: 6px; }
  .wrap { max-width: var(--tt-max, 1120px); margin: 0 auto; padding: 0 20px; box-sizing: border-box; }
`;

class TTHeader extends HTMLElement {
  static observedAttributes = ["active"];

  connectedCallback() {
    if (!this.shadowRoot) this.attachShadow({ mode: "open" });
    this.render();
    this._onLang = () => this.render();
    window.addEventListener("tt-lang", this._onLang);
  }

  disconnectedCallback() {
    window.removeEventListener("tt-lang", this._onLang);
  }

  attributeChangedCallback() {
    if (this.shadowRoot) this.render();
  }

  render() {
    const lang = getLang();
    const active = this.getAttribute("active");
    const links = NAV.map(n => `
      <a class="nav-link ${n.id === active ? "active" : ""}" data-pillar="${n.id}" href="${n.href}"
         ${n.id === active ? 'aria-current="page"' : ""}>${n[lang]}</a>`).join("");
    this.shadowRoot.innerHTML = `
      <style>
        ${BASE_CSS}
        :host { position: sticky; top: 0; z-index: 100; }
        header { background: var(--tt-surface, #fff);
                 border-bottom: 1px solid var(--tt-line, #e3e7eb); }
        .bar { display: flex; align-items: center; gap: 24px; height: var(--tt-header-h, 60px); }
        .brand { display: flex; align-items: center; gap: 10px; font-weight: 700; font-size: 17px; letter-spacing: -.01em; }
        nav { display: flex; gap: 4px; margin-left: auto; }
        .nav-link { padding: 8px 12px; border-radius: 8px; font-size: 15px; color: var(--tt-muted, #5f6873); white-space: nowrap; }
        .nav-link:hover { background: var(--tt-bg, #f5f7f8); color: var(--tt-ink, #1a1f24); }
        .nav-link.active { color: var(--tt-ink, #1a1f24); font-weight: 600; box-shadow: inset 0 -2px 0 var(--accent); }
        .nav-link[data-pillar="training"] { --accent: var(--tt-training, #1d4ed8); }
        .nav-link[data-pillar="turnier"] { --accent: var(--tt-turnier, #1f7a00); }
        .nav-link[data-pillar="regeln"] { --accent: var(--tt-regeln, #b86a00); }
        .lang { display: flex; border: 1px solid var(--tt-line, #e3e7eb); border-radius: 8px; overflow: hidden; }
        .lang button { font: inherit; font-size: 13px; padding: 5px 9px; border: 0; background: transparent;
                       color: var(--tt-muted, #5f6873); cursor: pointer; }
        .lang button[aria-pressed="true"] { background: var(--tt-brand-soft, #ebf9e5); color: var(--tt-brand-ink, #1f7a00); font-weight: 600; }
        @media (max-width: 640px) {
          .bar { gap: 10px; }
          .nav-link { padding: 8px 7px; font-size: 14px; }
        }
        @media (max-width: 420px) {
          .brand span { display: none; }
        }
      </style>
      <header>
        <div class="wrap bar">
          ${HUB ? `<a class="brand" href="${HUB}">` : '<span class="brand">'}${LOGO}<span>${BRAND[lang]}</span>${HUB ? "</a>" : "</span>"}
          <nav aria-label="${lang === "de" ? "Bereiche" : "Sections"}">${links}</nav>
          <div class="lang" role="group" aria-label="${lang === "de" ? "Sprache" : "Language"}">
            <button type="button" data-lang="de" aria-pressed="${lang === "de"}">DE</button>
            <button type="button" data-lang="en" aria-pressed="${lang === "en"}">EN</button>
          </div>
        </div>
      </header>`;
    this.shadowRoot.querySelectorAll("[data-lang]").forEach(b =>
      b.addEventListener("click", () => setLang(b.dataset.lang)));
  }
}

const COFFEE = `<svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true" fill="none" stroke="currentColor"
  stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9h13v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z"/>
  <path d="M17 11h1.5a2.5 2.5 0 0 1 0 5H17"/><path d="M8 3v3M12 3v3"/></svg>`;

class TTFooter extends HTMLElement {
  static observedAttributes = ["compact"];

  attributeChangedCallback() {
    if (this.shadowRoot) this.render();
  }

  connectedCallback() {
    if (!this.shadowRoot) this.attachShadow({ mode: "open" });
    this.render();
    this._onLang = () => this.render();
    window.addEventListener("tt-lang", this._onLang);
  }

  disconnectedCallback() {
    window.removeEventListener("tt-lang", this._onLang);
  }

  render() {
    const lang = getLang();
    const links = FOOTER.map(l => `<a href="${l.href}">${l[lang]}</a>`).join("");
    const claim = lang === "de"
      ? "Kostenlos · ohne Anmeldung · ohne Tracking-Cookies · Open Source"
      : "Free · no sign-up · no tracking cookies · open source";
    this.shadowRoot.innerHTML = `
      <style>
        ${BASE_CSS}
        footer { border-top: 1px solid var(--tt-line, #e3e7eb); background: var(--tt-surface, #fff);
                 color: var(--tt-muted, #5f6873); font-size: 14px; }
        .row { display: flex; flex-wrap: wrap; align-items: center; gap: 12px 24px; padding: 22px 20px; }
        .claim { margin-right: auto; }
        nav { display: flex; flex-wrap: wrap; align-items: center; gap: 6px 18px; }
        nav a:hover { color: var(--tt-ink, #1a1f24); text-decoration: underline; }
        .coffee { display: inline-flex; align-items: center; gap: 6px; padding: 5px 12px; border-radius: 999px;
                  border: 1px solid var(--tt-line, #e3e7eb); color: var(--tt-ink, #1a1f24); font-weight: 500; }
        .coffee:hover { border-color: #e0b800; background: #fff6c2; color: #1a1f24; text-decoration: none; }
        :host([compact]) .row { padding: 8px 20px; gap: 6px 18px; font-size: 13px; }
        :host([compact]) .coffee { padding: 2px 10px; }
        @media (max-width: 560px) { :host([compact]) .claim { display: none; } :host([compact]) nav { margin-left: auto; } }
      </style>
      <footer>
        <div class="wrap row">
          <span class="claim">© ${new Date().getFullYear()} Marcel Kaufmann${this.hasAttribute("compact") ? "" : ` · ${claim}`}</span>
          <nav aria-label="${lang === "de" ? "Rechtliches" : "Legal"}">${links}
            <a class="coffee" href="${SUPPORT}" rel="noopener">${COFFEE}<span>Buy me a coffee</span></a></nav>
        </div>
      </footer>`;
  }
}

document.documentElement.lang = current;

customElements.define("tt-header", TTHeader);
customElements.define("tt-footer", TTFooter);

window.TTShell = { getLang, setLang, hasPreference };
