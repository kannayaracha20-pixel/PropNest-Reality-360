Project__c proj = new Project__c(
    Name = 'PropNest MultiStep Test Residency',
    RERA_Registration_Number__c = 'RERA-MS-35-TEST',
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
    Unit_Code__c = 'MS35-A101',
    Tower__c = 'Tower A',
    Floor__c = 1,
    Configuration__c = '2BHK',
    Carpet_Area_in_sq_ft__c = 1200,
    Facing__c = 'Garden',
    Status__c = 'Available'
);
insert unit;

Account acc = new Account(Name = 'MultiStep Test Buyer');
insert acc;

// CASE A: 12% Discount (> 10%) -> Requires Step 1 (Test User A) AND Step 2 (Admin)
Opportunity oppApprove = new Opportunity(
    Name = 'MultiStep 12 Pct Opp',
    AccountId = acc.Id,
    StageName = 'Negotiation',
    CloseDate = Date.today().addDays(15),
    Project__c = proj.Id,
    Unit__c = unit.Id,
    Discount__c = 12,
    Discount_Approved__c = false
);
insert oppApprove;

Approval.ProcessSubmitRequest sub1 = new Approval.ProcessSubmitRequest();
sub1.setObjectId(oppApprove.Id);
sub1.setProcessDefinitionNameOrId('Opportunity_Discount_MultiStep_Approval');
Approval.ProcessResult res1 = Approval.process(sub1);
System.assert(res1.isSuccess(), '12% discount submission failed');

// Step 1 Approval (Sales Manager)
Approval.ProcessWorkitemRequest step1Req = new Approval.ProcessWorkitemRequest();
step1Req.setWorkitemId(res1.getNewWorkitemIds()[0]);
step1Req.setAction('Approve');
Approval.ProcessResult step1Res = Approval.process(step1Req);
System.assertEquals('Pending', step1Res.getInstanceStatus(), 'Must advance to Step 2 for > 10% discount');

// Step 2 Approval (Sales Director / Admin)
Approval.ProcessWorkitemRequest step2Req = new Approval.ProcessWorkitemRequest();
step2Req.setWorkitemId(step1Res.getNewWorkitemIds()[0]);
step2Req.setAction('Approve');
Approval.ProcessResult step2Res = Approval.process(step2Req);
System.assertEquals('Approved', step2Res.getInstanceStatus(), 'Must be Approved after Step 2');

Opportunity checkedApproved = [SELECT Discount__c, Discount_Approved__c FROM Opportunity WHERE Id = :oppApprove.Id];
System.assertEquals(true, checkedApproved.Discount_Approved__c, 'Discount_Approved__c must be true');

// CASE B: 8% Discount -> Rejected at Step 1 -> Discount__c reset to 0
Opportunity oppReject = new Opportunity(
    Name = 'MultiStep 8 Pct Reject Opp',
    AccountId = acc.Id,
    StageName = 'Negotiation',
    CloseDate = Date.today().addDays(15),
    Project__c = proj.Id,
    Unit__c = unit.Id,
    Discount__c = 8,
    Discount_Approved__c = false
);
insert oppReject;

Approval.ProcessSubmitRequest sub2 = new Approval.ProcessSubmitRequest();
sub2.setObjectId(oppReject.Id);
sub2.setProcessDefinitionNameOrId('Opportunity_Discount_MultiStep_Approval');
Approval.ProcessResult res2 = Approval.process(sub2);

Approval.ProcessWorkitemRequest rejReq = new Approval.ProcessWorkitemRequest();
rejReq.setWorkitemId(res2.getNewWorkitemIds()[0]);
rejReq.setAction('Reject');
Approval.ProcessResult rejRes = Approval.process(rejReq);
System.assertEquals('Rejected', rejRes.getInstanceStatus(), 'Must be Rejected');

Opportunity checkedRejected = [SELECT Discount__c, Discount_Approved__c FROM Opportunity WHERE Id = :oppReject.Id];
System.assertEquals(0, checkedRejected.Discount__c, 'Discount__c must reset to 0 on rejection');
System.assertEquals(false, checkedRejected.Discount_Approved__c, 'Discount_Approved__c must remain false');

// Cleanup all temporary records
delete new List<Opportunity>{ oppApprove, oppReject };
delete acc;
delete unit;
delete proj;

System.debug('SUCCESS: Story 3.5 Multi-Step Discount Approval & Rejection verified and cleaned up!');