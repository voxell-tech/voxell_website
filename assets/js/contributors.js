// Live contributors. The page ships with a snapshot (data/contributors.typ),
// so the strip is there at once; this asks GitHub who has contributed to a
// public voxell-tech repository (forks and archived repos left out, like
// scripts/contributors.py) and swaps the avatars in if the list changed.
// Costs one request for the repos and one for each of them, so the answer
// is kept for a week, and nothing changes if GitHub says no (a visitor is
// allowed 60 requests an hour).

const ORG = "voxell-tech";
const KEY = "voxell-contributors";
const TTL = 7 * 24 * 60 * 60 * 1000;

function cached() {
  try {
    const { data, ts } = JSON.parse(localStorage.getItem(KEY));
    if (Date.now() - ts < TTL) return data;
  } catch {}
  return null;
}

async function get(path) {
  const response = await fetch(`https://api.github.com/${path}`);
  if (response.status === 204) return []; // an empty repo
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.json();
}

async function load() {
  const kept = cached();
  if (kept) return kept;
  const repos = (await get(`orgs/${ORG}/repos?per_page=100&type=public`)).filter(
    (r) => !r.fork && !r.archived,
  );
  const lists = await Promise.all(
    repos.map((r) => get(`repos/${ORG}/${r.name}/contributors?per_page=100`)),
  );
  const people = new Map();
  for (const c of lists.flat()) {
    if (c.type !== "User") continue; // bots
    const who = people.get(c.login) ?? { login: c.login, id: c.id, n: 0 };
    who.n += c.contributions;
    people.set(c.login, who);
  }
  const data = [...people.values()]
    .sort((a, b) => b.n - a.n || a.login.toLowerCase().localeCompare(b.login.toLowerCase()))
    .map(({ login, id }) => ({ login, id }));
  if (!data.length) throw new Error("no contributors");
  try {
    localStorage.setItem(KEY, JSON.stringify({ data, ts: Date.now() }));
  } catch {}
  return data;
}

function item({ login, id }) {
  const li = document.createElement("li");
  const a = document.createElement("a");
  a.href = `https://github.com/${login}`;
  a.target = "_blank";
  a.rel = "noopener noreferrer";
  a.title = login;
  a.setAttribute("aria-label", `${login} on GitHub`);
  const img = document.createElement("img");
  img.src = `https://avatars.githubusercontent.com/u/${id}?v=4&s=64`;
  img.alt = "";
  img.width = 28;
  img.height = 28;
  img.loading = "lazy";
  a.append(img);
  li.append(a);
  return li;
}

async function refresh() {
  const list = document.querySelector(".contributors-list");
  if (!list) return;
  let data;
  try {
    data = await load();
  } catch {
    return;
  }
  const shown = [...list.querySelectorAll("a")].map((a) => a.title).join();
  if (shown === data.map((c) => c.login).join()) return;
  list.replaceChildren(...data.map(item));
  document.querySelectorAll("[data-contributor-count]").forEach((el) => {
    el.textContent = data.length;
  });
}

refresh();
document.addEventListener("tola:navigate", refresh);
