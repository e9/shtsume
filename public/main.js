const logEl = document.getElementById("log");
const cmdEl = document.getElementById("cmd");

function logLine(prefix, line) {
  logEl.textContent += `${prefix} ${line}\n`;
  logEl.scrollTop = logEl.scrollHeight;
}

const worker = new Worker("./worker.js", { type: "classic" });

worker.onmessage = (e) => {
  const line = String(e.data || "");
  if (line.trim().length) {
    logLine("<", line.trimEnd());
  }
};

worker.onerror = (e) => {
  logLine("!", `worker error: ${e.message}`);
};

function send(cmd) {
  if (!cmd) return;
  logLine(">", cmd);
  worker.postMessage(cmd);
}

const bind = (id, cmd) => {
  const el = document.getElementById(id);
  el.addEventListener("click", () => send(cmd));
};

bind("btn-usi", "usi");
bind("btn-ready", "isready");
bind("btn-newgame", "usinewgame");
bind("btn-pos", "position startpos");
bind("btn-go", "go movetime 1000");
bind("btn-stop", "stop");

document.getElementById("btn-send").addEventListener("click", () => {
  send(cmdEl.value.trim());
  cmdEl.value = "";
});

cmdEl.addEventListener("keydown", (e) => {
  if (e.key === "Enter") {
    send(cmdEl.value.trim());
    cmdEl.value = "";
  }
});
