# Epic 1 — Data Modelling, Schema Architecture & Validation Rules

## Overview
Designed a normalized relational data model in Salesforce Sales Cloud to track real estate projects, tower-level unit inventory, site visits, bookings, and installment payment schedules.

## User Stories Implemented
* **Story 1.1 — Custom & Standard Object Schema:** Configured `Project__c`, `Unit__c`, `Site_Visit__c`, `Units_Shown__c` (junction object), and `Payment_Milestone__c`, linked to standard `Lead`, `Account` (Channel Partners), and `Opportunity` records.
* **Story 1.2 — Formula & Roll-Up Summary Metrics:** Built automatic inventory roll-ups (`Total_Units__c`, `Sold_Units__c`, `Percent_Sold__c`) on `Project__c` and financial balance formulas (`Final_Price__c`, `Balance_Due__c`) on `Opportunity`.
* **Story 1.3 — Data Integrity Validation Rules:** Enforced business guardrails including `VR_01_Require_Unit_And_Booking_Date`, `VR_02_Discount_Cap_And_Approval` (15% max cap; manager approval required above 5%), and `VR_03_Unit_Must_Match_Project`.
