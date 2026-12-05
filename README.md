# PropNest Realty 360 - Salesforce Sales Cloud Capstone
End-to-end real estate CRM on Salesforce (API v68.0) covering RERA-compliant Project/Tower/Unit inventory, Strategy-pattern Dynamic Pricing (PricingEngine), bulkified double-booking protection (US-18), c:unitAvailabilityGrid LWC, and Executive Analytics.

## CLI Deployment & Testing
1. Deploy full source: sf project deploy start --source-dir force-app --target-org orgfarm-8411a74bec-dev-ed
2. Run all Apex tests: sf apex run test --code-coverage --result-format human --wait 10 --target-org orgfarm-8411a74bec-dev-ed

## Documentation
- docs/Solution_Design_Document.md (12-Section SDD & Technical Q&A)
- docs/UAT_Test_Script_10_Cases.md (10-Case UAT Matrix)