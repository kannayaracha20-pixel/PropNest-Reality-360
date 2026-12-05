# PropNest Realty 360: Salesforce CRM Project Documentation Guidelines

| Item | Details |
| :--- | :--- |
| **Project** | PropNest Realty 360 (Salesforce Sales Cloud Lead, Property Inventory, Booking & Collections) |
| **Learner name and ID** | Racha Murali Krishna (SIIET — Batch 2027) |
| **Batch and trainer** | SmartBridge Salesforce Developer Capstone — Batch 2027 |
| **Submission date** | 05 December 2026 |
| **Developer Edition org** | racha.murali@propnest360.com (Primary Org) / orgfarm-8411a74bec-dev-ed (Secondary Deployment Org) |
| **Git repository** | https://github.com/kannayaracha20-pixel/PropNest-Reality-360 |
| **Google Doc** | https://docs.google.com/document/d/1MDv4R2GesYgO60miQMOuPajaBC8-GwfE9A57VEHKrIo/edit?usp=sharing |
| **Demo video (unlisted)** | https://drive.google.com/drive/folders/1i3eQOZ3p34zwyOTDgP_DXOa1wuu4ze7x?usp=sharing |

**Declaration:** This work is my own and all sources are listed in the Appendix. — Racha Murali Krishna, 05 December 2026

## 1. Project Overview
PropNest Realty 360 is an end-to-end residential real estate CRM built on Salesforce Sales Cloud (API v68.0) for developers, pre-sales reps, sales managers, and finance teams to manage project launches, unit inventory, site visits, dynamic pricing, bookings, and executive forecasting.
- **Key features:** RERA-compliant Project/Unit inventory with rollups; Strategy-pattern Dynamic Pricing Engine; bulkified Apex double-booking guard (US-18); interactive c:unitAvailabilityGrid LWC with Executive Reports and Dashboards.

## 2. Objectives
The main goal is to eliminate manual spreadsheet tracking, prevent concurrent unit double-bookings, and deliver real-time tower absorption and pipeline visibility.
- **Objective 1 — Zero Double-Bookings:** Prevents inventory conflicts using atomic Apex trigger locks and live unit status updates (Available -> Blocked -> Booked -> Sold).
- **Objective 2 — Automated Dynamic Pricing:** Calculates all-inclusive unit quotes in seconds with base rate, floor-rise, location premiums, discounts, and GST.
- **Objective 3 — Executive Pipeline Visibility:** Provides leadership with live unit absorption and stage-wise revenue forecasting dashboards.

## 3. Requirement Analysis and Scope
- **Business requirements:** Sales teams need a visual tower-and-floor grid to filter available apartments, place temporary holds without double-booking, generate accurate cost sheets with manager discount approvals, and automate milestone payment schedules upon booking.
- **Scope:** In scope: Lead queue routing, Opportunity conversion, Project/Unit schema, Site Visit Screen Flow, Apex Pricing Engine & Trigger guards, c:unitAvailabilityGrid LWC, Reports/Dashboard, and SFDX CLI deployment. Out of scope: External payment gateway settlement and post-handover facility maintenance.
- **Personas and licence plan:** System Admin (racha.murali@propnest360.com — Salesforce licence) handles setup/deployments; Sales Executive (Test User A — Salesforce licence) handles leads, site visits, and unit holds; Sales Manager (Test User B — Salesforce Platform licence) approves discounts and reviews bookings.
- **Data model and security model:** Relational Project__c (Master) -> Unit__c (Detail) linked to Opportunity and Site_Visit__c, protected by Private OWD on deals, Role Hierarchy, Least-Privilege Permission Sets, and Apex WITH USER_MODE.

## 4. Implementation by Epic

