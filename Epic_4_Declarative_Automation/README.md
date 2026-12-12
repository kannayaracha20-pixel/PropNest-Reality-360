# Epic 4 — Declarative Automation (Flows & Approval Processes)

## Overview
Automated unit status synchronization, payment milestone generation, expired unit block releases, and discount approvals using Salesforce Flow.

## User Stories Implemented
* **Story 4.1 — Real-Time Unit Status Synchronization:** Built the `Opportunity - After Save - Unit Status` Record-Triggered Flow to automatically transition `Unit__c` status across `Blocked`, `Booked`, `Sold`, and `Available` as Opportunity stages progress.
* **Story 4.2 — Automated Payment Schedule Generation:** Created a Record-Triggered Flow that reads `Payment_Plan__mdt` custom metadata upon booking to generate milestone installments (`Booking`, `Agreement`, `Structure Completion`, `Possession`).
* **Story 4.3 — Guided Site Visit Screen Flow & Scheduled Cleanups:** Built the `Book a Site Visit` Screen Flow for quick scheduling and scheduled flows to release expired unit blocks and flag overdue payment milestones.
* **Story 4.4 — Multi-Step Discount Approval Process:** Configured automated discount approval routing for deals exceeding standard executive thresholds.
