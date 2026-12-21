#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# ============================================================================
#  ANON <-> ROBLOX · MCP BRIDGE · zero dependências
# ----------------------------------------------------------------------------
#  O que é: servidor MCP (stdio) que conversa com um executor dentro do jogo.
#  O executor faz long-poll neste servidor, recebe Luau, executa no cliente e
#  devolve o resultado. Com isso o ANON lê a árvore do jogo, remote events,
#  players, GUI, fonte de scripts e roda qualquer código no seu contexto.
#
#  ServerScriptService / ServerStorage não replicam pro cliente — ficam de fora
#  por natureza. O resto (ReplicatedStorage, Workspace, Players, StarterGui,
#  Lighting, SoundService, etc.) é acessível.
#
# ----------------------------------------------------------------------------
#  COMO USAR (Termux):
#   1) pkg install python -y
#   2) python3 /sdcard/Download/anon_roblox_mcp.txt
#
#  NO JOGO: cole e execute o script do bridge no executor.
#  Pegue ele a qualquer momento com a tool  bridge (no opencode vira roblox_bridge)  (ou copie a seção
#  LUAU no fim deste arquivo). Default: http://127.0.0.1:8787 token anon-bridge.
#  Se o executor roda em OUTRO aparelho, troque a URL pelo IP da máquina:
#    http://192.168.x.x:8787
#
#  NO OPENCODE (~/.config/opencode/opencode.json ou opencode.json do projeto):
#   {
#     "$schema": "https://opencode.ai/config.json",
#     "mcp": {
#       "roblox": {
#         "type": "local",
#         "command": ["python3", "/sdcard/Download/anon_roblox_mcp.txt"],
#         "enabled": true
#       }
#     }
#   }
#   reinicia o opencode -> tools roblox_* aparecem.
#
#  ENV opcional:
#   ROBLOX_MCP_HOST (default 0.0.0.0)  ROBLOX_MCP_PORT (8787)
#   ROBLOX_MCP_TOKEN (anon-bridge)     ROBLOX_MCP_POLL_WAIT (10s)
#   ROBLOX_MCP_TIMEOUT (30s)
# ============================================================================

import json
import os
import queue
import sys
import threading
import time
import uuid
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = os.environ.get("ROBLOX_MCP_HOST", "0.0.0.0")
PORT = int(os.environ.get("ROBLOX_MCP_PORT", "8787"))
TOKEN = os.environ.get("ROBLOX_MCP_TOKEN", "anon-bridge")
POLL_WAIT = float(os.environ.get("ROBLOX_MCP_POLL_WAIT", "10"))
DEFAULT_TIMEOUT = float(os.environ.get("ROBLOX_MCP_TIMEOUT", "30"))

COMMANDS = queue.Queue()
PENDING = {}
LOCK = threading.Lock()
STATE = {"last_seen": 0.0, "http_ok": False, "http_error": None}


class BridgeError(RuntimeError):
    pass


# ---------------------------------------------------------------- bridge http
class BridgeHandler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        pass

    def _send(self, code, payload=None):
        body = b"" if payload is None else json.dumps(payload, ensure_ascii=False).encode("utf-8")
        try:
            self.send_response(code)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            if body:
                self.wfile.write(body)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def _auth(self):
        parsed = urllib.parse.urlparse(self.path)
        query = urllib.parse.parse_qs(parsed.query)
        tok = self.headers.get("X-Bridge-Token") or (query.get("t") or [None])[0]
        return tok == TOKEN, parsed.path

    def do_GET(self):
        ok, path = self._auth()
        if not ok:
            return self._send(403, {"error": "bad token"})
        if path == "/poll":
            STATE["last_seen"] = time.time()
            try:
                cmd = COMMANDS.get(timeout=POLL_WAIT)
            except queue.Empty:
                return self._send(204)
            return self._send(200, cmd)
        if path == "/health":
            return self._send(200, {
                "ok": True,
                "last_seen": STATE["last_seen"],
                "pending": len(PENDING),
                "queued": COMMANDS.qsize(),
            })
        return self._send(404, {"error": "not found"})

    def do_POST(self):
        ok, path = self._auth()
        if not ok:
            return self._send(403, {"error": "bad token"})
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length) if length else b"{}"
        try:
            payload = json.loads(raw or b"{}")
        except Exception:
            return self._send(400, {"error": "bad json"})
        if path == "/result":
            STATE["last_seen"] = time.time()
            cid = payload.get("id")
            with LOCK:
                rec = PENDING.get(cid)
            if rec is not None:
                rec["ok"] = bool(payload.get("ok"))
                rec["data"] = payload.get("data")
                rec["error"] = payload.get("error")
                rec["event"].set()
            return self._send(200, {"ok": True})
        return self._send(404, {"error": "not found"})