### Epic A: Data Modelling and Relational Database Design (10 marks)
**User stories covered:** US-01 to US-05
- **A.1 Objects and tabs:** Created Project__c (Projects tab, Text name), Unit__c (Units tab, Auto-Number UNIT-{0000}), and Site_Visit__c (Site Visits tab, Auto-Number SV-{0000}), extending Lead, Account, Contact, and Opportunity.
- **A.2 Fields and data types:** Added RERA ID, status picklists, base/floor-rise rates on Project__c; tower, floor, unit code (A-501), configuration, facing, carpet area, and status on Unit__c; project/unit lookups and discount fields on Opportunity.
- **A.3 Relationships:** Configured Unit__c.Project__c (Master-Detail/Parent for rollups), Opportunity.Project__c & Unit__c (Lookups so deals exist before unit selection), and Site_Visit__c.Opportunity__c (Lookup for independent visit history).
- **A.4 Formula and roll-up summary fields:** Built Unit__c.List_Price__c formula (Carpet_Area * (Base_Rate + Floor * Floor_Rise)) and Project__c rollups (Total_Units__c, Available_Units__c, Sold_Units__c, and Percent_Sold__c).
- **A.5 Data model diagram:** Exported Schema Builder ERD mapping all custom and standard relationships.

### Epic B: Solution Configuration and Data Management (6 marks)
**User stories covered:** US-06 to US-08
- **B.1 Lightning app set up:** Configured PropNest Realty 360 Lightning App with custom tabs, utility bar (Notes, Recent Items), and profile assignments.
- **B.2 Record types and page layouts:** Assigned Project_Record_Page (FlexiPage) as Org Default embedding c:unitAvailabilityGrid, and organized Opportunity and Unit__c layouts into logical sections.
- **B.3 Lightning pages, Dynamic Forms and Path:** Enabled Opportunity Sales Path (Prospecting to Closed Won/Lost) with stage-specific guidance.
- **B.4 Business-process setup:** Configured state-based Lead Queues (Telangana_Sales_Queue, Karnataka_Sales_Queue), assignment rules, and Web-to-Lead capture.
- **B.5 Data loading:** Upserted seed Projects and Units via Data Import Wizard / CLI using External IDs (RERA_Registration_Number__c, Unit_Code__c) with zero duplicates on re-run.
- **B.6 Duplicate rules and matching rules:** Activated Email/Phone matching rules on Lead and Account and verified org storage limits.

### Epic C: Multi-tier Security Model (8 marks)
**User stories covered:** US-09 to US-11
- **C.1 User management:** Configured System Admin (racha.murali@propnest360.com), Sales Executive (Test User A), and Sales Manager (Test User B) with active roles.
- **C.2 Profiles and permission sets:** Created PropNest_Sales_Executive, PropNest_Sales_Manager, and PropNest_Inventory_Admin permission sets enforcing least-privilege CRUD.
- **C.3 Field-level security:** Restricted Approved_Discount__c and Base_Rate_per_Sq_Ft__c to read-only for Sales Executives while editable for Managers/Admins.
- **C.4 Org-wide defaults and role hierarchy:** Set Project__c/Unit__c OWD to Public Read Only and Lead/Opportunity to Private under a 3-tier Role Hierarchy (VP Sales -> Regional Manager -> Sales Executive).
- **C.5 Sharing rules and teams:** Configured criteria-based regional project sharing rules and Opportunity Teams for co-selling reps.
- **C.6 Field history tracking:** Tracked Unit__c.Status__c, Opportunity.StageName, Opportunity.Unit__c, and Opportunity.Approved_Discount__c.
- **C.7 Security proof:** Verified via Login As Test User A that restricted fields and peer-owned private Opportunities are blocked.

