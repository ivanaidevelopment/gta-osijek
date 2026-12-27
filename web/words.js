// Shared by the pages in this folder: shows Croatian or English.
const saved = (() => { try { return localStorage.getItem("language"); } catch { return null; } })();
let language = saved || (/^(hr|bs|sr)/.test(navigator.language) ? "hr" : "en");

function showWords(words) {
  document.documentElement.lang = language;
  for (const element of document.querySelectorAll("[data-words]")) {
    element.textContent = words[language][element.dataset.words];
  }
}

function setUpLanguage(words, afterChange) {
  const button = document.getElementById("language");
  const show = () => {
    showWords(words);
    button.textContent = language === "hr" ? "English" : "Hrvatski";
    afterChange?.();
  };
  button.addEventListener("click", () => {
    language = language === "hr" ? "en" : "hr";
    try { localStorage.setItem("language", language); } catch { /* private browsing */ }
    show();
  });
  show();
}
