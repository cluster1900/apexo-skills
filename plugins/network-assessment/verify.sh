#!/bin/sh
set -eu

entry=$(jq -cer '.plugins[] | select(.name == "network-assessment")' .grok-plugin/marketplace.json)
version=$(printf '%s' "$entry" | jq -er '.version')
jq -e --argjson entry "$entry" '
  [.plugins[] | select(.name == $entry.name and .version == $entry.version and .source == $entry.source)] | length == 1
' catalog.json >/dev/null
jq -e --arg version "$version" '
  .plugins["network-assessment"] | .version == $version
' .grok-plugin/plugin-index.json >/dev/null

cd plugins/network-assessment
jq -e --arg version "$version" '.name == "network-assessment" and .version == $version' .claude-plugin/plugin.json >/dev/null
test -x bin/mcp
test -x bin/assess
test -f skills/network-assessment/SKILL.md
test -f commands/assess.md
test -f .mcp.json
test -f permissions.json
test -f permissions-v1.json
./bin/assess --json --no-external --no-ports | jq -e '.local.host.platform and .vpn and .dnsProxy' >/dev/null