### Epic D: Business Logic Automation, Declarative (12 marks)
**User stories covered:** US-12 to US-15
- **D.1 Validation rules:** Added Unit_Floor_Non_Negative (Floor__c < 0), Opportunity_Unit_Required_At_Booking, and Discount_Cap_Validation (Discount_Percent__c > 0.15).
- **D.2 Record-triggered flows:** Built Lead_State_Queue_Routing (After-Save on Lead create) to assign web enquiries to state queues.
- **D.3 Screen flow:** Built Book_Site_Visit_Flow on Opportunity to schedule site visits and record units shown with input validation.
- **D.4 Scheduled flows:** Configured Release_Expired_Unit_Blocks to automatically reset expired Blocked units (Blocked_Until__c < NOW()) back to Available.
- **D.5 Approval process:** Built Opportunity_Discount_Approval for discounts > 5%, locking records during review and updating Approved_Discount__c upon approval.
- **D.6 Bulk test:** Verified 200-record bulk Lead insert via Anonymous Apex without hitting governor limits.

### Epic E: Apex Programming and Platform Fundamentals (12 marks)
**User stories covered:** US-16 to US-19
- **E.1 Object-oriented design:** Built PricingRule interface and PricingContext DTO consumed by PricingEngine, implemented by LocationPremiumRule, PercentagePricingRule, EarlyBirdDiscountRule, NegotiatedDiscountRule, and GstRule.
- **E.2 Custom metadata types and settings:** Externalized tax slabs, location premium rates, and trigger bypass flags into Custom Metadata/Settings.
- **E.3 Trigger and handler:** Implemented TriggerHandler base class and OpportunityTriggerHandler (OpportunityTrigger) enforcing US-18 double-booking prevention and unit status syncing.
- **E.4 SOQL:** Used parent-child subqueries (SELECT Id, Name, (SELECT Id, Unit_Code__c, Status__c FROM Units__r) FROM Project__c) and bind variables with WITH USER_MODE.
- **E.5 Asynchronous Apex:** Implemented scheduled/batch cleanup for stale unit holds (Blocked_Until__c) to process high-volume resets asynchronously.
- **E.6 Governor limits:** Bulkified all trigger logic using Map<Id, Unit__c> (1 SOQL + 1 DML per chunk), respecting Sync (100 SOQL / 150 DML) vs. Async (200 SOQL / 150 DML) limits.
- **E.7 UML class diagram:** TriggerHandler <-- OpportunityTriggerHandler; PricingEngine --> PricingRule subclasses; UnitGridController.

### Epic F: Testing and Analytical Problem Solving (6 marks)
**User stories covered:** US-20
- **F.1 Test data factory and test classes:** Created reusable test setup in UnitGridControllerTest, PricingEngineTest, and OpportunityTriggerTest testing positive holds, double-booking rejections, 200-record bulk DML, and System.runAs.
- **F.2 Test results and code coverage:** Achieved 86% org-wide coverage (OpportunityTrigger 100%, UnitGridController 94%, PercentagePricingRule 93%, PricingEngine 91%, LocationPremiumRule 90%, OpportunityTriggerHandler 82%).
- **F.3 Debug logs and flow debug:** Used sf apex run trace logs (USER_DEBUG) and Flow debug runs to inspect SOQL counts and stage transitions.
- **F.4 Root-cause analysis (US-21 defect):** Fixed DML error on read-only formula Unit__c.List_Price__c and missing Dashboard XML sortBy/rowHeight tags by removing List_Price__c from DML writes and adding explicit grid sort/height tags.

### Epic G: Web UI, Lightning Web Components and MVC (6 marks)
**User stories covered:** US-21
- **G.1 Component overview:** Deployed c:unitAvailabilityGrid on Project_Record_Page (FlexiPage) to display a top-floor-first tower/floor unit matrix.
- **G.2 JavaScript, HTML and CSS:** Built with @api recordId, @wire(getUnits), @wire(getOpenOpportunities), SLDS color-coded status cards, and responsive horizontal scrolling.
- **G.3 Loading, empty and error states:** Handled lightning-spinner loading state, zero-match filter empty states, and structured error banners.
- **G.4 Action with toast and refresh:** Clicking an Available unit opens a modal to select an Opportunity and invoke imperative holdUnitForOpportunity(), firing ShowToastEvent and refreshApex().
- **G.5 MVC mapping:** Model (UnitGridController wrappers), View (unitAvailabilityGrid.html/.css), Controller (unitAvailabilityGrid.js with zero-SOQL client-side filtering).

