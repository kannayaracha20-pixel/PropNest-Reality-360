# Epic 5 — Apex Programming & Enterprise Design Patterns

## Overview
Developed bulkified, metadata-driven Apex services for dynamic real estate pricing, trigger orchestration, and automated lead scoring.

## User Stories Implemented
* **Story 5.1 — Strategy-Pattern Pricing Engine:** Implemented `IPricingRule`, `PricingContext`, and `PricingEngine` executing ordered rules (`LocationPremiumRule`, `EarlyBirdDiscountRule`, `NegotiatedDiscountRule`, `GstRule`) driven by `Price_Rule__mdt`.
* **Story 5.2 — Bulkified Trigger Framework:** Built `TriggerHandler` and `OpportunityTriggerHandler` with custom setting bypass controls (`PropNest_Trigger_Settings__c`) to prevent recursion and enforce SOQL/DML bulk safety.
* **Story 5.3 — Scheduled Batch Lead Scoring:** Implemented `LeadScoringBatch` and `LeadScoringScheduler` to score and prioritize active buyer leads based on budget, engagement, and buyer profile.