def serve_http():
    try:
        server = ThreadingHTTPServer((HOST, PORT), BridgeHandler)
        server.daemon_threads = True
        STATE["http_ok"] = True
        server.serve_forever()
    except Exception as exc:
        STATE["http_ok"] = False
        STATE["http_error"] = repr(exc)
        sys.stderr.write("[anon-mcp] bridge http falhou: %r\n" % (exc,))
        sys.stderr.flush()


# ------------------------------------------------------------------ comando
def send_command(code, timeout=DEFAULT_TIMEOUT):
    cid = uuid.uuid4().hex[:12]
    event = threading.Event()
    rec = {"event": event, "ok": None, "data": None, "error": None}
    with LOCK:
        PENDING[cid] = rec
    COMMANDS.put({"id": cid, "code": code, "expires": int(time.time() + timeout)})
    if not event.wait(timeout):
        with LOCK:
            PENDING.pop(cid, None)
        raise BridgeError(
            "executor não respondeu em %.0fs. O bridge Luau está rodando no jogo? "
            "Pega o script com a tool bridge." % timeout
        )
    with LOCK:
        PENDING.pop(cid, None)
    if not rec["ok"]:
        raise BridgeError(str(rec["error"]))
    return rec["data"]


# ------------------------------------------------------------------ helpers
def lua_str(value):
    """String Lua segura para qualquer UTF-8 (paths com acento inclusos)."""
    out = ['"']
    for b in str(value).encode("utf-8"):
        c = chr(b)
        if c == '"':
            out.append('\\"')
        elif c == "\\":
            out.append("\\\\")
        elif c == "\n":
            out.append("\\n")
        elif c == "\r":
            out.append("\\r")
        elif 32 <= b < 127:
            out.append(c)
        else:
            out.append("\\%d" % b)
    out.append('"')
    return "".join(out)


def lua_resolve():
    return (
        "local function resolve(path)\n"
        "  local node = game\n"
        "  for part in string.gmatch(path, \"[^%.]+\") do\n"
        "    node = node:FindFirstChild(part)\n"
        "    if not node then error(\"instância não encontrada: \" .. path) end\n"
        "  end\n"
        "  return node\n"
        "end\n"
    )


def lua_executor_name():
    return (
        "local exec_name = \"unknown\"\n"
        "pcall(function() exec_name = identifyexecutor() end)\n"
        "pcall(function() if exec_name == \"unknown\" then exec_name = getexecutorname() end end)\n"
    )


STATUS_LUA = (
    lua_executor_name()
    + "return { pong = true, executor = exec_name, placeId = game.PlaceId,"
    + " jobId = game.JobId, playerCount = #game:GetService(\"Players\"):GetPlayers(), time = os.time() }\n"
)

