#!/usr/bin/env bash
# Starts the MoQ relay, bevy_city, and the moq_city web viewer together.
# Ctrl-C (or any one of them exiting) shuts down all three.
set -euo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
cd "$dir"

port=$("$dir/port.sh" 4443)
if [ "$port" != "4443" ]; then
    echo ">>> Port 4443 is busy, using $port instead" >&2
fi
base="http://localhost:$port"
relay_url="$base/anon"

pids=()
cleanup() {
    trap - EXIT INT TERM
    echo ">>> Shutting down" >&2
    for pid in "${pids[@]}"; do
        kill "$pid" 2>/dev/null || true
    done
    wait 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# 1. Relay
moq-relay --listen "[::]:$port" --web-http-listen "[::]:$port" localhost.toml &
pids+=($!)

echo ">>> Waiting for relay on $base ..." >&2
for _ in $(seq 1 50); do
    if curl -fs "$base/certificate.sha256" >/dev/null 2>&1; then
        break
    fi
    sleep 0.2
done

# 2. Web viewer
(cd "$dir/moq_city" && BUN_PUBLIC_RELAY_URL="$relay_url" bun run dev) &
pids+=($!)

# 3. bevy_city
cargo run --release --features="bevy/trace_tracy" -- \
    --relay "$relay_url" --seeds 67 --seeds 42 --no-cpu-culling &
pids+=($!)

# Exit (and tear everything down) as soon as any one process exits.
wait -n
