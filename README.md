# AImpact Platform

**Version-controlled workflow orchestration, CI/CD pipeline, and infrastructure management for BC Consulting.**

This repository serves as the single source of truth for the AImpact Platform — the automation backbone that powers BC Consulting's AI-driven operations. Every workflow, every deployment configuration, and every pipeline definition lives here, versioned and auditable.

---

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Repository Structure](#repository-structure)
- [Workflow Inventory](#workflow-inventory)
- [Getting Started](#getting-started)
- [CI/CD Pipeline](#cicd-pipeline)
- [Deployment](#deployment)
- [API Endpoints](#api-endpoints)
- [Contributing](#contributing)

---

## Architecture Overview

The AImpact Platform is built on a modular architecture that separates workflow logic from infrastructure concerns.

```
                    +---------------------+
                    |   GitLab CI/CD      |
                    |   (This Repo)       |
                    +----------+----------+
                               |
              lint / test / deploy stages
                               |
                    +----------v----------+
                    |   n8n Backend       |
                    |   (Railway / Self)  |
                    +----------+----------+
                               |
          +--------------------+--------------------+
          |                    |                    |
   +------v------+    +-------v------+    +--------v-------+
   | MCP Servers  |    | AI Agents    |    | Integrations   |
   | (ClickUp,    |    | (Research,   |    | (HubSpot,      |
   |  Gmail,      |    |  Engineering,|    |  Wix, Clay,    |
   |  HubSpot,    |    |  Content)    |    |  Fireflies)    |
   |  Fireflies)  |    +--------------+    +----------------+
   +--------------+
```

**Core Components:**

| Component | Technology | Purpose |
|---|---|---|
| Workflow Engine | n8n (Railway-hosted) | Orchestrates all automation workflows |
| Version Control | GitLab (this repo) | Source of truth for workflow definitions |
| CI/CD | GitLab CI/CD | Linting, testing, and deployment pipeline |
| Error Logging | Dedicated webhook | Systematic error capture for all active workflows |
| Infrastructure | Docker Compose | Self-hosted deployment configuration |

**Current Deployment:** The n8n instance runs on Railway at `https://n8n-aimpact.up.railway.app`. Infrastructure configs in this repo support future migration to self-hosted Docker deployment.

---

## Repository Structure

```
aimpact-platform/
  .gitlab-ci.yml          # CI/CD pipeline definition
  README.md               # This file
  workflows/              # Exported n8n workflow JSON files (140 workflows)
    manifest.json          # Workflow inventory with metadata
    *.json                 # Individual workflow definitions
  docs/                   # Project documentation
    architecture.md        # Detailed architecture documentation
    workflow-guide.md      # Guide to managing workflows via Git
  infrastructure/         # Deployment and infrastructure configs
    docker-compose.yml     # n8n self-hosted deployment
    .env.example           # Environment variable template
    deploy.sh              # Deployment helper script
```

---

## Workflow Inventory

The platform manages **140 workflows** across the following categories. **30 workflows are currently active** in production.

| Category | Count | Description |
|---|---|---|
| AI Agents | 27 | Autonomous agents for engineering, research, and orchestration |
| MCP Servers | 14 | Model Context Protocol integrations (ClickUp, Gmail, HubSpot, Fireflies, Google Suite) |
| Content and SEO | 10 | Blog post creation, SEO strategy, content publishing pipelines |
| Email Management | 10 | AI-powered email triage, auto-response, and Gmail tooling |
| Lead Generation | 8 | Multi-agent lead pipelines, Clay integrations, LinkedIn automation |
| Advertising | 7 | Google Ads automation and campaign management |
| Knowledge and Research | 7 | RAG agents, deep research, knowledge base builders |
| Verification and QA | 3 | Circle of Truth, agentic reliability filters |
| Social Media | 2 | Video generation, social media posting |
| Voice and Messaging | 2 | Voice assistants, Telegram integrations |
| CRM and HubSpot | 1 | HubSpot deal triggers and company research |
| Utility and Other | 49 | Sub-workflows, utilities, experimental workflows |

### Active Workflows (Production)

| Workflow | ID | Nodes |
|---|---|---|
| Gmail MCP Server (Updated) | BkJt2ogCvFW39cgx | 26 |
| Hubspot MCP (Updated) | AJi5hzJfFrXLbVtB | 32 |
| Hubspot Deal Won Trigger | q95CNLaqJq9ehXNI | 19 |
| Ads Automation (Simplified old) | gXHDXtIubkG4o93C | 36 |
| Error Logger - Active Webhook | R5fz9NIaG0pn4ILm | 2 |
| Clickup MCP (Updated) | cKYc3AtFaywJRd31 | 27 |
| Lead Generation Automation | 2ckkqgf5Sfjw8CA8 | 21 |
| AI Prompt Maker | 3p0zKFNfFF6CQ8hg | 16 |
| Wix Site Manager - Webhook Integration | jnS8izcwpDpobhwk | 27 |
| Content Generation for SEO | hPc1i22OO0nrlNkB | 91 |
| AIMPACT Master AI Agent (old) | ucXiZVBqJkyYBUJN | 41 |
| DeepResearchAgent_Workflow | z69RL3J2N1sX6W97 | 16 |
| Company Knowledge Base Agent (RAG) Pinecone | YHK4XbRG9rbJRDeW | 50 |
| Ads Automation | ZRRhno7umwEGi7zy | 112 |
| Emotion Recognition and Text Analysis | 8t5Tg4uepiQB07WK | 6 |
| Vision / Image Analysis | V8MUKbrjxZG8M9y9 | 6 |
| Confidence-Scored Q&A | edqeHk1mrivmdXKg | 6 |
| Advanced Math and Calculation | tdaVUnun8iKjWuyo | 6 |
| SEO Publish Content | dnTfIBcbmsq8bOxm | 10 |
| AI Deep Research Agent | I7TW9N02Yi4HcvMd | 93 |
| Project Brief Form Submission Trigger | IthZ904ttAC6UfoX | 5 |
| Fireflies MCP | A8Y1E2RqQWOemUbO | 19 |
| SEO Strategy Reports (SerpAPI + GPT-4) | kVzMMrypK3HUKhA8 | 22 |
| Lead Generation Multi-Agent Pipeline | 5WkLXuZOelMZfFTr | 42 |
| n8n Workflow Manager | wl2YXFjrdmdcwf2R | 15 |
| AI Engineering Department - PROPERLY FIXED | NelvNgXfMlDxxdNe | 37 |
| AI Prompt Generator Workflow | iZ6RtxiO5ex5oYlr | 23 |
| Auto-Remediation System - Self-Healing Workflows | FRMvfVNUDvvPFLQG | 6 |

---

## Getting Started

### Prerequisites

- Git
- Docker and Docker Compose (for self-hosted deployment)
- Access to the n8n instance API
- GitLab account with access to the `bc-consulting1` group

### Clone the Repository

```bash
git clone git@gitlab.com:bc-consulting1/aimpact-platform.git
cd aimpact-platform
```

### Environment Setup

```bash
cp infrastructure/.env.example infrastructure/.env
# Edit .env with your credentials
```

---

## CI/CD Pipeline

The `.gitlab-ci.yml` defines a three-stage pipeline:

| Stage | Job | Purpose |
|---|---|---|
| `lint` | `lint-workflows` | Validates all workflow JSON files for structural integrity |
| `test` | `test-n8n-connection` | Verifies connectivity to the n8n API |
| `deploy` | `deploy-workflows` | Pushes updated workflows to n8n via the REST API |

### Pipeline Behaviour

The **lint** stage runs on every commit, validating that all JSON files in `workflows/` are well-formed and contain the required fields (`id`, `name`, `nodes`).

The **test** stage verifies that the n8n instance is reachable and the API key is valid.

The **deploy** stage runs only on the `main` branch and only when workflow files have changed. It compares the local workflow definitions against the live n8n instance and pushes updates via the `PUT /api/v1/workflows/{id}` endpoint.

### CI/CD Variables

The following variables must be configured in GitLab CI/CD settings:

| Variable | Description |
|---|---|
| `N8N_API_URL` | Base URL of the n8n instance (e.g., `https://n8n-aimpact.up.railway.app`) |
| `N8N_API_KEY` | API key for n8n authentication |

---

## Deployment

### Current: Railway (Managed)

The n8n instance is currently hosted on Railway. No infrastructure management is required — Railway handles scaling, SSL, and uptime.

**Instance URL:** `https://n8n-aimpact.up.railway.app`

### Future: Self-Hosted (Docker)

The `infrastructure/` directory contains a complete Docker Compose configuration for migrating to self-hosted deployment.

```bash
cd infrastructure
cp .env.example .env
# Configure .env with your settings
docker compose up -d
```

This provisions:
- n8n application server
- PostgreSQL database for workflow persistence
- Redis for queue management
- Automated SSL via Traefik reverse proxy

See `infrastructure/docker-compose.yml` for the full configuration.

---

## API Endpoints

The n8n instance exposes the following API endpoints used by the CI/CD pipeline and management tooling.

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/v1/workflows` | List all workflows |
| `GET` | `/api/v1/workflows/{id}` | Get a specific workflow by ID |
| `POST` | `/api/v1/workflows` | Create a new workflow |
| `PUT` | `/api/v1/workflows/{id}` | Update an existing workflow |
| `DELETE` | `/api/v1/workflows/{id}` | Delete a workflow |
| `POST` | `/api/v1/workflows/{id}/activate` | Activate a workflow |
| `POST` | `/api/v1/workflows/{id}/deactivate` | Deactivate a workflow |
| `GET` | `/api/v1/executions` | List workflow executions |
| `GET` | `/api/v1/credentials` | List configured credentials |

**Authentication:** All API requests require the `X-N8N-API-KEY` header.

**Error Logging Webhook:** All active workflows are connected to the error logging webhook at `/webhook/7d1d1ba8-156f-4058-b69a-b604c027ca7d` for systematic error capture.

---

## Contributing

### Workflow Development Protocol

1. **Export** the workflow from n8n after making changes
2. **Replace** the corresponding JSON file in `workflows/`
3. **Commit** with a descriptive message referencing the workflow name and ID
4. **Push** to a feature branch and open a merge request
5. The CI/CD pipeline will **lint** the JSON and, upon merge to `main`, **deploy** the update to n8n

### Commit Message Convention

```
[workflow] Update <workflow-name> (<workflow-id>)
[infra] Update docker-compose configuration
[ci] Modify pipeline stages
[docs] Update documentation
```

### Branch Strategy

- `main` — production-ready, auto-deploys to n8n
- `develop` — integration branch for testing
- `feature/*` — individual workflow or feature changes

---

**Maintained by BC Consulting AI Innovation Team**
