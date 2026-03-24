# AImpact Platform Architecture

## Overview

The AImpact Platform is a workflow orchestration system built on n8n, designed to automate AI-driven operations for BC Consulting. The architecture separates concerns into three layers: the workflow engine, the version control and CI/CD layer, and the integration layer.

## System Layers

### Layer 1: Workflow Engine (n8n)

The n8n instance is the operational core. It executes all automation workflows, manages credentials, and exposes webhook endpoints for external triggers.

**Current hosting:** Railway (managed PaaS)
**Future hosting:** Self-hosted Docker (see `infrastructure/docker-compose.yml`)

| Component | Role |
|---|---|
| n8n Application | Workflow execution, UI, webhook handling |
| PostgreSQL | Workflow definitions, execution history, credentials |
| Redis | Queue management for worker-based execution |

### Layer 2: Version Control and CI/CD (GitLab)

This repository is the source of truth for all workflow definitions. The CI/CD pipeline ensures that changes are validated before deployment and that the n8n instance stays in sync with the repository.

| Component | Role |
|---|---|
| GitLab Repository | Version-controlled workflow JSON files |
| GitLab CI/CD | Automated linting, testing, and deployment |
| Manifest | Workflow inventory with metadata |

### Layer 3: Integration Layer

Workflows connect to external services through n8n's node system and MCP (Model Context Protocol) servers.

| Integration | Type | Workflows |
|---|---|---|
| Gmail | MCP Server | Email triage, auto-response, toolkit |
| HubSpot | MCP Server | CRM management, deal triggers |
| ClickUp | MCP Server | Project and task management |
| Fireflies | MCP Server | Meeting transcription and analysis |
| Google Calendar | MCP Server | Scheduling and calendar management |
| Google Drive | MCP Server | File management |
| Google Sheets | MCP Server | Data management |
| OpenAI / Anthropic / Groq | Direct API | LLM-powered agents and content generation |
| Pinecone | Direct API | Vector database for RAG and knowledge bases |
| SerpAPI | Direct API | SEO data and search intelligence |
| Clay | Direct API | Lead enrichment |
| LinkedIn | Direct API | Lead generation and outreach |
| Wix | Webhook | Website management |
| Twilio | Direct API | Voice and phone automation |

## Error Handling Architecture

All active workflows are connected to a centralised error logging webhook. When any workflow encounters an error, the error details are sent to:

```
POST /webhook/7d1d1ba8-156f-4058-b69a-b604c027ca7d
```

The Error Logger workflow (ID: `R5fz9NIaG0pn4ILm`) processes these error events for monitoring and alerting.

Additionally, the Auto-Remediation System (ID: `FRMvfVNUDvvPFLQG`) provides self-healing capabilities for common failure patterns.

## Data Flow

```
External Trigger (webhook, schedule, manual)
        |
        v
  n8n Workflow Engine
        |
        +---> MCP Servers (Gmail, HubSpot, ClickUp, etc.)
        |
        +---> LLM APIs (OpenAI, Anthropic, Groq)
        |
        +---> Vector DB (Pinecone)
        |
        +---> External Services (Clay, SerpAPI, Twilio, etc.)
        |
        v
  Output (email, CRM update, content publish, notification)
        |
        v
  Error Logger (if failure)
```

## Security Considerations

All credentials are stored in n8n's encrypted credential store. The `N8N_ENCRYPTION_KEY` environment variable controls the encryption. API keys are never committed to the repository — they are managed through GitLab CI/CD variables and n8n's credential management UI.

The `.gitignore` excludes `.env` files and any credential-containing configurations.
