# Gateway API Specification — Markdown Extraction

This is a fork of the [CNCF Gateway API](https://github.com/kubernetes-sigs/gateway-api) repository used to extract the specification documentation as Markdown.

## Generating Markdown Docs

```sh
make markdown-docs
```

This runs two steps:

1. **`make api-ref-docs`** — Uses `crd-ref-docs` to generate the API reference Markdown (`spec.md`, `specx.md`) from Go types in `apis/` and `apisx/`. Fetches source from three upstream branches: `release-1.4`, `release-1.5`, and `main`. Requires Go and a git remote pointing to upstream (`origin` by default; override with `REMOTE=upstream`).
2. **`hack/build-markdown-docs.sh`** — Copies spec-related Markdown from `site-src/` into `markdown-site/`, including:
   - `reference/` — Generated API reference (standard + experimental, versioned)
   - `api-types/` — API type documentation (Gateway, HTTPRoute, GRPCRoute, etc.)
   - `concepts/` — Core spec concepts (API overview, security, versioning, etc.)
   - `mesh/` — GAMMA initiative / service mesh specification

If the API reference files already exist from a previous run, you can skip regeneration and just assemble the output:

```sh
hack/build-markdown-docs.sh
```

## Output

The `markdown-site/` directory (gitignored) contains the assembled Markdown tree. It is also a self-contained Claude skill — `SKILL.md` (source in repo root) is copied into the output alongside the reference files.

## Using the Claude Skill

After running `make markdown-docs`, the `markdown-site/` directory is a ready-to-use Claude skill that gives Claude access to the full Gateway API specification. It can answer questions about Gateway API resources, versioning, GAMMA service mesh routing, and more — grounded in the actual spec rather than training data.

### Installing the skill

Copy or symlink `markdown-site/` into your Claude skills directory:

```sh
# Option 1: symlink (stays up to date when you regenerate)
ln -s "$(pwd)/markdown-site" ~/.claude/skills/gateway-api-spec

# Option 2: copy (standalone, portable)
cp -r markdown-site ~/.claude/skills/gateway-api-spec
```

### What it covers

| Directory | Content |
|-----------|---------|
| `reference/` | Auto-generated API field reference (standard + experimental, versioned for v1.4, v1.5, and development) |
| `api-types/` | Narrative docs for each resource: Gateway, HTTPRoute, GRPCRoute, TLSRoute, BackendTLSPolicy, BackendTrafficPolicy, ReferenceGrant, ListenerSet, GatewayClass |
| `concepts/` | Core spec concepts: API overview, security model, versioning, conformance, traffic matching, hostnames, roles |
| `mesh/` | GAMMA initiative and service mesh specification: mesh routing, service facets |

### When it triggers

The skill activates when you ask about Gateway API resources, YAML configuration, release channels (Standard vs Experimental), policy attachment, GAMMA/service mesh, or any topic covered by the Gateway API specification.
