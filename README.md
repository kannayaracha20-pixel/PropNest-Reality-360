# PropNest Realty 360: Salesforce Sales Cloud Lead, Property Inventory, Booking, and Collections

**Developer:** Racha Murali Krishna  
**Project:** PropNest Realty 360: Salesforce Sales Cloud Lead, Property Inventory, Booking, and Collections  
**Status:** Completed & Submitted for Mentor Review  

---

## Project Links

- 📄 **Project Documentation:**
  - [Solution Design Document (12-Section SDD & Technical Q&A)](docs/Solution_Design_Document.md)
  - [UAT Test Script (10-Case UAT Matrix)](docs/UAT_Test_Script_10_Cases.md)
- 🎥 **Project Demo:** [Watch PropNest Realty 360 End-to-End Video Walkthrough](https://drive.google.com/file/d/1xKZbFHV6hsQeb7MnQUSsdUKdjtChAsYB/view?usp=sharing)
- 💻 **GitHub Repository:** [github.com/kannayaracha20-pixel/PropNest-Reality-360](https://github.com/kannayaracha20-pixel/PropNest-Reality-360)

---

## Description

**PropNest Realty 360** is a hands-on, end-to-end residential real estate CRM solution built natively inside **Salesforce Sales Cloud** to replace fragmented spreadsheets with a unified, RERA-compliant property, sales, site visit, and collections lifecycle. Configured and tested directly within the Salesforce Developer Org (`racha.murali@propnest360.com`), the platform brings together custom relational data modeling, declarative automation, Strategy-pattern Apex business logic, interactive Lightning Web Components, role-based security, and executive analytics into a single cohesive application.

Designed for real estate developers, channel partners, and internal sales teams, this hands-on implementation covers every operational stage from initial lead capture and regional queue assignment through site visit scheduling, real-time inventory selection, dynamic unit pricing, concurrency-safe booking, staggered payment milestone tracking, and leadership reporting:

### RERA-Compliant Property & Inventory Architecture (`Project__c` & `Unit__c`)
Built a normalized master-detail data model connecting Projects, Units, Leads, Opportunities, Site Visits, Units Shown, and Payment Milestones with real-time roll-up summary metrics for total, available, and sold inventory. Enforced data quality and RERA compliance through custom record types (`Direct Sale` and `Channel Partner Sale`) and five active validation rules (`VR_01`–`VR_05`) covering project-unit matching, booking dates, phone formatting, and discount governance.

### Interactive Lightning Web Component (`c:unitAvailabilityGrid`)
Developed and embedded a custom Lightning Web Component directly on the Project Lightning Record Page so sales representatives can visually inspect live unit availability across towers and floors. Color-coded status badges (**Available**, **Blocked**, **Sold**) and instant filtering by Tower and BHK configuration (`2BHK`, `3BHK`, `4BHK`) streamline unit discovery during customer consultations.

### Strategy-Pattern Dynamic Pricing Engine (`PricingEngine`)
Engineered a modular, metadata-driven Apex pricing framework (`Price_Rule__mdt`, `IPricingRule`, `PricingContext`) that dynamically calculates base area pricing, floor-rise charges, facing premiums, early-bird or negotiated discounts, and GST without hardcoding rates. Administrators can adjust pricing slabs and tax percentages declaratively through Custom Metadata Types while maintaining full calculation traceability.

### Bulkified Double-Booking Protection (`US-18`)
Implemented bulkified trigger logic (`OpportunityTrigger` and `OpportunityTriggerHandler`) to enforce real-time concurrency locks whenever a unit is reserved or booked. The system immediately blocks duplicate sales attempts on already blocked or sold units and enforces manager approval thresholds whenever negotiated discounts exceed 10%.

### Declarative Sales & Collections Automation (Flows)
Configured eight record-triggered, screen, and scheduled Flows to automate regional lead routing into queues (`Telangana_Sales_Queue`), guide reps through a **Book a Site Visit** quick action, and synchronize unit statuses across Opportunity stages. Upon reaching `Closed Won`, automated workflows generate staggered `Payment_Milestone__c` schedules (`Booking`, `Agreement`, `Construction`, `Possession`), release expired unit blocks, and flag overdue collections.

### Role-Based Security & Executive Analytics
Established least-privilege access control across sales reps, inventory managers, site visit coordinators, and leadership using four custom Permission Sets (`Sales_Core`, `Inventory_Management`, `Site_Visit_Coordination`, `Sales_Management`) and criteria-based sharing rules. Built custom report types (`Projects_with_Units`, `Opportunities_with_Payment_Milestones`) powering the **PropNest Executive Dashboard** to track inventory absorption, sales pipeline velocity, monthly bookings, and lead conversion.
