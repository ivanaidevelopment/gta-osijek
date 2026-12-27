const REPOSITORY = "ivanaidevelopment/gta-osijek";
const KVARTS = ["Jug 2", "Retfala", "Sjenjak", "Novi grad", "Gornji grad", "Tvrđa", "Donji grad", "Industrijska četvrt"];
const WORDS = {
  hr: {
    back: "← Natrag u igru",
    title: "Napravi nešto s AI-jem",
    lead: "Napiši svoju ideju, a AI napravi sve ostalo. Ne trebaš znati programirati.",
    firstTitle: "1. Samo prvi put",
    firstText: "Trebaš besplatan GitHub račun i pozivnicu od Ivana. Prihvati pozivnicu.",
    account: "Napravi račun",
    invite: "Prihvati pozivnicu",
    makeTitle: "2. Što želiš napraviti?",
    part: "Vrsta",
    mission: "Misija",
    character: "Lik",
    place: "Mjesto u kvartu",
    fix: "Popravi nešto",
    kvart: "Kvart",
    idea: "Tvoja ideja",
    hint: "Npr. dostavi vrući burek prije nego što se ohladi",
    open: "Otvori Claude",
    openNote: "Poruka je već napisana, samo je pošalji. Prvi put Claude traži da se prijaviš i povežeš GitHub. Potreban je plaćeni Claude plan.",
    otherTitle: "Koristiš drugi AI?",
    otherText: "Kopiraj upute i zalijepi ih u AI koji može raditi s GitHub projektima.",
    copy: "Kopiraj upute",
    copied: "Kopirano",
    failed: "Kopiranje nije uspjelo",
  },
  en: {
    back: "← Back to the game",
    title: "Make something with AI",
    lead: "Write your idea and the AI does the rest. You don't need to know how to code.",
    firstTitle: "1. Only the first time",
    firstText: "You need a free GitHub account and an invite from Ivan. Accept the invite.",
    account: "Create an account",
    invite: "Accept the invite",
    makeTitle: "2. What do you want to make?",
    part: "Type",
    mission: "Mission",
    character: "Character",
    place: "Place in a kvart",
    fix: "Fix something",
    kvart: "Kvart",
    idea: "Your idea",
    hint: "For example: deliver hot burek before it gets cold",
    open: "Open Claude",
    openNote: "The message is already written, just send it. The first time, Claude asks you to sign in and connect GitHub. You need a paid Claude plan.",
    otherTitle: "Using another AI?",
    otherText: "Copy the instructions and paste them into an AI that can work with GitHub projects.",
    copy: "Copy instructions",
    copied: "Copied",
    failed: "Copying did not work",
  },
};
const START = {
  hr: { mission: "Napravi novu misiju", character: "Napravi novog lika", place: "Napravi novo mjesto", fix: "Popravi nešto", where: "Kvart", idea: "Ideja" },
  en: { mission: "Make a new mission", character: "Make a new character", place: "Make a new place", fix: "Fix something", where: "Kvart", idea: "Idea" },
};

const part = document.getElementById("part");
const kvart = document.getElementById("kvart");
const idea = document.getElementById("idea");
const copy = document.getElementById("copy");
for (const name of KVARTS) kvart.add(new Option(name, name));

function message() {
  const start = START[language];
  const lines = [`${start[part.value]}. ${start.where}: ${kvart.value}.`];
  if (idea.value.trim()) lines.push(`${start.idea}: ${idea.value.trim()}`);
  return lines.join("\n");
}

function update() {
  const query = new URLSearchParams({ prompt: message(), repositories: REPOSITORY });
  document.getElementById("claude").href = `https://claude.ai/code?${String(query).replaceAll("+", "%20")}`;
}

for (const field of [part, kvart, idea]) field.addEventListener("input", update);
copy.addEventListener("click", async () => {
  const text = `Work in the GitHub project https://github.com/${REPOSITORY}. Read AGENTS.md there first and follow it.\n\n${message()}`;
  try {
    await navigator.clipboard.writeText(text);
    copy.textContent = WORDS[language].copied;
  } catch {
    copy.textContent = WORDS[language].failed;
  }
});
setUpLanguage(WORDS, () => { document.title = WORDS[language].title; idea.placeholder = WORDS[language].hint; update(); });
