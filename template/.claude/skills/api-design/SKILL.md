---
name: api-design
description: Conventions for designing CLI commands, library functions, and HTTP/REST endpoints, covering naming, inputs, errors, and versioning. Use when adding or changing a public interface. Not for internal helpers.
---
# API design
General
- Design from the caller's side: write the usage example or test first.
- Keep the surface small, with one way to do each thing. Defaults are safe; options are explicit.
- Validate inputs at the boundary. Return or throw structured errors.
CLI
- `tool <verb> [args] [--flags]`, `--help` on every command, `--json` for machine output.
- stdout carries data, stderr carries messages. Exit codes: 0 ok, 1 runtime error, 2 usage error.
- With no file argument (or with `-`), read stdin.
Library
- Prefer pure functions with no hidden I/O, and don't mutate inputs.
- Throw Error subclasses that carry a stable `code` field.
HTTP/REST
- Plural nouns: `GET /items`, `GET /items/:id`, `POST /items`, `PATCH /items/:id`, `DELETE /items/:id`.
- Status codes: 200/201/204 success; 400 validation; 401/403 auth; 404; 409 conflict. Never a 5xx for a client error.
- Error body: `{ "error": { "code": "string", "message": "human text", "details": {} } }`
- Pagination: `?limit=&cursor=`, responding with `{ "data": [], "next_cursor": null }`.
- Version in the path (`/v1`) only on breaking changes. Additive changes don't bump it.
Record non-obvious interface choices as an ADR in decisions.md.
