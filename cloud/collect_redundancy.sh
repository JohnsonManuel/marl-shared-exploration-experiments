#!/usr/bin/env bash
# Progress of the redundancy campaign. Safe to run at any time.
set -u
LOGS="${PROJECT:-/root/marl-cluster}/logs/redundancy"
printf "%-32s %-22s %-12s %s\n" RUN STEPS REDUNDANCY STATE
for f in "$LOGS"/*.log; do
  [ -e "$f" ] || continue
  t=$(grep -a -oE "t_env: *[0-9]+ / [0-9]+" "$f" | tail -1 | tr -d ' ')
  r=$(grep -a -oE "sm_redundancy_ratio: *[0-9.]+" "$f" | tail -1 | grep -oE "[0-9.]+$")
  s=$(grep -aq "Finished after" "$f" && echo DONE || echo running)
  printf "%-32s %-22s %-12s %s\n" "$(basename "$f" .log)" "${t:-starting}" "${r:-"-"}" "$s"
done
echo
echo "alive: $(pgrep -cf 'main[.]py --config=qmix')  tracebacks: $(grep -alc Traceback "$LOGS"/*.log 2>/dev/null | wc -l)"
uptime | grep -oE "load average.*"; free -g | sed -n 2p