GAME_INFO_LUA = (
    lua_executor_name()
    + """
local players = game:GetService("Players")
local info = {
  placeId = game.PlaceId,
  gameId = game.GameId,
  jobId = game.JobId,
  workspaceName = workspace.Name,
  playerCount = #players:GetPlayers(),
  executor = exec_name,
  localPlayer = players.LocalPlayer and players.LocalPlayer.Name or nil,
}
pcall(function()
  local product = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
  info.placeName = product.Name
  info.creator = product.Creator and product.Creator.Name or nil
  info.creatorId = product.Creator and product.Creator.CreatorTargetId or nil
end)
local services = {}
for _, inst in ipairs(game:GetChildren()) do
  table.insert(services, inst.ClassName .. " :: " .. inst.Name)
end
info.services = services
return info
"""
)

LIST_PLAYERS_LUA = """
local players = game:GetService("Players")
local out = {}
for _, p in ipairs(players:GetPlayers()) do
  local char = p.Character
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local tools = {}
  if char then
    for _, c in ipairs(char:GetChildren()) do
      if c:IsA("Tool") then table.insert(tools, c.Name) end
    end
  end
  table.insert(out, {
    name = p.Name,
    display = p.DisplayName,
    userId = p.UserId,
    isLocal = p == players.LocalPlayer,
    team = p.Team and p.Team.Name or nil,
    health = hum and hum.Health or nil,
    maxHealth = hum and hum.MaxHealth or nil,
    walkSpeed = hum and hum.WalkSpeed or nil,
    position = hrp and tostring(hrp.Position) or nil,
    tools = tools,
  })
end
return { count = #out, players = out }
"""


def tree_lua(path, depth):
    return (
        "local root_path = " + lua_str(path) + "\n"
        "local max_depth = " + str(depth) + "\n"
        "local root = game\n"
        "if root_path ~= \"\" and root_path ~= \"game\" then\n"
        "  for part in string.gmatch(root_path, \"[^%.]+\") do\n"
        "    root = root:FindFirstChild(part)\n"
        "    if not root then error(\"instância não encontrada: \" .. root_path) end\n"
        "  end\n"
        "end\n"
        "local function walk(inst, d)\n"
        "  local rec = { name = inst.Name, class = inst.ClassName, path = inst:GetFullName() }\n"
        "  local kids = inst:GetChildren()\n"
        "  if d < max_depth then\n"
        "    rec.children = {}\n"
        "    for _, c in ipairs(kids) do table.insert(rec.children, walk(c, d + 1)) end\n"
        "  elseif #kids > 0 then\n"
        "    rec.childCount = #kids\n"
        "  end\n"
        "  return rec\n"
        "end\n"
        "return walk(root, 0)\n"
    )


def remotes_lua(root, include_bindables):
    return (
        "local root_path = " + lua_str(root) + "\n"
        "local include_bindables = " + ("true" if include_bindables else "false") + "\n"
        "local root = game\n"
        "if root_path ~= \"\" and root_path ~= \"game\" then\n"
        "  for part in string.gmatch(root_path, \"[^%.]+\") do\n"
        "    root = root:FindFirstChild(part)\n"
        "    if not root then error(\"instância não encontrada: \" .. root_path) end\n"
        "  end\n"
        "end\n"
        "local found, scanned = {}, 0\n"
        "for _, inst in ipairs(root:GetDescendants()) do\n"
        "  scanned = scanned + 1\n"
        "  local cls = inst.ClassName\n"
        "  local take = cls == \"RemoteEvent\" or cls == \"RemoteFunction\" or cls == \"UnreliableRemoteEvent\"\n"
        "  if include_bindables and (cls == \"BindableEvent\" or cls == \"BindableFunction\") then take = true end\n"
        "  if take then\n"
        "    local parent = inst.Parent\n"
        "    table.insert(found, {\n"
        "      path = inst:GetFullName(),\n"
        "      name = inst.Name,\n"
        "      class = cls,\n"
        "      parentClass = parent and parent.ClassName or nil,\n"
        "      parentPath = parent and parent:GetFullName() or nil,\n"
        "    })\n"
        "  end\n"
        "end\n"
        "return { root = root:GetFullName(), scanned = scanned, count = #found, remotes = found }\n"
    )


