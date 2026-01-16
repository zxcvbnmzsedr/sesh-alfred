 #!/usr/bin/env bash
set -euo pipefail

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

json_escape() {
  printf '%s' "$1" | tr '\n' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g; s/\t/\\t/g; s/\r/\\r/g'
}

emit_error() {
  local title="$1"
  local subtitle="$2"
  printf '{"items":[{"title":"%s","subtitle":"%s","valid":false}]}\n' \
    "$(json_escape "$title")" \
    "$(json_escape "$subtitle")"
}

query="$(trim "${1:-}")"
search_term="$query"

if ! command -v sesh >/dev/null 2>&1; then
  emit_error "sesh not found" "Install sesh and ensure it is in PATH."
  exit 0
fi

cmd=(sesh list --json)

if ! sesh_json="$("${cmd[@]}" 2>&1)"; then
  emit_error "sesh list failed" "$sesh_json"
  exit 0
fi

if [[ -z "$sesh_json" ]]; then
  emit_error "sesh list returned invalid JSON" "Run: sesh list --json to verify output."
  exit 0
fi

tmux_icon_path=""
if [[ -d "/Applications/Ghostty.app" ]]; then
  tmux_icon_path="/Applications/Ghostty.app"
elif [[ -d "/System/Applications/Utilities/Terminal.app" ]]; then
  tmux_icon_path="/System/Applications/Utilities/Terminal.app"
elif [[ -d "/Applications/Utilities/Terminal.app" ]]; then
  tmux_icon_path="/Applications/Utilities/Terminal.app"
fi

read -r -d '' jxa_script <<'JXA' || true
ObjC.import("Foundation")
ObjC.import("stdlib")

var rawSearch = $.getenv("SEARCH_TERM")
var searchTerm = rawSearch ? ObjC.unwrap(rawSearch) : ""
var query = searchTerm.toLowerCase()
var tmuxIconEnv = $.getenv("TMUX_ICON_PATH")
var tmuxIconPath = tmuxIconEnv ? ObjC.unwrap(tmuxIconEnv) : ""

var stdin = $.NSFileHandle.fileHandleWithStandardInput
var data = stdin.readDataToEndOfFile
var nsStr = $.NSString.alloc.initWithDataEncoding(data, $.NSUTF8StringEncoding)
var jsonStr = nsStr ? ObjC.unwrap(nsStr) : ""

var entries = JSON.parse(jsonStr || "[]")
if (!Array.isArray(entries)) {
  entries = []
}

var activeItems = []
var otherItems = []
for (var i = 0; i < entries.length; i++) {
  var entry = entries[i]
  var name = String(entry.Name || "").trim()
  var path = String(entry.Path || "").trim()
  var src = String(entry.Src || "").trim()
  var attached = entry.Attached || 0

  if (query) {
    var haystack = (name + " " + path).toLowerCase()
    if (haystack.indexOf(query) === -1) {
      continue
    }
  }

  var subtitleParts = []
  if (src) {
    subtitleParts.push(src)
  }
  if (path) {
    subtitleParts.push(path)
  }
  if (attached) {
    subtitleParts.push("attached")
  }

  var subtitle = subtitleParts.join(" ").trim()
  var arg = name
  if (src && src !== "tmux" && path) {
    arg = path
  }
  if (!arg) {
    continue
  }

  var item = {
    title: name || path || arg,
    subtitle: subtitle,
    arg: arg,
    uid: src + ":" + (name || path),
  }

  if (src === "tmux") {
    if (tmuxIconPath) {
      item.icon = { type: "fileicon", path: tmuxIconPath }
    }
  } else if (src === "zoxide" && path) {
    item.icon = { type: "fileicon", path: path }
  }

  if (src === "tmux" && attached >= 1) {
    activeItems.push(item)
  } else {
    otherItems.push(item)
  }
}

var items = []
if (activeItems.length > 0) {
  items = items.concat(activeItems)
}
if (otherItems.length > 0) {
  items = items.concat(otherItems)
}

console.log(JSON.stringify(items))
JXA

if ! items_json="$(printf '%s' "$sesh_json" | SEARCH_TERM="$search_term" TMUX_ICON_PATH="$tmux_icon_path" "/usr/bin/osascript" -l JavaScript -e "$jxa_script" 2>&1)"; then
  emit_error "sesh list returned invalid JSON" "Run: sesh list --json to verify output."
  exit 0
fi

items_json="$(trim "$items_json")"
if [[ -z "$items_json" || "$items_json" == "[]" ]]; then
  items_json='[{"title":"No sessions found","subtitle":"Try a different query.","valid":false}]'
fi

printf '{"items":%s}\n' "$items_json"
