# Keystone ERP - Multi-Platform Frontend Clients

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-State_Management-4B8BBE)
![Dio](https://img.shields.io/badge/Networking-Dio-red)
![Desktop](https://img.shields.io/badge/Desktop-Windows_|_Linux_-darkgreen)
![Mobile](https://img.shields.io/badge/Mobile-Android_|_iOS-blue)
![Charts](https://img.shields.io/badge/Charts-fl_chart-orange)
![PDF](https://img.shields.io/badge/PDF-Reporting-critical)

</div>

---

# Keystone ERP - Multi-Platform Frontend Clients

## Overview

The Keystone frontend ecosystem is a high-performance Flutter-based multi-platform ERP client suite designed for operational retail workflows across both desktop and mobile environments.

The frontend architecture provides:

- Real-time ERP interaction.
- Financial statement monitoring.
- Inventory visibility.
- Analytical dashboards.
- PDF invoice/report generation.
- Responsive RTL-oriented interfaces.
- Centralized API communication.

The ecosystem is split into:

```text
keystone-frontend-desktop
keystone-frontend-mobile
```

Each client shares architectural principles while optimizing workflows for its target operational environment.

---

# Frontend Architecture

## Feature-First Clean Architecture

The project follows a modular feature-first structure emphasizing maintainability and scalability.

```text
lib/
│
├── core
│   ├── config
│   ├── network
│   └── utils
│
├── features
│   ├── analytics
│   ├── auth
│   ├── customer
│   ├── dashboard
│   ├── financial
│   ├── product
│   ├── purchase
│   └── sales
│
├── shared
│   ├── theme
│   ├── widgets
│   └── utils
│
└── pdf_serviece
```

---

# State Management Architecture

## Riverpod-Based Reactive State Layer

The application uses **Riverpod** as the centralized state management solution.

### Provider Types Used

| Provider | Responsibility |
|---|---|
| `Provider` | Repository injection |
| `FutureProvider` | Async data loading |
| `StreamProvider` | Reactive stream updates |
| `ConsumerWidget` | UI state binding |

---

## Example Provider Flow

```text
UI Screen
   ↓
Riverpod Provider
   ↓
Repository Layer
   ↓
Dio Client
   ↓
Spring Boot API
```

---

# Networking Layer

## DioClient Architecture

The frontend uses a highly structured Dio-based networking layer.

### Components

```text
core/network/
├── dio_client.dart
├── api_interceptor.dart
└── api_error.dart
```

---

## Core Capabilities

### API Interceptors

The custom `ApiInterceptor` handles:

- API-key injection.
- Request preprocessing.
- Structured exception handling.
- Network error normalization.

---

### Timeout Protection

```dart
connectTimeout: Duration(seconds: 10)
receiveTimeout: Duration(seconds: 10)
```

---

### Standardized Error Parsing

The `ApiError` model provides:

- Timestamped failures.
- Backend error classification.
- Path-aware debugging.
- Unified UI error presentation.

---

# Configuration System

## Environment-Aware API Routing

The application dynamically switches API targets based on execution platform.

### Example

```env
DEV_BASE_URL_EMULATOR=http://10.0.2.2:8080/api
DEV_BASE_URL_DEVICE=http://192.168.1.100:8080/api
BASE_URL=https://api.keystone.com/api
API_KEY=your_api_key
```

This allows seamless operation across:

- Android Emulator.
- Physical Mobile Devices.
- Desktop Production Environments.

---

# Key Functional Modules

## Dashboard System

### Features

- Dynamic navigation sidebars.
- Mobile bottom navigation.
- RTL-aware layouts.
- Operational KPI summaries.
- Responsive enterprise widgets.

---

# Analytics Dashboard

The analytics system provides enterprise-grade business visualization.

## Features

- Rolling 30-day sales analysis.
- Interactive `fl_chart` visualizations.
- Inventory risk alerts.
- Sales growth indicators.
- KPI aggregation cards.
- Restocking urgency monitoring.

---

## Analytics Data Pipeline

```text
AnalyticsScreen
    ↓
analyticsProvider
    ↓
AnalyticsRepository
    ↓
/analytics/main API
```

---

# Inventory Risk Alerting

The frontend visualizes backend inventory-risk intelligence.

### Metrics Displayed

- Current stock quantity.
- Average daily consumption.
- Remaining stock duration.
- Risk severity level.
- Consumption velocity.

Critical products are visually highlighted for operational intervention.

---

# PDF Invoicing Engine

The system contains a dedicated PDF generation module.

## Available Documents

```text
pdf_serviece/
├── customer_history.dart
├── purchase_invoice.dart
├── sale_invoice.dart
└── warehouse_report.dart
```

---

## Generated Outputs

- Customer financial statements.
- Purchase invoices.
- Sales invoices.
- Warehouse reports.
- Print-ready transactional documents.

---

# Customer Management Workflows

## Supported Operations

- Customer creation.
- Financial statement retrieval.
- Payment registration.
- Payment deletion.
- Transaction history visualization.
- Detailed account movement analysis.

---

# Multi-Platform Support

## Desktop Client

Optimized for:

- Central operation terminals.
- Financial administration.
- Warehouse management.
- High-density data interfaces.

Supported platforms:

- Windows
- Linux

---

## Mobile Client

Optimized for:

- Operational mobility.
- Quick transaction tracking.
- Customer lookup.
- Field sales visibility.
- Lightweight analytics access.

Supported platforms:

- Android

---

# UI/UX Design System

## Visual Characteristics

- Dark luxury-inspired ERP theme.
- Gold-accent enterprise styling.
- Animated analytical widgets.
- Responsive gradients & transitions.
- Arabic RTL-first layout optimization.

---

# Shared Components

Reusable UI infrastructure:

```text
shared/widgets/
├── app_button.dart
├── app_confirm_dialog.dart
├── app_text_field.dart
├── app_toast.dart
├── navigation_sidebar.dart
└── app_bottom_nav.dart
```

---

# Technology Stack

| Layer | Technologies |
|---|---|
| Framework | Flutter |
| Language | Dart |
| State Management | Riverpod |
| Networking | Dio |
| Charts | fl_chart |
| PDF Engine | Flutter PDF Services |
| Dependency Injection | Riverpod Providers |
| UI Architecture | Feature-First |

---

# Setup & Installation

## Prerequisites

| Dependency | Version |
|---|---|
| Flutter SDK | 3.x+ |
| Dart SDK | Included |
| Android Studio / VSCode | Latest |
| Java | 21+ |

---

# Architectural Advantages

## Design Priorities

- Modular scalability.
- Cross-platform consistency.
- Reactive UI architecture.
- Enterprise-grade maintainability.
- Network resilience.
- Operational responsiveness.
- Reusable UI infrastructure.

---

# Future Frontend Enhancements

- Offline-first synchronization.
- Background sync queues.
- Push notifications.
- Advanced dashboard filtering.
- Barcode scanning workflows.
- Multi-language support.
- Tablet-optimized layouts.