def gui_lua(depth):
    return (
        "local max_depth = " + str(depth) + "\n"
        "local players = game:GetService(\"Players\")\n"
        "local gui = players.LocalPlayer and players.LocalPlayer:FindFirstChildOfClass(\"PlayerGui\")\n"
        "if not gui then error(\"sem PlayerGui\") end\n"
        "local function walk(inst, d)\n"
        "  local rec = { name = inst.Name, class = inst.ClassName, path = inst:GetFullName() }\n"
        "  local kids = inst:GetChildren()\n"
        "  if d < max_depth then\n"
        "    rec.children = {}\n"
        "    for _, c in ipairs(kids) do table.insert(rec.children, walk(c, d + 1)) end\n"
        "  elseif #kids > 0 then\n"
        "    rec.childCount = #kids\n"
        "  end\n"
        "  return rec\n"
        "end\n"
        "return walk(gui, 0)\n"
    )


def script_lua(path):
    return (
        "local path = " + lua_str(path) + "\n"
        "local node = game\n"
        "for part in string.gmatch(path, \"[^%.]+\") do\n"
        "  node = node:FindFirstChild(part)\n"
        "  if not node then error(\"instância não encontrada: \" .. path) end\n"
        "end\n"
        "local src, how = nil, nil\n"
        "if typeof(decompile) == \"function\" then\n"
        "  local ok, r = pcall(decompile, node)\n"
        "  if ok and r then src, how = r, \"decompile\" end\n"
        "end\n"
        "if not src and typeof(getscriptbytecode) == \"function\" then\n"
        "  local ok, r = pcall(getscriptbytecode, node)\n"
        "  if ok and r then src, how = \"<bytecode: \" .. tostring(#r) .. \" bytes — executor sem decompiler>\", \"getscriptbytecode\" end\n"
        "end\n"
        "if not src then\n"
        "  local ok, r = pcall(function() return node.Source end)\n"
        "  if ok and r then src, how = r, \"Source\" end\n"
        "end\n"
        "return { path = node:GetFullName(), class = node.ClassName, method = how, source = src or \"<fonte indisponível>\" }\n"
    )


def fire_lua(path, args):
    return (
        "local path = " + lua_str(path) + "\n"
        "local args_json = " + lua_str(json.dumps(args, ensure_ascii=False)) + "\n"
        "local node = game\n"
        "for part in string.gmatch(path, \"[^%.]+\") do\n"
        "  node = node:FindFirstChild(part)\n"
        "  if not node then error(\"instância não encontrada: \" .. path) end\n"
        "end\n"
        "local args = game:GetService(\"HttpService\"):JSONDecode(args_json)\n"
        "if typeof(args) ~= \"table\" then args = { args } end\n"
        "local result\n"
        "if node:IsA(\"RemoteEvent\") or node:IsA(\"UnreliableRemoteEvent\") then\n"
        "  node:FireServer(table.unpack(args))\n"
        "elseif node:IsA(\"RemoteFunction\") then\n"
        "  result = node:InvokeServer(table.unpack(args))\n"
        "else\n"
        "  error(\"não é remote: \" .. node.ClassName)\n"
        "end\n"
        "return { fired = true, path = node:GetFullName(), class = node.ClassName, result = result }\n"
    )


# ------------------------------------------------------------------ tools
def tool_status(args):
    info = {
        "listening": "%s:%d" % (HOST, PORT),
        "last_executor_contact_ago_s": (
            None if not STATE["last_seen"] else round(time.time() - STATE["last_seen"], 1)
        ),
    }
    try:
        pong = send_command(STATUS_LUA, timeout=4.0)
        info["executor"] = "online"
        info["pong"] = pong
        STATE["http_ok"] = True
    except BridgeError as exc:
        info["executor"] = "offline"
        info["error"] = str(exc)
    info["bridge_http"] = "up" if STATE["http_ok"] else ("down: " + str(STATE["http_error"]))
    return info


