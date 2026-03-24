# Workflow Management Guide

## Overview

This guide describes the process for managing n8n workflows through Git version control. Every workflow change should flow through the repository to maintain a complete audit trail and enable rollback capabilities.

## Workflow Lifecycle

### 1. Development

Develop and test workflows directly in the n8n UI at `https://n8n-aimpact.up.railway.app`. The visual editor is the primary development environment for building and debugging workflow logic.

### 2. Export

Once a workflow is tested and ready, export it from n8n:

**Via the API:**

```bash
curl -s \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "https://n8n-aimpact.up.railway.app/api/v1/workflows/{WORKFLOW_ID}" \
  | python3 -m json.tool > workflows/{filename}.json
```

**Via the n8n UI:**

1. Open the workflow in the n8n editor
2. Click the three-dot menu
3. Select "Download"
4. Save the JSON file to the `workflows/` directory

### 3. Commit

```bash
git checkout -b feature/update-workflow-name
git add workflows/{filename}.json
git commit -m "[workflow] Update workflow-name (workflow-id)"
git push origin feature/update-workflow-name
```

### 4. Review and Merge

Open a merge request in GitLab. The CI/CD pipeline will automatically lint the workflow JSON. After review and approval, merge to `main`.

### 5. Deploy

The deploy stage in the CI/CD pipeline pushes the updated workflow to n8n. This stage requires manual trigger to prevent unintended deployments.

## File Naming Convention

Workflow files follow the pattern:

```
{sanitised-workflow-name}_{workflow-id}.json
```

For example: `gmail-mcp-server-updated_BkJt2ogCvFW39cgx.json`

The workflow ID suffix ensures uniqueness even when workflow names are similar.

## Manifest Management

The `workflows/manifest.json` file tracks all workflows with metadata:

```json
[
  {
    "id": "BkJt2ogCvFW39cgx",
    "name": "Gmail MCP Server (Updated)",
    "filename": "gmail-mcp-server-updated_BkJt2ogCvFW39cgx.json",
    "active": true,
    "nodes_count": 26
  }
]
```

Update the manifest when adding or removing workflows.

## Bulk Export

To re-export all workflows from n8n (useful for periodic sync):

```bash
# Using the n8n API
for id in $(curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/api/v1/workflows?limit=250" \
  | python3 -c "import sys,json; [print(w['id']) for w in json.load(sys.stdin)['data']]"); do
  curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
    "$N8N_API_URL/api/v1/workflows/$id" \
    | python3 -m json.tool > "workflows/$(echo $id).json"
done
```

## Error Logging Requirement

Every active workflow must be connected to the error logging webhook:

```
https://n8n-aimpact.up.railway.app/webhook/7d1d1ba8-156f-4058-b69a-b604c027ca7d
```

This is a mandatory architectural requirement. When activating a workflow, verify that the error workflow setting points to the Error Logger workflow.

## Rollback

To roll back a workflow to a previous version:

```bash
# Find the previous version
git log --oneline workflows/{filename}.json

# Restore the previous version
git checkout {commit-hash} -- workflows/{filename}.json

# Commit and deploy
git commit -m "[workflow] Rollback workflow-name to {commit-hash}"
git push origin main
```

Then trigger the deploy pipeline to push the reverted version to n8n.
