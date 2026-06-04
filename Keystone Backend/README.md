# Keystone ERP - Backend API & Analytics Engine

<div align="center">

![Java](https://img.shields.io/badge/Java-21-orange?logo=openjdk)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?logo=springboot&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?logo=postgresql&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)
![Maven](https://img.shields.io/badge/Build-Maven-C71A36?logo=apachemaven)
![Python](https://img.shields.io/badge/Python-AI_Analytics-3776AB?logo=python)

</div>

---

# Keystone ERP - Backend API & Analytics Engine

## Overview

The backend layer of the Keystone ERP ecosystem is composed of a centralized **Spring Boot monolithic REST API** combined with auxiliary **Python analytical and AI-processing services**.

The architecture was designed to support:

- High-throughput retail transaction management.
- Financial and inventory consistency.
- analytical dashboards.
- Modular AI-assisted interpretation workflows.
- Long-term operational scalability.

The system exposes RESTful APIs consumed by both Desktop and Mobile Flutter clients.

---

# Backend Architecture

```text
Backend Ecosystem
│
├── Spring Boot ERP Core
│   ├── REST Controllers
│   ├── Business Services
│   ├── JPA/Hibernate Layer
│   ├── Pricing Engine
│   ├── DTOs
│   └── PostgreSQL Persistence
│
├── AI Service (FastAPI)
│   ├── Google Gemini Integration
│   ├── NLP Query Interpretation
│   └── AI Business Insights
│
├── Analytics Pipelines
│   ├── ETL Processing
│   ├── Inventory Risk Calculations
│   └── Reporting Views
│
└── SQL Analytical Views
    ├── Sales Aggregation
    └── Inventory Risk Models
```

---

# Directory Structure

```text
Keystone Backend
│
├── ai-service
│   ├── main.py
│   ├── prompt.md
│   ├── readme.md
│   └── requirements.txt
│
├── analytics
│   ├── etl_6months.py
│   └── inventory_risk_6m.py
│
├── Keystone-backend
│   ├── src/main/java/com
│   ├── src/main/resources
│   │   ├── static
│   │   ├── templates
│   │   └── application.properties
│   ├── pom.xml
│   └── HELP.md
│
└── sql
    ├── sales_6months.sql
    └── view_inventory_risk_6m.sql
```

---

# Core API Modules

## Sales Controller

Responsible for complete order lifecycle orchestration.

### Responsibilities

- Sales creation & processing.
- Invoice settlement workflows.
- Customer balance updates.
- Order history tracking.
- Sales reporting aggregation.
- Payment reconciliation.

---

## Customer Controller

Handles customer relationship and financial statement operations.

### Capabilities

- Customer CRUD operations.
- Transaction history retrieval.
- Area-based grouping.
- Financial statement generation.
- Detailed ledger tracking.

---

## Financial Controller

Responsible for operational financial consistency.

### Features

- Cashbox adjustments.
- Incoming/outgoing transaction logging.
- Payment registration.
- Debt reconciliation.
- Financial audit history.

---

## Product Controller

Centralized product and pricing orchestration.

### Features

- Inventory tracking.
- Dynamic pricing engines.
- Wholesale/Retail pricing.
- Facebook custom item pricing.
- Warehouse quantity management.

---

## Purchase Controller

Handles supplier procurement workflows.

### Responsibilities

- Supplier intake operations.
- Purchase invoice processing.
- Warehouse stock synchronization.
- Purchase history tracking.
- Procurement reporting.

---

# Analytics & Data Processing

## Python ETL Workflows

The backend ecosystem includes dedicated ETL processors for analytical computation.

### Modules

```text
analytics/
├── etl_6months.py
└── inventory_risk_6m.py
```

### Responsibilities

- Sales aggregation.
- Historical movement analysis.
- Product risk computation.
- KPI preparation.
- Rolling 6-month analytics.

---

## Inventory Risk Engine

The inventory analytics pipeline computes:

- Average daily sales.
- Remaining stock duration.
- Critical inventory thresholds.
- Restocking urgency levels.
- Product consumption forecasting.

---

## AI Service

The FastAPI-based AI service acts as an intelligent analytical node.

### Capabilities

- Gemini-powered NLP interpretation.
- Natural language business queries.
- Analytical summarization.
- Human-readable financial insights.
- AI-assisted reporting hooks.

### Technology

```text
FastAPI
Google GenAI Client
Python
```

---

# Database Layer

## PostgreSQL

The system uses PostgreSQL as the primary transactional database.

### Responsibilities

- ERP transactional storage.
- Financial consistency.
- Analytical query execution.
- Inventory persistence.
- Historical reporting.

---

# SQL Analytical Views

Included analytical SQL modules:

```text
sql/
├── sales_6months.sql
└── view_inventory_risk_6m.sql
```

These views are responsible for:

- Historical aggregation.
- Inventory risk analysis.
- KPI computation.
- Dashboard acceleration.

---

# Technology Stack

| Category | Technologies |
|---|---|
| Core Backend | Java 21, Spring Boot |
| ORM | Hibernate / JPA |
| Build Tool | Maven |
| Database | PostgreSQL |
| AI Services | FastAPI, Google GenAI |
| Analytics | Python ETL Scripts |
| Reporting | SQL Analytical Views |

---

# Prerequisites

## Required Software

| Dependency | Version |
|---|---|
| JDK | 21+ |
| Maven | 3.8+ |
| PostgreSQL | 14+ |
| Python | 3.10+ |

---

# Backend Design Characteristics

## Architectural Priorities

- Transactional reliability.
- ERP-grade financial consistency.
- Modular service extensibility.
- Analytical scalability.
- Clear domain separation.
- Low-latency dashboard aggregation.

---

# Security Considerations

- API-key protected requests.
- Structured exception handling.
- Centralized validation layers.
- Timeout and retry protections.
- Controlled financial operations.

---

# Future Backend Enhancements

- JWT authentication & RBAC.
- Kafka event streaming.
- Redis caching layer.