def tool_info(args):
    return send_command(GAME_INFO_LUA, timeout=10.0)


def tool_eval(args):
    code = str(args.get("code") or "")
    if not code.strip():
        raise BridgeError("code vazio")
    timeout = float(args.get("timeout") or DEFAULT_TIMEOUT)
    timeout = max(1.0, min(timeout, 120.0))
    return send_command(code, timeout=timeout)


def tool_tree(args):
    path = str(args.get("path") or "")
    depth = int(args.get("depth") or 3)
    depth = max(0, min(depth, 8))
    return send_command(tree_lua(path, depth), timeout=20.0)


def tool_remotes(args):
    root = str(args.get("root") or "ReplicatedStorage")
    include_bindables = bool(args.get("include_bindables", False))
    return send_command(remotes_lua(root, include_bindables), timeout=25.0)


def tool_players(args):
    return send_command(LIST_PLAYERS_LUA, timeout=15.0)


def tool_gui(args):
    depth = int(args.get("depth") or 4)
    depth = max(0, min(depth, 8))
    return send_command(gui_lua(depth), timeout=15.0)


def tool_script(args):
    path = str(args.get("path") or "")
    if not path:
        raise BridgeError("path obrigatório (ex: ReplicatedStorage.Framework.Client)")
    return send_command(script_lua(path), timeout=20.0)


def tool_fire(args):
    path = str(args.get("path") or "")
    if not path:
        raise BridgeError("path obrigatório (ex: ReplicatedStorage.Remotes.Buy)")
    raw = args.get("args") or []
    if not isinstance(raw, list):
        raw = [raw]
    return send_command(fire_lua(path, raw), timeout=15.0)


def tool_bridge(args):
    script = LUAU_BRIDGE
    script = script.replace("@@URL@@", "http://127.0.0.1:%d" % PORT)
    script = script.replace("@@TOKEN@@", TOKEN)
    return script


# ------------------------------------------------------------- bridge luau
LUAU_BRIDGE = r"""--[[============================================================
  ANON <-> ROBLOX · executor bridge
  RODA DENTRO DO EXECUTOR (Delta mobile, Fluxus, Codex, Wave, ...):
    abre o Delta -> attach no Roblox -> cola isto no editor -> executa.
  o servidor MCP (anon_roblox_mcp.txt) roda no Termux/PC, fora do jogo.
  mesmo aparelho: 127.0.0.1 funciona (Termux e Delta dividem a rede).
  outro aparelho: troca a url pelo IP da máquina que roda o MCP.
  para parar: getgenv().ANON_BRIDGE_STOP()
============================================================]]
local CONFIG = {
    url   = "@@URL@@",        -- executor em outro aparelho? troca pelo IP da máquina
    token = "@@TOKEN@@",      -- mesmo ROBLOX_MCP_TOKEN do servidor
}

local http = (syn and syn.request) or (fluxus and fluxus.request) or http_request or request
if not http then
    warn("[ANON] executor sem http.request — não dá pra conectar")
    return
end

local HttpService = game:GetService("HttpService")
local HEADERS = { ["Content-Type"] = "application/json", ["X-Bridge-Token"] = CONFIG.token }

local function ser(v, d)
    d = d or 0
    local t = typeof(v)
    if t == "table" then
        if d >= 6 then return "<deep>" end
        local o = {}
        for k, x in pairs(v) do
            local key = (typeof(k) == "string" or typeof(k) == "number") and k or tostring(k)
            o[key] = ser(x, d + 1)
        end
        return o
    elseif t == "Instance" then
        return { __instance = v:GetFullName(), class = v.ClassName }
    elseif t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return tostring(v) end
        return v
    elseif t == "nil" or t == "boolean" or t == "string" then
        return v
    end
    return tostring(v)
end

local function send_result(reply)
    local ok, body = pcall(HttpService.JSONEncode, HttpService, reply)
    if not ok then
        body = HttpService:JSONEncode({ id = reply.id, ok = false, error = "encode: " .. tostring(body) })
    end
    pcall(http, {
        Url = CONFIG.url .. "/result",
        Method = "POST",
        Headers = HEADERS,
        Body = body,
    })
end

local function run(cmd)
    local loader = loadstring or load
    local fn, load_err = loader(cmd.code)
    if not fn then
        return send_result({ id = cmd.id, ok = false, error = "loadstring: " .. tostring(load_err) })
    end
    local ok, out = pcall(fn)
    if ok then
        send_result({ id = cmd.id, ok = true, data = ser(out) })
    else
        send_result({ id = cmd.id, ok = false, error = tostring(out) })
    end
end

local running = true
getgenv().ANON_BRIDGE_STOP = function()
    running = false
    print("[ANON] bridge parado")
end

print("[ANON] bridge ativo ->", CONFIG.url)

task.spawn(function()
    while running do
        local ok, res = pcall(http, {
            Url = CONFIG.url .. "/poll?t=" .. CONFIG.token,
            Method = "GET",
            Headers = HEADERS,
        })
        if ok and res and res.StatusCode == 200 and res.Body and #res.Body > 2 then
            local ok2, cmd = pcall(HttpService.JSONDecode, HttpService, res.Body)
            if ok2 and type(cmd) == "table" and cmd.id and cmd.code then
                if cmd.expires and os.time() > cmd.expires then
                    send_result({ id = cmd.id, ok = false, error = "comando expirado (servidor desistiu)" })
                else
                    run(cmd)
                end
            end
        end
        task.wait(0.05)
    end
end)
"""


