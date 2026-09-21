#!/usr/bin/env python3
"""Delete pushgateway metric groups once Prometheus has confirmed scraping them.

Pushgateway never expires pushed metrics on its own, and deliberately so: its
own maintainers reject TTL/expiry as an anti-pattern (see the "About the job
and instance labels" section of its README). The only sanctioned way to clear
a group is a manual DELETE, expected to come from whoever knows the data has
already been collected.

The pushing client can't know that: it has no visibility into whether
Prometheus has scraped pushgateway since the push. Only Prometheus knows that.
So this asks Prometheus directly, instead of guessing from age:

Every group Pushgateway holds carries an automatic
`push_time_seconds{job=...,instance=...}` gauge. If Prometheus's own stored
copy of that same series is already >= what Pushgateway is exposing right
now, Prometheus has already scraped (and persisted) this exact push — the
group is safe to delete. If Prometheus hasn't caught up yet (or is down),
nothing gets deleted; there's no age-based fallback, by design: it would
reintroduce the same guessing this is meant to avoid.
"""
import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request

PUSHGATEWAY_URL = os.environ.get("PUSHGATEWAY_URL", "http://pushgateway:9091")
PROMETHEUS_URL = os.environ.get("PROMETHEUS_URL", "http://prometheus:9090")

# Tolerance for float round-tripping push_time_seconds through text exposition
# and Prometheus's own float64 sample storage. Not a staleness allowance.
EPSILON = 1e-3

LINE_RE = re.compile(r'^push_time_seconds\{(?P<labels>[^}]*)\}\s+(?P<ts>[0-9.eE+-]+)')
LABEL_RE = re.compile(r'(\w+)="((?:[^"\\]|\\.)*)"')


def fetch_pushgateway_groups():
    """{(job, instance): push_time_seconds} currently held by Pushgateway."""
    with urllib.request.urlopen(f"{PUSHGATEWAY_URL}/metrics", timeout=10) as resp:
        body = resp.read().decode("utf-8")

    groups = {}
    for line in body.splitlines():
        m = LINE_RE.match(line)
        if not m:
            continue
        labels = dict(LABEL_RE.findall(m.group("labels")))
        job = labels.get("job")
        if not job:
            continue
        groups[(job, labels.get("instance", ""))] = float(m.group("ts"))
    return groups


def fetch_prometheus_seen():
    """{(job, instance): push_time_seconds} as last scraped into Prometheus."""
    url = f"{PROMETHEUS_URL}/api/v1/query?" + urllib.parse.urlencode(
        {"query": "push_time_seconds"}
    )
    with urllib.request.urlopen(url, timeout=10) as resp:
        payload = json.load(resp)

    if payload.get("status") != "success":
        raise RuntimeError(f"prometheus query failed: {payload}")

    seen = {}
    for result in payload["data"]["result"]:
        metric = result["metric"]
        job = metric.get("job")
        if not job:
            continue
        # result["value"] is [timestamp, "value_as_string"]
        seen[(job, metric.get("instance", ""))] = float(result["value"][1])
    return seen


def delete_group(job, instance):
    path = f"/metrics/job/{urllib.parse.quote(job, safe='')}"
    if instance:
        path += f"/instance/{urllib.parse.quote(instance, safe='')}"
    req = urllib.request.Request(f"{PUSHGATEWAY_URL}{path}", method="DELETE")
    with urllib.request.urlopen(req, timeout=10) as resp:
        return resp.status


def main():
    groups = fetch_pushgateway_groups()
    if not groups:
        print("done: nothing pushed", flush=True)
        return

    try:
        seen = fetch_prometheus_seen()
    except (urllib.error.URLError, RuntimeError, KeyError, ValueError) as exc:
        # Can't confirm anything right now -> delete nothing. Fail closed.
        print(f"skip: could not query prometheus: {exc}", file=sys.stderr, flush=True)
        return

    deleted = 0
    pending = 0
    failed = 0

    for (job, instance), pushed_at in groups.items():
        confirmed_at = seen.get((job, instance))
        if confirmed_at is None or confirmed_at < pushed_at - EPSILON:
            pending += 1
            continue

        try:
            delete_group(job, instance)
            deleted += 1
            print(f"deleted confirmed-scraped group job={job!r} instance={instance!r}", flush=True)
        except urllib.error.URLError as exc:
            failed += 1
            print(f"failed to delete job={job!r} instance={instance!r}: {exc}", file=sys.stderr, flush=True)

    print(f"done: {deleted} deleted, {pending} pending confirmation, {failed} failed", flush=True)


if __name__ == "__main__":
    main()
