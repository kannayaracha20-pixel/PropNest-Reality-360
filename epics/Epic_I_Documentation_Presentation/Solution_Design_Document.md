# PropNest Realty 360 - Solution Design Document (SDD)

## 1. Business Context
End-to-end Salesforce Sales Cloud CRM for residential real estate developers covering lead routing, RERA-compliant inventory, dynamic pricing, double-booking prevention (US-18), payment schedules, and executive forecasting.

## 2. Developer Edition License & Persona Plan
- System Admin: racha.murali@propnest360.com (Salesforce License) - VP / Admin
- Sales Executive: Test User 1 (Salesforce License) - Lead qualification, Site Visit booking, Grid Unit Hold
- Sales Manager: Test User 2 (Salesforce Platform License) - Discount approval, Booking & Payment Plan review

## 3. Entity Relationship Diagram (ERD)
Lead -> Account + Contact + Opportunity -> Project__c (Master) -> Unit__c (Detail); Opportunity -> Payment_Schedule__c; Site_Visit__c -> Opportunity (Lookup).

## 4. Object & Field Dictionary
- Project__c: RERA_Registration_Number__c, Status__c, Base_Rate_per_Sq_Ft__c, Floor_Rise_per_Sq_Ft__c, Total_Units__c, Available_Units__c, Sold_Units__c, Percent_Sold__c.
- Unit__c: Project__c, Tower__c, Floor__c, Unit_Code__c, Configuration__c, Facing__c, Carpet_Area_in_sq_ft__c, List_Price__c (Formula), Status__c, Blocked_Until__c.
- Opportunity: Project__c, Unit__c, Discount_Percent__c, Approved_Discount__c, Net_Payable_Amount__c.

## 5. Multi-Tier Security Matrix
- OWD: Project__c & Unit__c = Public Read Only; Opportunity & Lead = Private.
- Hierarchy & Sharing: Executive -> Regional Sales Manager -> Team Lead -> Sales Executive; criteria-based sharing rules & Opportunity Teams.
- FLS/OLS: Permission Sets + Apex WITH USER_MODE and update as user.

## 6. Automation Inventory & Flow vs. Apex Decisions
- Lead State Queue Routing (Record-Triggered Flow): Declarative criteria routing on Lead create.
- Book Site Visit (Screen Flow): Guided wizard on Opportunity to log site visits and units shown.
- OpportunityTriggerHandler (Apex Trigger): Enforces US-18 double-booking guard, syncs Unit__c.Status__c, creates payment milestones.
- PricingEngine (Apex Service): Strategy pattern (LocationPremiumRule, PercentagePricingRule, EarlyBirdDiscountRule, NegotiatedDiscountRule, GstRule).

## 7. Apex Class Diagram & 8. LWC MVC (c:unitAvailabilityGrid)
- TriggerHandler <- OpportunityTriggerHandler; PricingEngine -> PricingRule implementations; UnitGridController (getUnits, getOpenOpportunities, holdUnitForOpportunity).
- LWC MVC: Model (UnitGridController wrappers), View (unitAvailabilityGrid.html/.css), Controller (unitAvailabilityGrid.js with @wire, client-side filters, refreshApex).

## 9. Reports, Forecast & Dashboard Catalogue
- Custom Report Type: Projects_with_Units (Project__c + Units__r).
- Reports: PropNest_Realty_360/Unit_Inventory_Absorption_by_Project & PropNest_Realty_360/PropNest_Sales_Pipeline_by_Stage.
- Dashboard: PropNest_Dashboards/PropNest_Executive_Dashboard (Inventory Donut + Pipeline Funnel).

## 10. Test Results & 11. Technical Walkthrough Q&A (5 Questions)
- Coverage: 86% Org-Wide (OpportunityTrigger 100%, UnitGridController 94%, PricingEngine 91%).
1. Multi-Tenancy & Governor Limits: Sync Apex = 100 SOQL, 150 DML, 10s CPU, 6MB heap; Async Apex = 200 SOQL, 150 DML, 60s CPU, 12MB heap.
2. Why Site Visit -> Opportunity is Lookup: Allows logging visits prior to Opportunity creation, preserves history if Opportunity is deleted, and keeps independent sharing.
3. Flow vs. Apex: Flow for linear wizards/routing; Apex for Strategy pricing math, atomic double-booking locks, and nested LWC DTOs.
4. 4 Security Layers: Org (IP/session policies) -> Object (Profiles/Permission Sets) -> Record (OWD/Role Hierarchy/Sharing Rules/Teams) -> Field (FLS + WITH USER_MODE).
5. Bug Fixed in US-21: Read-only formula List_Price__c and missing dashboard sortBy / rowHeight XML attributes fixed in DML/metadata.

## 12. Known Limitations
- Developer Edition caps standard Salesforce licenses at 2 (persona switching via Login As during UAT).