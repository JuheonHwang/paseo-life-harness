#!/usr/bin/env node
/**
 * 4개 허브(ah, hq, work-hub, personal-hub)의 신규 Paseo 채팅 로그 + Ah 논문 포착/하이라이트 메모 +
 * hq/inbox 미분류 메모를 수집해 아이디어 뱅크 수확용 다이제스트(JSON)를 출력한다.
 *
 * 사용법:
 *   node ~/hq/ideas/scripts/harvest-chats.mjs                  # 마지막 수확 이후 신규 항목 출력
 *   node ~/hq/ideas/scripts/harvest-chats.mjs --since 2026-12-17T00:00:00Z
 *   node ~/hq/ideas/scripts/harvest-chats.mjs --advance        # 수확 완료 후 _state.json 커서 갱신
 */
import { execFileSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const HOME = os.homedir();
const HQ_DIR = process.env.HQ_DIR ?? path.join(HOME, "hq");
const STATE_PATH = path.join(HQ_DIR, "ideas", "_state.json");
const INBOX_PATH = path.join(HQ_DIR, "inbox", "README.md");

const HUBS = [
  { name: "hq", dir: path.join(HOME, "hq") },
  { name: "work-hub", dir: path.join(HOME, "work-hub") },
  { name: "personal-hub", dir: path.join(HOME, "personal-hub") },
  { name: "ah", dir: path.join(HOME, "ah") },
];

const args = process.argv.slice(2);
const advance = args.includes("--advance");
const sinceIdx = args.indexOf("--since");
const sinceOverride = sinceIdx >= 0 ? args[sinceIdx + 1] : null;

function readState() {
  if (!fs.existsSync(STATE_PATH)) {
    return { lastHarvestAt: new Date(Date.now() - 24 * 3600 * 1000).toISOString(), processedAgentIds: {} };
  }
  try {
    return JSON.parse(fs.readFileSync(STATE_PATH, "utf8"));
  } catch {
    return { lastHarvestAt: new Date(Date.now() - 24 * 3600 * 1000).toISOString(), processedAgentIds: {} };
  }
}

function runCmd(bin, cmdArgs) {
  try {
    return execFileSync(bin, cmdArgs, {
      encoding: "utf8",
      timeout: 20_000,
      maxBuffer: 8 * 1024 * 1024,
      env: { ...process.env, PATH: `${HOME}/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin` },
    });
  } catch {
    return null;
  }
}

function matchHub(cwd) {
  if (!cwd || typeof cwd !== "string") return null;
  for (const h of HUBS) {
    if (cwd === h.dir || cwd.startsWith(h.dir + path.sep)) return h.name;
  }
  return null;
}

function collectPaseoChats(sinceIso) {
  const raw = runCmd("paseo", ["ls", "-a", "--json"]);
  if (!raw) return [];
  let agents;
  try {
    agents = JSON.parse(raw);
    if (!Array.isArray(agents)) agents = agents.agents ?? [];
  } catch {
    return [];
  }

  const results = [];
  for (const ag of agents) {
    const id = ag.id ?? ag.agentId;
    const title = ag.title ?? ag.name ?? "";
    const cwd = ag.cwd ?? ag.workingDirectory ?? "";
    if (!id) continue;
    // 자동 수확·일기·리뷰 스케줄 에이전트 자신은 자기-재귀 방지를 위해 제외
    if (/idea-bank|아이디어\s*뱅크|daily-journal|하루\s*일기|eod-wrapup|업무\s*마감|weekly-review|monthly-review|quarterly-review|yearly-review|daily-briefing/i.test(title)) continue;
    const hub = matchHub(cwd);
    if (!hub) continue;

    const updated = ag.updatedAt ?? ag.lastActivityAt ?? ag.createdAt ?? null;
    if (updated && sinceIso && new Date(updated).getTime() < new Date(sinceIso).getTime()) {
      continue;
    }

    const logRaw = runCmd("paseo", ["logs", id, "--filter", "text", "--since", sinceIso, "--json"]);
    if (!logRaw) continue;

    let entries = [];
    try {
      const parsed = JSON.parse(logRaw);
      entries = Array.isArray(parsed) ? parsed : (parsed.entries ?? parsed.items ?? parsed.logs ?? []);
    } catch {
      const text = logRaw.trim();
      if (text) entries = [{ text }];
    }

    const snippets = entries
      .map((e) => {
        if (typeof e === "string") return e;
        const role = e.role ?? e.kind ?? e.type ?? "";
        const txt = e.text ?? e.content ?? e.message ?? "";
        return typeof txt === "string" && txt.trim() ? `${role ? `[${role}] ` : ""}${txt.trim()}` : "";
      })
      .filter(Boolean)
      .slice(-40)
      .map((s) => (s.length > 600 ? s.slice(0, 600) + "…" : s));

    if (snippets.length > 0) {
      results.push({ hub, agentId: id, title, updatedAt: updated, snippets });
    }
  }
  return results;
}

function collectAhNotes(sinceIso) {
  const envFile = path.join(HOME, "ah", ".env.local");
  if (!fs.existsSync(envFile)) return { captures: [], highlights: [] };
  const dbLine = fs.readFileSync(envFile, "utf8").split("\n").find((l) => l.startsWith("DATABASE_URL="));
  if (!dbLine) return { captures: [], highlights: [] };
  const dbUrl = dbLine.slice("DATABASE_URL=".length).trim();
  const psql = "/opt/homebrew/opt/postgresql@17/bin/psql";
  if (!fs.existsSync(psql)) return { captures: [], highlights: [] };

  const safeSince = sinceIso.replace(/'/g, "");
  const capSql = `SELECT coalesce(json_agg(row_to_json(t)), '[]'::json) FROM (
    SELECT pc.captured_at, pc.topic, pc.why, p.title, p.id AS paper_id
    FROM paper_captures pc LEFT JOIN papers p ON p.id = pc.paper_id
    WHERE pc.undone_at IS NULL AND pc.captured_at >= '${safeSince}'::timestamp
    ORDER BY pc.captured_at DESC LIMIT 30
  ) t;`;

  const hlSql = `SELECT coalesce(json_agg(row_to_json(t)), '[]'::json) FROM (
    SELECT h.created_at, h.comment, h.selected_text, p.title, p.id AS paper_id
    FROM highlights h LEFT JOIN papers p ON p.id = h.paper_id
    WHERE h.created_at >= '${safeSince}'::timestamp AND coalesce(trim(h.comment), '') <> ''
    ORDER BY h.created_at DESC LIMIT 30
  ) t;`;

  const parseJson = (out) => {
    try { return JSON.parse((out ?? "").trim() || "[]"); } catch { return []; }
  };

  return {
    captures: parseJson(runCmd(psql, [dbUrl, "-Atc", capSql])),
    highlights: parseJson(runCmd(psql, [dbUrl, "-Atc", hlSql])),
  };
}

function collectInbox() {
  if (!fs.existsSync(INBOX_PATH)) return [];
  const raw = fs.readFileSync(INBOX_PATH, "utf8");
  const idx = raw.indexOf("## Unprocessed");
  if (idx < 0) return [];
  return raw
    .slice(idx)
    .split("\n")
    .filter((l) => /^\s*-\s+/.test(l) && !l.includes("*(여기에 날짜와 함께"))
    .map((l) => l.trim());
}

const state = readState();
const nowIso = new Date().toISOString();

if (advance) {
  state.lastHarvestAt = nowIso;
  fs.mkdirSync(path.dirname(STATE_PATH), { recursive: true });
  fs.writeFileSync(STATE_PATH, JSON.stringify(state, null, 2) + "\n", "utf8");
  console.log(JSON.stringify({ updated: true, lastHarvestAt: nowIso }));
  process.exit(0);
}

const sinceIso = sinceOverride ?? state.lastHarvestAt;
const payload = {
  since: sinceIso,
  now: nowIso,
  paseoChats: collectPaseoChats(sinceIso),
  ahNotes: collectAhNotes(sinceIso),
  inboxItems: collectInbox(),
};

console.log(JSON.stringify(payload, null, 2));
