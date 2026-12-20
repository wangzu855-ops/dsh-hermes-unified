#!/usr/bin/env python3
"""HTTP tool helpers for Hermes to call the local DSH task bridge."""

import argparse
import json
import os
import sys
import urllib.error
import urllib.request


BASE_URL = os.environ.get("DSH_BRIDGE_URL", "http://127.0.0.1:3080").rstrip("/")
TOKEN = os.environ.get("DSH_BRIDGE_TOKEN", "")


def request(method: str, path: str, payload=None):
    url = BASE_URL + path
    data = None
    headers = {
        "accept": "application/json",
        "x-hermes-token": TOKEN,
    }
    if payload is not None:
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        headers["content-type"] = "application/json"

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as response:
            raw = response.read().decode("utf-8")
            return response.status, json.loads(raw or "{}")
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8")
        try:
            body = json.loads(raw or "{}")
        except json.JSONDecodeError:
            body = {"error": raw}
        return exc.code, body


def dsh_go_run(prompt: str, task_id: str, cwd: str, preset: str, title: str):
    payload = {
        "id": task_id,
        "prompt": prompt,
        "cwd": cwd,
        "preset": preset,
        "title": title,
    }
    return request("POST", "/hermes/tasks", payload)


def dsh_go_status(task_id: str):
    return request("GET", "/hermes/tasks/" + urllib.request.quote(task_id, safe=""))


def dsh_go_result(task_id: str):
    safe_id = "".join(c if c.isalnum() or c in "._-" else "_" for c in task_id)
    return request("GET", "/hermes/results/" + urllib.request.quote(safe_id, safe=""))


def print_json(value):
    print(json.dumps(value, ensure_ascii=False, indent=2))


def main():
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="command", required=True)

    run = sub.add_parser("run")
    run.add_argument("--prompt", required=True)
    run.add_argument("--task-id", default="task_001")
    run.add_argument("--cwd", default="/root/workspace")
    run.add_argument("--preset", default="standard")
    run.add_argument("--title", default="")

    status = sub.add_parser("status")
    status.add_argument("--task-id", required=True)

    result = sub.add_parser("result")
    result.add_argument("--task-id", required=True)

    args = parser.parse_args()

    if args.command == "run":
        code, body = dsh_go_run(
            args.prompt,
            args.task_id,
            args.cwd,
            args.preset,
            args.title or "Hermes: " + args.task_id,
        )
    elif args.command == "status":
        code, body = dsh_go_status(args.task_id)
    else:
        code, body = dsh_go_result(args.task_id)

    print_json({"httpStatus": code, "body": body})
    sys.exit(0 if 200 <= code < 300 else 1)


if __name__ == "__main__":
    main()
