const REPOSITORY = "ivanaidevelopment/gta-osijek";
const SITE = "https://ivanaidevelopment.github.io/gta-osijek/";
const MAX_SHOWN = 15;
const WORDS = {
  hr: {
    back: "← Natrag u igru", title: "Zahtjevi", lead: "Promjene koje čekaju da ih Ivan odobri.",
    loading: "Učitavam…", none: "Nema novih zahtjeva.",
    failed: "GitHub trenutno ne odgovara. Pokušaj ponovno za sat vremena.",
    low: "🟢 Mali rizik", medium: "🟡 Pogledaj prije odobrenja", high: "🔴 Nemoj još odobriti", waiting: "⏳ Provjera traje",
    notPlayed: "Autor još nije potvrdio da je isprobao.", by: "Autor", play: "Igraj", approve: "Odobri na GitHubu",
  },
  en: {
    back: "← Back to the game", title: "Requests", lead: "Changes waiting for Ivan's approval.",
    loading: "Loading…", none: "There are no new requests.",
    failed: "GitHub is not answering right now. Try again in an hour.",
    low: "🟢 Low risk", medium: "🟡 Look before approving", high: "🔴 Don't approve yet", waiting: "⏳ Checks are running",
    notPlayed: "The author has not confirmed playing it yet.", by: "By", play: "Play", approve: "Approve on GitHub",
  },
};
let requests = null;
let failed = false;

async function get(path) {
  const answer = await fetch(`https://api.github.com/repos/${REPOSITORY}/${path}`);
  if (!answer.ok) throw new Error(answer.status);
  return answer.json();
}

async function readCard(number) {
  const comments = await get(`issues/${number}/comments?per_page=100`);
  const card = comments.find((c) => c.user.login === "github-actions[bot]" && c.body.startsWith("<!-- review-card"));
  const risk = card?.body.match(/risk:(low|medium|high)/)?.[1] ?? "waiting";
  const start = card?.body.match(/start:([a-z]+=[a-z0-9.-]+)/)?.[1];
  return { risk, start };
}

async function load() {
  try {
    const open = (await get(`pulls?state=open&per_page=${MAX_SHOWN}`)).filter((pull) => !pull.draft);
    requests = await Promise.all(open.map(async (pull) => ({
      number: pull.number, title: pull.title, author: pull.user.login,
      played: /- \[x\] I played this version/i.test(pull.body ?? ""), ...(await readCard(pull.number)),
    })));
  } catch {
    failed = true;
  }
  show();
}

function add(parent, tag, text, className = "") {
  const element = document.createElement(tag);
  element.textContent = text;
  element.className = className;
  parent.append(element);
  return element;
}

function show() {
  const words = WORDS[language];
  document.title = words.title;
  const list = document.getElementById("list");
  list.replaceChildren();
  document.getElementById("state").textContent = failed ? words.failed : !requests ? words.loading : requests.length ? "" : words.none;
  for (const request of requests ?? []) {
    const item = add(list, "li", "", "request");
    add(item, "h2", request.title);
    add(item, "p", `${words.by}: ${request.author}`, "quiet");
    add(item, "p", words[request.risk]);
    if (!request.played) add(item, "p", words.notPlayed, "quiet");
    const row = add(item, "div", "", "row");
    if (request.risk !== "waiting") {
      add(row, "a", words.play, "button main").href = `${SITE}pr-${request.number}/${request.start ? `?${request.start}` : ""}`;
    }
    add(row, "a", words.approve, "button").href = `https://github.com/${REPOSITORY}/pull/${request.number}`;
  }
}

setUpLanguage(WORDS, show);
load();
