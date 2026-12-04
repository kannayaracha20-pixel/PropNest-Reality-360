// 1. Verify both Scheduled Flows are Active
List<FlowDefinitionView> schedFlows = [
    SELECT ApiName, IsActive, TriggerType
    FROM FlowDefinitionView
    WHERE ApiName IN ('Unit_Scheduled_Release_Expired_Blocks', 'Payment_Milestone_Scheduled_Overdue_Check')
];
System.assertEquals(2, schedFlows.size(), 'Both Scheduled Flows should exist');
for (FlowDefinitionView f : schedFlows) {
    System.assertEquals(true, f.IsActive, f.ApiName + ' must be Active');
}

// 2. Create temporary Project, Unit, Account, and Opportunity with 10% Discount
Project__c proj = new Project__c(
    Name = 'PropNest Approval Test Residency',
    RERA_Registration_Number__c = 'RERA-APPR-34-TEST',
    Country__c = 'India',
    State__c = 'Telangana',
    Status__c = 'Under Construction',
    Base_Rate_per_Sq_Ft__c = 6500,
    Floor_Rise_per_Sq_Ft__c = 50,
    Launch_Date__c = Date.today().addMonths(-6),
    Possession_Date__c = Date.today().addMonths(18)
);
insert proj;

Unit__c unit = new Unit__c(
    Project__c = proj.Id,
    Unit_Code__c = 'APR34-A101',
    Tower__c = 'Tower A',
    Floor__c = 1,
    Configuration__c = '2BHK',
    Carpet_Area_in_sq_ft__c = 1200,
    Facing__c = 'Garden',
    Status__c = 'Available'
);
insert unit;

Account acc = new Account(Name = 'Approval Test Buyer');
insert acc;

Opportunity opp = new Opportunity(
    Name = 'Approval Test Opp',
    AccountId = acc.Id,
    StageName = 'Negotiation',
    CloseDate = Date.today().addDays(15),
    Project__c = proj.Id,
    Unit__c = unit.Id,
    Discount__c = 10,
    Discount_Approved__c = false
);
insert opp;

// 3. Submit Opportunity into Opportunity_Discount_Approval
Approval.ProcessSubmitRequest subReq = new Approval.ProcessSubmitRequest();
subReq.setObjectId(opp.Id);
subReq.setProcessDefinitionNameOrId('Opportunity_Discount_Approval');
subReq.setSkipEntryCriteria(false);
Approval.ProcessResult subRes = Approval.process(subReq);
System.assert(subRes.isSuccess(), 'Approval submission should succeed');

// 4. Approve the pending work item and verify Discount_Approved__c = true
Id workItemId = subRes.getNewWorkitemIds()[0];
Approval.ProcessWorkitemRequest appReq = new Approval.ProcessWorkitemRequest();
appReq.setWorkitemId(workItemId);
appReq.setAction('Approve');
appReq.setComments('Approved 10% discount for verification test.');
Approval.ProcessResult appRes = Approval.process(appReq);
System.assert(appRes.isSuccess(), 'Approval execution should succeed');

Opportunity approvedOpp = [SELECT Id, Discount_Approved__c FROM Opportunity WHERE Id = :opp.Id];
System.assertEquals(true, approvedOpp.Discount_Approved__c, 'Discount_Approved__c must become true upon approval');

// 5. Verify Opportunity can now advance to Booking past VR_02_Discount_Cap_And_Approval
approvedOpp.StageName = 'Booking';
approvedOpp.Booking_Date__c = Date.today();
update approvedOpp;

// 6. Clean up all temporary test records
delete approvedOpp;
delete acc;
delete unit;
delete proj;

System.debug('SUCCESS: Story 3.4 Scheduled Flows + Discount Approval Process verified and cleaned up!');