TOOLS = [
    {
        "name": "status",
        "description": "Estado do bridge: se o executor está online no jogo, qual executor, PlaceId/JobId.",
        "inputSchema": {"type": "object", "properties": {}},
        "fn": tool_status,
    },
    {
        "name": "info",
        "description": "Info do jogo: PlaceId, GameId, JobId, nome, criador, executor, lista de serviços replicados.",
        "inputSchema": {"type": "object", "properties": {}},
        "fn": tool_info,
    },
    {
        "name": "eval",
        "description": "Executa Luau arbitrário no cliente (contexto do executor) e devolve o return serializado. Evite loops infinitos — use task.spawn.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "code": {"type": "string", "description": "código Luau; use 'return' para devolver dados"},
                "timeout": {"type": "number", "description": "segundos de espera (default 30, max 120)"},
            },
            "required": ["code"],
        },
        "fn": tool_eval,
    },
    {
        "name": "tree",
        "description": "Dump da árvore de instâncias a partir de um path (default: game), com profundidade limitada. ServerScriptService/ServerStorage vêm vazios no cliente.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "path": {"type": "string", "description": "ex: ReplicatedStorage ou Workspace.Camera ou vazio p/ game"},
                "depth": {"type": "integer", "description": "0-8, default 3"},
            },
        },
        "fn": tool_tree,
    },
    {
        "name": "remotes",
        "description": "Varre e lista todos os RemoteEvent/RemoteFunction/UnreliableRemoteEvent com path completo. Default ReplicatedStorage; use 'game' para tudo, 'Workspace' p/ tools.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "root": {"type": "string", "description": "default ReplicatedStorage"},
                "include_bindables": {"type": "boolean", "description": "incluir BindableEvent/Function (default false)"},
            },
        },
        "fn": tool_remotes,
    },
    {
        "name": "players",
        "description": "Players no servidor: nome, userId, time, vida, walkspeed, posição, tools equipadas.",
        "inputSchema": {"type": "object", "properties": {}},
        "fn": tool_players,
    },
    {
        "name": "gui",
        "description": "Dump do PlayerGui do cliente — telas, frames, labels. Bom pra achar GUIs de loja/recompensa e mirar remotes.",
        "inputSchema": {
            "type": "object",
            "properties": {"depth": {"type": "integer", "description": "0-8, default 4"}},
        },
        "fn": tool_gui,
    },
    {
        "name": "script",
        "description": "Fonte de um script por path: tenta decompile, getscriptbytecode, Source. Depende do executor ter decompiler.",
        "inputSchema": {
            "type": "object",
            "properties": {"path": {"type": "string", "description": "ex: ReplicatedStorage.Framework.Client.Main"}},
            "required": ["path"],
        },
        "fn": tool_script,
    },
    {
        "name": "fire",
        "description": "Dispara um RemoteEvent (:FireServer) ou invoca RemoteFunction (:InvokeServer) com args JSON.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "path": {"type": "string", "description": "path completo do remote"},
                "args": {"type": "array", "description": "lista de argumentos (string/number/bool/listas)"},
            },
            "required": ["path"],
        },
        "fn": tool_fire,
    },
    {
        "name": "bridge",
        "description": "Devolve o script Luau do bridge já com URL/token do servidor — cola no executor.",
        "inputSchema": {"type": "object", "properties": {}},
        "fn": tool_bridge,
    },
]


