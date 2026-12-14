# AuditPilot — AI-Powered Financial Audit Automation

<p align="center">
  <strong>Automating financial audit workflows with multi-agent AI and cloud-native DevOps.</strong>
</p>

AuditPilot is an AI-powered financial audit automation application built with Python, FastAPI, and Google's Agent Development Kit (ADK). It coordinates specialized agents to profile and validate financial ledger data, examine anomalies and vendor information, analyze policy requirements, assess risk, review findings, and generate an audit memo.

The project also demonstrates an end-to-end delivery workflow using GitHub, Jenkins, Docker, Amazon ECR, Amazon EC2, AWS Systems Manager, Nginx, and CloudWatch.

> **Important:** AuditPilot is a development/demo project. Its evaluation results are specific to the test dataset and configuration described below. It is not a substitute for a qualified auditor or a production financial-control system.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Agent Workflow](#agent-workflow)
- [How an Audit Runs](#how-an-audit-runs)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Local Setup](#local-setup)
- [Run the Application](#run-the-application)
- [Testing](#testing)
- [Docker](#docker)
- [AWS Deployment](#aws-deployment)
- [CI/CD Pipeline](#cicd-pipeline)
- [Health Check](#health-check)
- [Security Notes](#security-notes)
- [Evaluation Results](#evaluation-results)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Overview

Financial audits involve reviewing accounting transactions, validating balances, identifying unusual entries, evaluating risks, and preparing supporting documentation. These activities can be time-consuming when performed manually across large ledgers.

AuditPilot organizes these activities into a controlled workflow. A router directs the request to the audit workflow. The intake stage validates and profiles the input data. If intake passes, specialist agents run in parallel to examine anomalies, vendor-related signals, and monthly ratios. The workflow then evaluates policy considerations, ranks risks, performs a bounded skeptic review, and writes an audit memo in draft form.

### Project Goals

- Demonstrate a practical multi-agent application using Google ADK.
- Apply deterministic validation before AI-assisted analysis.
- Separate audit responsibilities into specialized agents.
- Generate reviewable audit documentation.
- Validate core behavior with automated and offline evaluation tests.
- Deploy the application using a repeatable Docker and Jenkins pipeline on AWS.

---

## Features

- **Request routing:** Handles supported greeting, help, audit, and sign-off requests.
- **Deterministic intake:** Loads ledger data and creates a data profile before specialist analysis.
- **Financial validation:** Checks required input conditions and trial balance consistency.
- **Parallel specialist analysis:** Runs anomaly, vendor, and ratio analysis after the intake gate passes.
- **Policy analysis:** Examines approval limits and relevant SOP clauses.
- **Risk assessment:** Scores and ranks potential findings.
- **Skeptic review:** Re-examines findings with a maximum of three review rounds.
- **Audit memo generation:** Writes a draft memo to `docs/audit_memo.md`.
- **Sensitive-data handling:** Includes masking of account-like values and redaction of secrets in applicable output paths.
- **Audit trail:** Uses SHA-256-based audit-trail information.
- **Automated testing:** Supports offline tests so the core test suite does not need to call a live model for every test.
- **Containerized deployment:** Runs the application in Docker.
- **Automated delivery:** Uses Jenkins, Amazon ECR, and AWS Systems Manager to deploy updates to EC2.
- **Reverse proxy and logging:** Uses Nginx for HTTP routing and CloudWatch for container logs.

---

## Technology Stack

| Area | Technology |
|---|---|
| Language | Python |
| API / application server | FastAPI |
| Agent framework | Google Agent Development Kit (ADK) |
| Model integration | Google Gen AI |
| Automated tests | Pytest |
| Containerization | Docker |
| CI/CD | Jenkins |
| Source control | Git and GitHub |
| Container registry | Amazon Elastic Container Registry (ECR) |
| Compute | Amazon EC2 |
| Remote deployment | AWS Systems Manager (SSM) |
| Reverse proxy | Nginx |
| Logging | Amazon CloudWatch |

---

## Architecture

AuditPilot has two related architecture layers: the multi-agent application workflow and the cloud delivery/deployment workflow.

### 1. Multi-Agent Application Workflow

![AuditPilot multi-agent workflow](docs/images/auditpilot_agent_workflow.png)

The workflow shown above reflects the project agent structure:

| Component | Responsibility |
|---|---|
| `request_router` | Routes incoming requests to the appropriate application workflow. |
| `audit_lead` | Coordinates the sequential audit workflow. |
| `intake_agent` | Performs deterministic intake and creates the data profile. |
| `specialist_gate` | Runs specialist analysis only when intake passes. |
| `anomaly_agent` | Uses the configured anomaly-analysis tools to identify potential anomalies. |
| `vendor_agent` | Examines vendor-related signals, including bank overlap and GSTIN-related checks. |
| `ratio_agent` | Examines monthly financial ratios. |
| `policy_agent` | Evaluates approval limits and SOP clauses. |
| `risk_agent` | Scores and ranks findings. |
| Skeptic review loop | Critically reviews findings for up to three rounds. |
| Memo writer | Writes the audit memo draft to `docs/audit_memo.md`. |

The specialist agents are represented as parallel branches under the specialist gate. The later policy, risk, review, and memo stages are shown in sequence.

### 2. AWS CI/CD and Deployment Architecture

![AuditPilot AWS deployment architecture](docs/images/auditpilot_aws_deployment.png)

The delivery flow is:

1. A developer pushes source changes to GitHub.
2. Jenkins checks out the source and runs the configured test/build stages.
3. Jenkins builds and publishes a versioned Docker image to Amazon ECR.
4. AWS Systems Manager is used to initiate remote deployment operations on the EC2 application server.
5. The EC2 host runs the AuditPilot Docker container.
6. Nginx listens on HTTP port `80` and reverse-proxies requests to the application on port `8080`.
7. Container logs are sent to CloudWatch according to the configured logging setup.

**Credential note:** The Gemini API key must be supplied securely at runtime. The diagram intentionally does not claim that AWS Secrets Manager is integrated. Add Secrets Manager to the architecture only if the deployed application actually retrieves its credential from that service.

---

## How an Audit Runs

1. The user submits a supported request through the ADK Developer UI.
2. `request_router` identifies and routes the request.
3. `intake_agent` loads the ledger and performs deterministic validation.
4. The specialist gate checks whether intake passed.
5. The anomaly, vendor, and ratio agents perform their respective analyses in parallel.
6. `policy_agent` evaluates policy-related considerations.
7. `risk_agent` scores and ranks the potential findings.
8. The skeptic review loop examines the findings, with a maximum of three rounds.
9. The memo writer generates a draft audit memo.

### Validation Outcomes

The application uses validation outcomes including:

- `PASSED`
- `PASSED_WITH_VARIANCE`

A failed essential validation is treated as a gate: the application should not continue as if the input were valid. A variance is surfaced for review rather than silently treated as a clean pass.

---

## Project Structure

The exact layout may evolve as the project develops. The following shows the main files and directories relevant to the application and deployment workflow:

```text
AuditPilot/
├── main.py
├── requirements.txt
├── Dockerfile
├── .dockerignore
├── .gitignore
├── README.md
├── scripts/
│   └── deploy_remote.sh
├── docs/
│   ├── audit_memo.md
│   └── images/
│       ├── auditpilot_agent_workflow.png
│       └── auditpilot_aws_deployment.png
├── tests/
│   └── ...
└── [application and agent modules]
```

The bracketed entry represents the remaining application modules; retain the actual names from the repository rather than treating it as a literal directory.

---

## Prerequisites

- Python version supported by the project dependencies.
- Git.
- Docker, if running the container locally.
- Google Gen AI credentials for workflows that call the configured model.
- AWS CLI and appropriate AWS permissions, if performing AWS deployment operations.
- Jenkins and an appropriately configured pipeline, for CI/CD.

---

## Local Setup

### 1. Clone the repository

```bash
git clone https://github.com/sahilshirsath96k/AuditPilot.git
cd AuditPilot
```

### 2. Create and activate a virtual environment

Linux / macOS:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Windows PowerShell:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### 4. Configure credentials

Provide the model credentials required by the application's actual configuration. Use the environment variable name expected by the code or deployment configuration.

Example placeholder:

```env
# Example only — use the variable name expected by your application.
GOOGLE_API_KEY=replace_with_your_own_key
```

Do not commit `.env` files, API keys, passwords, AWS credentials, or other secrets to GitHub.

---

## Run the Application

The project entry point uses Google ADK's FastAPI application integration. Start the application using the command configured for the repository. If the exported FastAPI object is named `app` in `main.py`, the typical command is:

```bash
uvicorn main:app --host 0.0.0.0 --port 8080
```

Open the ADK Developer UI:

```text
http://localhost:8080/dev-ui/?app=auditpilot
```

The exact startup command depends on the exported application object and installed ADK version. Use the repository's actual entry point if it differs from this example.

---

## Testing

Run the test suite from the project root:

```bash
pytest -q
```

For verbose output:

```bash
pytest -v
```

The project has used offline evaluation and tests to validate core behavior without requiring a live Gemini API request for every test. Live model calls may still be required for interactive application workflows, depending on the configured agents and tools.

---

## Docker

### Build the image

```bash
docker build -t auditpilot:latest .
```

### Run the container

```bash
docker run -d \
  --name auditpilot \
  -p 8080:8080 \
  --restart unless-stopped \
  auditpilot:latest
```

The production deployment also uses persistent Docker volumes for runtime and documentation data. Configure those volumes according to the actual Docker run or deployment script used by the project.

### Inspect the container

```bash
docker ps
docker logs auditpilot
```

### Check the health endpoint

```bash
curl http://localhost:8080/health
```

---

## AWS Deployment

The application is deployed on AWS using the following services:

| Service | Role |
|---|---|
| Amazon EC2 | Hosts the Dockerized application. |
| Amazon ECR | Stores versioned Docker images. |
| AWS Systems Manager | Runs remote deployment commands on EC2. |
| Amazon CloudWatch | Collects configured container/application logs. |
| AWS IAM | Grants services and deployment processes the permissions they need. |
| EC2 Security Groups | Control inbound and outbound network access. |

### Deployment sequence

1. Jenkins creates a new Docker image after the configured checks.
2. The image is tagged with a build/version identifier.
3. Jenkins authenticates to Amazon ECR and pushes the image.
4. Jenkins initiates the remote deployment through AWS Systems Manager.
5. The EC2 deployment script pulls the selected image and updates the container.
6. The deployment process performs its configured health verification.
7. Rollback support is available in the deployment workflow for unsuccessful releases.

### Nginx reverse proxy

Nginx accepts HTTP traffic on port `80` and forwards requests to the FastAPI application listening on port `8080` inside the host's Docker networking setup.

```text
Browser
   |
   v
EC2 public endpoint :80
   |
   v
Nginx reverse proxy
   |
   v
FastAPI container :8080
   |
   v
AuditPilot
```

This allows users to access the application without adding `:8080` to the browser URL. HTTPS requires a separately configured TLS certificate and listener.

---

## CI/CD Pipeline

Jenkins automates the delivery process.

| Stage | Purpose |
|---|---|
| Source checkout | Retrieves the source code from GitHub. |
| Tests | Runs the configured automated test suite. |
| Docker build | Builds the container image. |
| ECR authentication | Authenticates to the image registry. |
| Image push | Publishes the versioned image to Amazon ECR. |
| Remote deployment | Uses AWS Systems Manager to invoke deployment on EC2. |
| Verification | Checks application availability using the configured health check. |

The pipeline and deployment scripts are responsible for the exact stage ordering, tagging convention, and rollback behavior.

---

## Health Check

AuditPilot exposes a health endpoint:

```http
GET /health
```

Expected response:

```json
{
  "status": "ok"
}
```

Use this endpoint to confirm that the application process is responding. A successful health response does not by itself prove that every agent, model credential, or downstream integration is functioning.

---

## Security Notes

- Never commit model API keys, AWS credentials, passwords, or `.env` files.
- Use IAM roles and least-privilege permissions for AWS workloads.
- Keep public access limited to the ports and users that require it.
- The public demo interface should not be treated as an authenticated production application unless authentication and authorization have been implemented and verified.
- Use HTTPS before transmitting sensitive information over public networks.
- Use synthetic or anonymized financial data for public demonstrations.
- Review logs and generated audit memos for sensitive information before sharing them.
- Validate all findings before relying on them for real financial or compliance decisions.

---

## Evaluation Results

The following results were recorded during project development. They apply to the project's development evaluation dataset and test configuration; they should not be interpreted as a guarantee of performance on unseen datasets.

| Evaluation | Recorded result |
|---|---:|
| Automated tests | 139 passed |
| Anomaly detection recall | 100% |
| Anomaly detection precision | 100% |
| Anomaly detection F1-score | 1.00 |
| Injection test cases | 4/4 |
| Audit memo grounding checks | 18/18 |

### Development dataset

The recorded dataset contains:

- 6,000 ledger rows.
- 11 columns.
- 29 trial balance entries.
- 57 labelled anomalies.
- 7 anomaly categories.
- Financial year: 1 April 2025 to 31 March 2026.

These are project-reported development results, not an independent audit certification.

---

## Future Improvements

- Authentication and role-based access control.
- HTTPS and production-grade network security.
- Improved audit dashboard and report presentation.
- Support for additional financial data formats.
- Broader evaluation against additional datasets.
- More detailed explanations and traceability for anomaly findings.
- Persistent audit history and report versioning.
- Expanded monitoring, alerting, and operational dashboards.
- Production-grade secrets management, if not already configured.

---

## Author

**Sahil Shirsath**  
Computer Engineering Student | AI Agents | Backend Development | Cloud & DevOps

- **GitHub:** [sahilshirsath96k](https://github.com/sahilshirsath96k)
- **Project:** [AuditPilot Repository](https://github.com/sahilshirsath96k/AuditPilot)

---

## Acknowledgements

- Google Agent Development Kit (ADK)
- FastAPI
- Python
- Docker
- Jenkins
- Amazon Web Services
- Open-source developer community

<p align="center">
  <strong>AuditPilot — Automate. Analyze. Audit.</strong>
</p>
