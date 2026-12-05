# PropNest Realty 360 - UAT Script (10 Test Cases)
| TC | Scenario | Steps | Expected Result | Actual Result | Status | Timestamp |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| TC-01 | Web Enquiry & Queue Routing | Submit Web-to-Lead with State = Telangana | Lead created & routed to State Queue | Routed to queue | Pass | 02:15 |
| TC-02 | Lead Conversion | Convert qualified Lead to Account, Contact & Opportunity | Opportunity linked to Project__c created | Converted & linked | Pass | 03:10 |
| TC-03 | Site Visit Screen Flow | Run Book Site Visit Screen Flow & record units shown | Site_Visit__c created on Opportunity | Saved | Pass | 04:05 |
| TC-04 | Unit Availability Grid | Open Project__c (Project_Record_Page) | Top-floor-first grid + filters render | Grid rendered | Pass | 05:00 |
| TC-05 | One-Click Unit Hold | Click Available unit, pick open Opportunity, hold unit | Unit becomes Blocked/Booked; grid refreshes | Updated & refreshed | Pass | 06:10 |
| TC-06 | Double-Booking Guard (US-18) | Attempt to hold same non-Available unit for 2nd Opportunity | Validation blocks duplicate booking | Blocked as expected | Pass | 07:05 |
| TC-07 | Dynamic Pricing Engine | Calculate price for 3BHK Lake-facing Floor 5 unit | Base + Floor Rise + Location + GST computed | Price calculated | Pass | 08:00 |
| TC-08 | Discount Approval & Quote | Submit negotiated discount for Manager approval & quote | Discount approved; cost-sheet quote generated | Approved & sent | Pass | 09:15 |
| TC-09 | Booking & Payment Plan | Move Opportunity to Booking & pay 1st instalment | Milestone instalments created; receipt logged | Plan & payment logged | Pass | 10:30 |
| TC-10 | Executive Dashboard | Refresh PropNest Realty 360 Executive Dashboard | Inventory Donut & Pipeline Funnel update | Updated live | Pass | 11:45 |