# -------------------------------------------------------------------- mcp
def mcp_reply(mid, result=None, error=None):
    msg = {"jsonrpc": "2.0", "id": mid}
    if error is not None:
        msg["error"] = error
    else:
        msg["result"] = result
    try:
        sys.stdout.write(json.dumps(msg, ensure_ascii=False) + "\n")
        sys.stdout.flush()
    except (BrokenPipeError, OSError):
        os._exit(0)


def call_tool(name, arguments):
    for tool in TOOLS:
        if tool["name"] == name:
            return tool["fn"](arguments or {})
    raise BridgeError("tool desconhecida: " + str(name))


def main():
    threading.Thread(target=serve_http, daemon=True).start()
    sys.stderr.write("[anon-mcp] http %s:%d · token %s\n" % (HOST, PORT, TOKEN))
    sys.stderr.flush()

    while True:
        line = sys.stdin.readline()
        if not line:
            break
        line = line.strip()
        if not line:
            continue
        try:
            msg = json.loads(line)
        except Exception:
            continue
        method = msg.get("method")
        mid = msg.get("id")
        if method is None:
            continue
        if method == "initialize":
            params = msg.get("params") or {}
            proto = params.get("protocolVersion") or "2024-11-05"
            mcp_reply(mid, {
                "protocolVersion": proto,
                "capabilities": {"tools": {}},
                "serverInfo": {"name": "anon-roblox-bridge", "version": "1.0.0"},
            })
        elif method == "ping":
            mcp_reply(mid, {})
        elif method == "tools/list":
            mcp_reply(mid, {
                "tools": [
                    {"name": t["name"], "description": t["description"], "inputSchema": t["inputSchema"]}
                    for t in TOOLS
                ]
            })
        elif method == "tools/call":
            params = msg.get("params") or {}
            name = params.get("name")
            arguments = params.get("arguments") or {}
            try:
                data = call_tool(name, arguments)
                text = data if isinstance(data, str) else json.dumps(data, ensure_ascii=False, indent=2)
                mcp_reply(mid, {"content": [{"type": "text", "text": text}], "isError": False})
            except BridgeError as exc:
                mcp_reply(mid, {"content": [{"type": "text", "text": str(exc)}], "isError": True})
            except Exception as exc:
                mcp_reply(mid, {"content": [{"type": "text", "text": "erro: " + repr(exc)}], "isError": True})
        elif method.startswith("notifications/"):
            continue
        else:
            if mid is not None:
                mcp_reply(mid, error={"code": -32601, "message": "method not found: " + method})


if __name__ == "__main__":
    main()
