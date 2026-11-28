#!/usr/bin/env bash
pgrep -x wf-recorder >/dev/null && echo '{"text":"REC","class":"on","tooltip":"Recording. Click to stop."}' || echo '{"text":""}'
