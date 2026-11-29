#!/usr/bin/env python3
"""Generate local demo responses from the reviewed OpenAPI examples."""

import json
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SPEC = ROOT / "api/openapi.yaml"
OUTPUT = ROOT / "mobile/assets/demo_api_fixtures.json"


def sample(schema, components, depth=0):
    if depth > 12:
        return None
    if "example" in schema:
        return schema["example"]
    if "default" in schema:
        return schema["default"]
    if "$ref" in schema:
        name = schema["$ref"].split("/")[-1]
        return sample(components.get(name, {}), components, depth + 1)
    if "allOf" in schema:
        merged = {}
        for part in schema["allOf"]:
            value = sample(part, components, depth + 1)
            if isinstance(value, dict):
                merged.update(value)
        return merged
    if "oneOf" in schema or "anyOf" in schema:
        return sample((schema.get("oneOf") or schema["anyOf"])[0], components, depth + 1)
    kind = schema.get("type")
    if kind == "object" or "properties" in schema:
        return {
            key: sample(value, components, depth + 1)
            for key, value in schema.get("properties", {}).items()
        }
    if kind == "array":
        return []
    if "enum" in schema:
        return schema["enum"][0]
    if kind == "boolean":
        return False
    if kind == "integer" or kind == "number":
        return schema.get("minimum", 0)
    if kind == "string":
        if schema.get("format") == "date":
            return "2026-11-27"
        if schema.get("format") == "date-time":
            return "2026-11-27T09:00:00Z"
        if schema.get("format") == "uuid":
            return "01928f6e-0000-7000-8000-000000000001"
        return "Illustrative demo"
    return None


def resolve(item, spec):
    """The object a local `$ref` points to, or [item] itself."""
    ref = item.get("$ref") if isinstance(item, dict) else None
    if not ref:
        return item
    target = spec
    for part in ref.removeprefix("#/").split("/"):
        target = target[part]
    return resolve(target, spec)


def main():
    spec = yaml.safe_load(SPEC.read_text())
    components = spec.get("components", {}).get("schemas", {})
    fixtures = {}
    for path, methods in spec["paths"].items():
        for method, operation in methods.items():
            if method not in {"get", "post", "put", "patch", "delete"}:
                continue
            responses = operation.get("responses", {})
            success = next(
                (responses[code] for code in ("200", "201", "202", "204") if code in responses),
                None,
            )
            if success is None:
                continue
            success = resolve(success, spec)
            content = success.get("content", {}).get("application/json", {})
            # An example may be shared: `$ref: '#/components/examples/...'`.
            examples = {
                name: resolve(item, spec).get("value", {})
                for name, item in content.get("examples", {}).items()
            }
            if not examples and content.get("schema"):
                examples["default"] = sample(content["schema"], components)
            fixtures[f"{method.upper()} {path}"] = {
                "status": int(next(code for code in ("200", "201", "202", "204") if code in responses)),
                "examples": examples,
            }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(fixtures, ensure_ascii=False, separators=(",", ":")) + "\n")
    print(f"Wrote {len(fixtures)} operations to {OUTPUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
