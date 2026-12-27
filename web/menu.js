// Puts the AI and Requests buttons over the game. Loaded by export_presets.cfg.
addEventListener("DOMContentLoaded", () => {
  const croatian = /^(hr|bs|sr)/.test(navigator.language);
  const menu = document.createElement("div");
  menu.style.cssText = "position:fixed;top:8px;right:8px;z-index:10;display:flex;gap:6px";
  for (const [text, page, color] of [
    [croatian ? "Napravi" : "Make", "ai.html", "#ffd21a"],
    [croatian ? "Zahtjevi" : "Requests", "requests.html", "#f2f4f6"],
  ]) {
    const link = document.createElement("a");
    link.textContent = text;
    link.href = page;
    link.style.cssText = `background:${color};color:#14181d;font:600 14px system-ui,sans-serif;padding:9px 12px;border-radius:8px;text-decoration:none`;
    menu.append(link);
  }
  document.body.append(menu);
});