### Epic H: Custom Reporting and Analytics (5 marks)
**User stories covered:** US-22
- **H.1 Custom report types and reports:** Created Projects_with_Units report type and two summary reports (Unit_Inventory_Absorption_by_Project and PropNest_Sales_Pipeline_by_Stage).
- **H.2 Folder sharing and summaries:** Configured public ReadWrite folders (PropNest_Realty_360, PropNest_Dashboards) with Sum aggregations on carpet area, list price, and deal amount.
- **H.3 Dashboard (PropNest_Executive_Dashboard):** Combined a Donut Chart (Unit Inventory by Status) for proportional availability and a Funnel Chart (Sales Pipeline by Stage) for conversion tracking.
- **H.4 Dynamic dashboard & forecasts:** Configured running user (racha.murali@propnest360.com) and aligned Opportunity stages with Collaborative Forecasting categories.

### Epic I: Documentation, Presentation and Communication (5 marks)
**User stories covered:** US-23
- **I.1 Solution design document:** Hosted at https://docs.google.com/document/d/1MDv4R2GesYgO60miQMOuPajaBC8-GwfE9A57VEHKrIo/edit?usp=sharing covering ERD, security matrix, automations, and Flow vs. Apex decisions.
- **I.2 Git repository and README:** Full SFDX source and README.md pushed to https://github.com/kannayaracha20-pixel/PropNest-Reality-360 and verified on second Developer Edition org (orgfarm-8411a74bec-dev-ed).
- **I.3 Demo video (P2_PropNest_Demo):** Uploaded to https://drive.google.com/drive/folders/1i3eQOZ3p34zwyOTDgP_DXOa1wuu4ze7x?usp=sharing.
- **I.4 Technical questions:** Sync vs Async governor limits (100/150 vs 200/150 SOQL/DML); Site Visit -> Opportunity Lookup for pre-qualification logging & audit retention; Flow for linear UI/routing vs Apex for Strategy pricing & trigger locks; 4 security layers (Org/OLS/Record/FLS); US-21 formula & dashboard XML fix.

## 5. Testing
- **Overall Apex Coverage:** 86% (lowest class: OpportunityTriggerHandler at 82%); 200-record bulk test passed; 10-case UAT script (T-01 to T-10) verified end-to-end.

## 6. Advantages and Disadvantages
- **Advantages:** Real-time double-booking prevention (US-18); modular Strategy-pattern pricing (PricingEngine); zero-SOQL client-side grid filtering (c:unitAvailabilityGrid).
- **Limitations:** Developer Edition 2-user licence cap (mitigated via Login As); refreshApex polling instead of Platform Events; no sandboxes (mitigated via Git CI/CD and second org verification).

## 7. Future Scope
- Einstein/Agentforce buyer recommendations, Experience Cloud customer self-service portal, and WhatsApp/Razorpay payment webhook integration.

## 8. Conclusion
PropNest Realty 360 automates residential real estate lead routing, tower inventory management, dynamic pricing, concurrency-safe bookings, and executive analytics with 86% Apex test coverage.

## 9. Appendix
- **A. Object & Field Dictionary:** force-app/main/default/objects/ (Project__c, Unit__c, Site_Visit__c, Opportunity)
- **B. Full-size ERD:** Schema Builder export in docs/ and Google Doc
- **C. Code Listings & Validation Rules:** https://github.com/kannayaracha20-pixel/PropNest-Reality-360
- **D. Demo Video & UAT Timestamps:** https://drive.google.com/drive/folders/1i3eQOZ3p34zwyOTDgP_DXOa1wuu4ze7x?usp=sharing and docs/UAT_Test_Script_10_Cases.md
- **E. References:** Salesforce Apex Developer Guide, LWC Developer Guide, Salesforce CLI Reference, and Trailhead modules