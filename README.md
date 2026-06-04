# Keystone ERP Ecosystem

<div align="center">

![Flutter](https://img.shields.io/badge/Frontend-Flutter-02569B?logo=flutter&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Backend-Spring_Boot-6DB33F?logo=springboot&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-316192?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/AI_Analytics-FastAPI_&_Python-3776AB?logo=python&logoColor=white)
![Riverpod](https://img.shields.io/badge/State_Management-Riverpod-4B8BBE)
![Desktop](https://img.shields.io/badge/Desktop-Windows_|_Linux-darkgreen)
![Mobile](https://img.shields.io/badge/Mobile-Android_-blue)

</div>

---

# Keystone ERP Ecosystem

## Overview

**Keystone ERP Ecosystem** is a custom-built enterprise retail management platform designed specifically for the operational workflows of **Keystone**, combining inventory management, financial tracking, customer statements, sales processing, and analytical reporting into a unified multi-platform ecosystem.

The system supports both **Desktop** and **Mobile** operational environments and provides centralized control over:

- Sales & invoice lifecycle management.
- Inventory movement and warehouse risk tracking.
- Financial cashbox operations and payment history.
- Customer account statements and transaction monitoring.
- Automated PDF reporting and invoice generation.
- AI-assisted analytics and business insight processing.

The architecture was intentionally designed for scalability, operational resilience, and rapid retail transaction throughput in both wholesale and retail environments.

---

# System Architecture

```text
┌─────────────────────────────────────────────┐
│       Flutter Desktop / Mobile Clients      │
│---------------------------------------------│
│  • Riverpod State Management                │
│  • Dio Networking Layer                     │
│  • PDF Invoice & Reporting Engine           │
│  • Analytics Dashboards                     │
└────────────────────┬────────────────────────┘
                     │ REST API / JSON
                     ▼
┌─────────────────────────────────────────────┐
│         Spring Boot ERP API Server          │
│---------------------------------------------│
│  • Sales Management                         │
│  • Customer Statements                      │
│  • Inventory & Purchases                    │
│  • Financial Operations                     │
│  • Pricing Engine                           │
│  • Authentication                           │
└───────────────┬─────────────────────────────┘
                │
                ▼
┌─────────────────────────────────────────────┐
│              PostgreSQL Database            │
│---------------------------------------------│
│  • Transactional ERP Storage                │
│  • Analytical Views                         │
│  • Inventory Risk Views                     │
│  • Historical Financial Records             │
└───────────────┬─────────────────────────────┘
                │
                ▼
┌─────────────────────────────────────────────┐
│       Python AI & Analytics Services        │
│---------------------------------------------│
│  • ETL Workflows                            │
│  • Inventory Risk Prediction                │
│  • Gemini-based NLP Queries                 │
│  • Data Interpretation Pipelines            │
└─────────────────────────────────────────────┘
```

---

# Core Features

## Multi-Platform Desktop & Mobile Clients

The ERP ecosystem provides dedicated Flutter applications optimized for:

- Desktop operational management.
- Mobile field access and monitoring.
- Cross-platform synchronization.
- Unified API communication layer.

Supported platforms include:

- Windows
- Linux
- Android

---

## Inventory & Stock Risk Alert Management

The system includes advanced inventory monitoring workflows capable of:

- Detecting low-stock thresholds.
- Estimating days of remaining inventory.
- Tracking high-risk warehouse items.
- Generating analytical stock-risk reports.
- Monitoring rolling 30-day movement patterns.

Custom analytical SQL views and Python ETL processors are integrated into the risk pipeline.

---

## Financial & Customer Statement Tracking

Core financial capabilities include:

- Customer transaction histories.
- Cashbox movement tracking.
- Outstanding balance monitoring.
- Payment reconciliation.
- Invoice settlement workflows.
- Supplier intake accounting.

The ERP maintains full historical financial traceability for audit and operational review purposes.

---

## Dynamic Multi-Tier Pricing Engine

The pricing architecture supports multiple operational sales models including:

- Wholesale pricing.
- Retail pricing.
- Facebook custom-order pricing.
- Dynamic item-specific adjustments.
- Per-customer pricing variations.

Pricing logic is processed centrally through backend business services.

---

## Automated PDF Reporting Engine

The platform contains a dedicated PDF generation layer capable of producing:

- Sales invoices.
- Purchase invoices.
- Customer financial statements.
- Warehouse inventory reports.
- Printable order summaries.

Generated documents are optimized for operational printing workflows.

---

# Technology Stack

| Layer | Technologies |
|---|---|
| Frontend | Flutter, Dart, Riverpod, Dio |
| Backend | Java, Spring Boot, Hibernate, Maven |
| AI Services | Python, FastAPI, Google GenAI |
| Database | PostgreSQL |
| Analytics | SQL Views, ETL Pipelines |
| Reporting | PDF Generation Engine |
| State Management | Riverpod Providers |
| Networking | Dio + Custom Interceptors |

---

# Repository Structure

```text
Keystone ERP Ecosystem
│
├── Keystone Backend
│   ├── keystone-corner-backend
│   ├── ai-service
│   ├── analytics
│   └── sql
│
└── Keystone Frontend
    ├── keystone-frontend-desktop
    └── keystone-frontend-mobile
```

---

# Operational Design Goals

- High transactional reliability.
- ERP-grade financial traceability.
- Multi-device operational continuity.
- Clean modular feature separation.
- Scalable analytical processing.
- Low-friction invoice/report generation.
- Real-time operational visibility.

---

# Owner

- Qusai Altoubasy
