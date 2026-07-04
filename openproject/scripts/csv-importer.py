#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import base64
import csv
import json
import os
import urllib.parse
import urllib.request
import urllib.error

from dotenv import load_dotenv


def normalize_base_url(url: str) -> str:
	return url.rstrip("/")


def getenv_required(name: str) -> str:
	value = os.environ.get(name)
	if not value:
		raise RuntimeError(f"Required environment variable is not set: {name}")
	return value


def auth_header(api_key: str) -> str:
	token = base64.b64encode(f"apikey:{api_key}".encode("utf-8")).decode("ascii")
	return f"Basic {token}"


def http_json(method: str, url: str, api_key: str, payload=None):
	headers = {
		"Accept": "application/hal+json, application/json",
		"Content-Type": "application/json",
		"Authorization": auth_header(api_key),
	}

	data = None
	if payload is not None:
		data = json.dumps(payload, ensure_ascii=False).encode("utf-8")

	req = urllib.request.Request(url, data=data, headers=headers, method=method)

	try:
		with urllib.request.urlopen(req) as resp:
			body = resp.read()
			if not body:
				return None
			return json.loads(body.decode("utf-8"))

	except urllib.error.HTTPError as e:
		body = e.read()

		print("\n--- HTTP ERROR ---")
		print(f"{method} {url}")
		print(f"Status: {e.code}")
		print("Body:")
		print(body.decode("utf-8", errors="replace"))
		print("--- END HTTP ERROR ---\n")

		raise


def get_project_types(base_url: str, project: str, api_key: str) -> dict:
	url = f"{base_url}/api/v3/projects/{urllib.parse.quote(project)}/types"
	data = http_json("GET", url, api_key)

	types = {}
	for t in data["_embedded"]["elements"]:
		name = t["name"].lower()
		href = t["_links"]["self"]["href"]
		types[name] = href

	return types


def create_work_package(base_url: str, project: str, api_key: str, payload: dict) -> dict:
	form_url = f"{base_url}/api/v3/projects/{urllib.parse.quote(project)}/work_packages/form"
	form = http_json("POST", form_url, api_key, payload)

	commit_href = form["_links"]["commit"]["href"]
	commit_url = commit_href if commit_href.startswith("http") else f"{base_url}{commit_href}"

	commit_payload = (
		(form.get("_embedded") or {}).get("payload")
		or form.get("payload")
		or payload
	)

	return http_json("POST", commit_url, api_key, commit_payload)


def main():
	load_dotenv()

	base_url = normalize_base_url(getenv_required("OPENPROJECT_BASE_URL"))
	api_key = getenv_required("OPENPROJECT_API_KEY")

	types_cache = {}

	with open("tasks.csv", encoding="utf-8-sig", newline="") as f:
		reader = csv.DictReader(f)

		expected_cols = ["project", "subject", "description", "type", "parent"]
		if reader.fieldnames != expected_cols:
			raise RuntimeError(f"CSV must contain exactly these columns: {expected_cols}")

		for line_no, row in enumerate(reader, start=2):
			project = (row["project"] or "").strip()
			subject = (row["subject"] or "").strip()
			description = (row["description"] or "").strip()
			type_name = (row["type"] or "").strip().lower()
			parent = (row["parent"] or "").strip()

			if not project or not subject or not type_name:
				print(f"[line {line_no}] SKIP: project, subject, or type is empty")
				continue

			if project not in types_cache:
				types_cache[project] = get_project_types(base_url, project, api_key)

			if type_name not in types_cache[project]:
				available = ", ".join(sorted(types_cache[project].keys()))
				raise RuntimeError(
					f"[line {line_no}] type '{type_name}' does not exist in project '{project}'. "
					f"Available types: {available}"
				)

			payload = {
				"subject": subject,
				"_links": {
					"type": {"href": types_cache[project][type_name]},
				},
			}

			if description:
				payload["description"] = {"raw": description}

			if parent:
				payload["_links"]["parent"] = {
					"href": f"/api/v3/work_packages/{parent}"
				}

			wp = create_work_package(base_url, project, api_key, payload)
			print(f"[line {line_no}] OK: project={project} id={wp['id']}")


if __name__ == "__main__":
	main()
