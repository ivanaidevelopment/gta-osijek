const WORDS = {
  hr: {
    back: "← Zahtjevi", title: "Tko radi na igri",
    lead: "Uloga vrijedi za jedan kvart: ta osoba smije odobravati njegove misije i mjesta. Uloge daje samo Ivan.",
    loading: "Učitavam…", failed: "GitHub trenutno ne odgovara. Pokušaj ponovno za sat vremena.",
    owner: "Vlasnik, odobrava sve", reviewer: "Odobrava", none: "Bez uloge", added: "Dodano u igru", waiting: "Čeka", last: "Zadnja promjena",
    manage: "Promijeni ulogu (samo Ivan)", kvart: "Kvart", give: "Daj ulogu", take: "Oduzmi ulogu", access: "Pristup na GitHubu",
    giveText: "Daj ulogu", takeText: "Oduzmi ulogu",
  },
  en: {
    back: "← Requests", title: "Who makes the game",
    lead: "A role is for one kvart: that person may approve its missions and places. Only Ivan gives roles.",
    loading: "Loading…", failed: "GitHub is not answering right now. Try again in an hour.",
    owner: "Owner, approves everything", reviewer: "Approves", none: "No role", added: "Added to the game", waiting: "Waiting", last: "Last change",
    manage: "Change role (Ivan only)", kvart: "Kvart", give: "Give role", take: "Take role away", access: "Access on GitHub",
    giveText: "Give a role", takeText: "Take a role away",
  },
};
let people = null;
let failed = false;

function person(found, login) {
  if (!found.has(login)) found.set(login, { login, added: 0, waiting: 0, last: "", kvarts: new Set() });
  return found.get(login);
}

function countChanges(found, pulls) {
  for (const pull of pulls) {
    if (!pull.user || pull.user.type === "Bot") continue;
    const author = person(found, pull.user.login);
    if (pull.merged_at) author.added += 1;
    if (pull.state === "open") author.waiting += 1;
    if (pull.updated_at > author.last) author.last = pull.updated_at;
  }
}

// GitHub itself follows this file, so the screen always shows the real roles.
function readRoles(found, codeOwners) {
  for (const line of codeOwners.split("\n")) {
    const match = line.match(/^\/(?:missions|places)\/([a-z0-9-]+)\/\s+(.+)$/);
    for (const [, login] of match?.[2].matchAll(/@([\w-]+)/g) ?? []) {
      if (login !== OWNER) person(found, login).kvarts.add(match[1]);
    }
  }
}

async function load() {
  try {
    const [pulls, codeOwners] = await Promise.all([
      readGitHub("pulls?state=all&per_page=100"), readGitHub("contents/.github/CODEOWNERS", "text"),
    ]);
    const found = new Map();
    person(found, OWNER);
    countChanges(found, pulls);
    readRoles(found, codeOwners);
    people = [...found.values()].sort((a, b) => (b.login === OWNER) - (a.login === OWNER) || b.last.localeCompare(a.last));
  } catch {
    failed = true;
  }
  show();
}

function roleText(someone, words) {
  if (someone.login === OWNER) return `⭐ ${words.owner}`;
  const names = [...someone.kvarts].map((id) => KVARTS[id] ?? id);
  return names.length ? `✅ ${words.reviewer}: ${names.join(", ")}` : words.none;
}

function addRoleChoice(item, someone, words) {
  const details = addElement(item, "details", "");
  addElement(details, "summary", words.manage);
  const label = addElement(details, "label", words.kvart);
  const kvart = addElement(label, "select", "");
  for (const [id, name] of Object.entries(KVARTS)) kvart.add(new Option(name, id));
  const row = addElement(details, "div", "", "row");
  const give = addElement(row, "a", words.give, "button main");
  const take = addElement(row, "a", words.take, "button");
  addElement(row, "a", words.access, "button").href = `https://github.com/${REPOSITORY}/settings/access`;
  const update = () => {
    const role = `@${someone.login}, ${words.kvart}: ${KVARTS[kvart.value]}`;
    give.href = claudeLink(`${words.giveText}: ${role}`);
    take.href = claudeLink(`${words.takeText}: ${role}`);
    take.hidden = !someone.kvarts.has(kvart.value);
  };
  kvart.addEventListener("change", update);
  update();
}

function show() {
  const words = WORDS[language];
  document.title = words.title;
  const list = document.getElementById("list");
  list.replaceChildren();
  document.getElementById("state").textContent = failed ? words.failed : people ? "" : words.loading;
  for (const someone of people ?? []) {
    const item = addElement(list, "li", "", "request");
    const name = addElement(addElement(item, "h2", ""), "a", someone.login);
    name.href = `https://github.com/${someone.login}`;
    addElement(item, "p", roleText(someone, words));
    addElement(item, "p", `${words.added}: ${someone.added} · ${words.waiting}: ${someone.waiting}`, "quiet");
    if (someone.last) addElement(item, "p", `${words.last}: ${new Date(someone.last).toLocaleDateString(language)}`, "quiet");
    if (someone.login !== OWNER) addRoleChoice(item, someone, words);
  }
}

setUpLanguage(WORDS, show);
load();
