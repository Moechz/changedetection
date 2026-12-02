#!/bin/sh
# ChangeDetection.io stop wrapper for the TOS package.
#
# Why this exists: upstream handles SIGTERM by persisting state, closing the
# queues and calling sys.exit(), but the Python process can remain alive in the
# Flask/Socket.IO main thread. Docker therefore waits its full grace period and
# then SIGKILLs the container, which the App Center review reports as
# "stop failed". This wrapper starts the image's own entrypoint (so
# EXTRA_PACKAGES still works), forwards SIGTERM, waits up to 15 s for a clean
# exit and then terminates the child. It exits 0 after a stop request, so the
# container stops cleanly; a real crash still propagates its exit code.
set -u

echo "changedetectiondocker: starting ChangeDetection.io" >&2
/docker-entrypoint.sh python ./changedetection.py -d /datastore &
child=$!

stop_child() {
    echo "changedetectiondocker: stop requested, asking the app to shut down" >&2
    kill -TERM "$child" 2>/dev/null || true

    waited=0
    while kill -0 "$child" 2>/dev/null && [ "$waited" -lt 15 ]; do
        sleep 1
        waited=$((waited + 1))
    done

    if kill -0 "$child" 2>/dev/null; then
        echo "changedetectiondocker: app still running after 15s, forcing stop" >&2
        kill -KILL "$child" 2>/dev/null || true
    fi

    wait "$child" 2>/dev/null || true
    exit 0
}

trap stop_child TERM INT

wait "$child"
exit $?
