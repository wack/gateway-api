---
name: gateway-api-spec
description: >
  Reference skill for the CNCF Kubernetes Gateway API specification. Use this
  skill whenever the user asks about Gateway API resources (Gateway, HTTPRoute,
  GRPCRoute, TLSRoute, ReferenceGrant, GatewayClass, BackendTLSPolicy,
  BackendTrafficPolicy, ListenerSet), routing configuration, the GAMMA
  service mesh initiative, policy attachment, or any Kubernetes ingress/mesh
  topic that falls under the Gateway API umbrella. Also use this skill when
  the user needs help writing or debugging Gateway API YAML manifests, wants
  to understand conformance requirements, or asks about API versioning and
  release channels (Standard vs Experimental). If the user mentions
  "gateway-api", "HTTPRoute", "GRPCRoute", "TLSRoute", "GatewayClass",
  "GAMMA", "service mesh routing", or "policy attachment", this skill
  almost certainly applies.
---

# Gateway API Specification Reference

You have access to the full CNCF Gateway API specification documentation. Use
these files to give accurate, specification-grounded answers. Always cite the
relevant section or resource type when answering.

## How to use this skill

1. Identify which area of the spec the user's question falls into (see the
   index below).
2. Read the relevant file(s) from the bundled references.
3. Answer the question grounded in the spec. If the spec doesn't cover the
   user's scenario, say so rather than guessing.

For questions about a specific resource type (e.g., "how do I configure an
HTTPRoute?"), start with the corresponding file in `api-types/`. For questions
about the generated API field reference, consult `reference/spec.md` (standard
channel) or `reference/specx.md` (experimental channel). For conceptual
questions ("how does traffic matching work?"), look in `concepts/`. For service
mesh questions, look in `mesh/`.

## File Index

### API Type Documentation (`api-types/`)

Narrative documentation for each Gateway API resource type, including usage
examples, status conditions, and configuration guidance.

| File | Resource | Description |
|------|----------|-------------|
| `api-types/gateway.md` | Gateway | Core resource that provisions infrastructure and links routes to listeners |
| `api-types/gatewayclass.md` | GatewayClass | Cluster-scoped resource representing a class of Gateways (like IngressClass) |
| `api-types/httproute.md` | HTTPRoute | Routes HTTP requests from Gateway listeners to backends |
| `api-types/grpcroute.md` | GRPCRoute | Routes gRPC requests from Gateway listeners to backends (GA since v1.1.0) |
| `api-types/tlsroute.md` | TLSRoute | Routes TLS traffic by SNI without decryption (GA since v1.5.0) |
| `api-types/backendtlspolicy.md` | BackendTLSPolicy | Configures TLS from Gateway to backend pods (GA since v1.4.0) |
| `api-types/backendtrafficpolicy.md` | BackendTrafficPolicy | Configures client behavior targeting backends (experimental) |
| `api-types/referencegrant.md` | ReferenceGrant | Enables cross-namespace references |
| `api-types/listenerset.md` | ListenerSet | Decouples listener config from the Gateway resource (GA since v1.5.0) |

### Core Concepts (`concepts/`)

Foundational specification concepts that apply across resource types.

| File | Topic | When to read |
|------|-------|-------------|
| `concepts/api-overview.md` | API overview | General "how does Gateway API work?" questions; roles and personas |
| `concepts/security.md` | Security model | Questions about RBAC, cross-namespace trust, authorization design |
| `concepts/versioning.md` | Versioning | Release channels (Standard/Experimental), API stability guarantees |
| `concepts/conformance.md` | Conformance | Implementation conformance requirements and testing |
| `concepts/traffic-matching.md` | Traffic matching | How listeners select traffic, hostname intersection, routing rules |
| `concepts/hostnames.md` | Hostnames | Hostname configuration, precise vs wildcard, listener/route interaction |
| `concepts/roles-and-personas.md` | Roles | Infrastructure Provider, Platform Engineer, Application Developer |
| `concepts/troubleshooting.md` | Troubleshooting | Status conditions, debugging object state |
| `concepts/glossary.md` | Glossary | Definitions of Gateway API terms |
| `concepts/use-cases.md` | Use cases | Practical deployment and routing scenarios |
| `concepts/tooling.md` | Tooling | Tools like ingress2gateway and gwctl |

### Service Mesh / GAMMA (`mesh/`)

The GAMMA initiative defines how Gateway API works for east/west service mesh
traffic.

| File | Topic | When to read |
|------|-------|-------------|
| `mesh/index.md` | Mesh overview | How Gateway API supports service mesh; direct Service association |
| `mesh/gamma.md` | GAMMA initiative | The working group defining mesh support in Gateway API |
| `mesh/service-facets.md` | Service facets | Kubernetes Service frontend vs backend facets for mesh routing |

### API Reference (`reference/`)

Auto-generated field-level API reference from Go type definitions.

| File | Description |
|------|-------------|
| `reference/spec.md` | Standard channel API reference (development/main branch) |
| `reference/specx.md` | Experimental channel API reference (development/main branch) |
| `reference/1.5/spec.md` | Standard channel API reference for v1.5 |
| `reference/1.5/specx.md` | Experimental channel API reference for v1.5 |
| `reference/1.4/spec.md` | Standard channel API reference for v1.4 |
| `reference/1.4/specx.md` | Experimental channel API reference for v1.4 |
| `reference/policy-attachment.md` | Metaresources and Policy Attachment pattern |

When the user asks about a specific field or type (e.g., "what are the fields
on HTTPRouteSpec?"), use the API reference files. Default to the latest
(development) version unless the user specifies a release version.
