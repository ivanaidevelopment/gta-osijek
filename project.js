// Shared by the pages in this folder: what they all know about the project.
const REPOSITORY = "ivanaidevelopment/gta-osijek";
const OWNER = "ivanaidevelopment";
const KVARTS = {
  jug2: "Jug 2", retfala: "Retfala", sjenjak: "Sjenjak", "novi-grad": "Novi grad",
  "gornji-grad": "Gornji grad", tvrda: "Tvrđa", "donji-grad": "Donji grad", industrijska: "Industrijska četvrt",
};

// Reads public GitHub data. There is no key here, and there must never be one.
async function readGitHub(path, format = "json") {
  const answer = await fetch(`https://api.github.com/repos/${REPOSITORY}/${path}`, {
    headers: { Accept: `application/vnd.github.${format === "text" ? "raw" : "json"}` },
  });
  if (!answer.ok) throw new Error(answer.status);
  return answer[format]();
}

// Opens Claude with the project and a message that only has to be sent.
function claudeLink(message) {
  const query = new URLSearchParams({ prompt: message, repositories: REPOSITORY });
  return `https://claude.ai/code?${String(query).replaceAll("+", "%20")}`;
}

function addElement(parent, tag, text, className = "") {
  const element = document.createElement(tag);
  element.textContent = text;
  element.className = className;
  parent.append(element);
  return element;
}
