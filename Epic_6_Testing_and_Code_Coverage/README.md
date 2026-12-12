# Epic 6 — Apex Unit Testing & Code Coverage

## Overview
Validated all trigger handlers, pricing rules, batch jobs, and LWC controllers through isolated unit tests achieving **95% overall code coverage**.

## User Stories Implemented
* **Story 6.1 — Centralized Test Data Factory:** Built `TestDataFactory` to generate realistic test projects, towers, units, leads, and opportunities without relying on org data.
* **Story 6.2 — Positive, Negative & Bulk Test Suites:** Executed comprehensive assertions in `PricingEngineTest`, `OpportunityTriggerHandlerTest`, `LeadScoringBatchTest`, and `UnitGridControllerTest` covering 200-record bulk operations and validation rule exceptions.
