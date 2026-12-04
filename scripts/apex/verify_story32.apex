// 1. Create a temporary Project & Unit for functional + bulk test
Project__c proj = new Project__c(
    Name = 'PropNest Bulk Test Residency',
    RERA_Registration_Number__c = 'RERA-BULK-32-TEST',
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
    Unit_Code__c = 'BLK32-A101',
    Tower__c = 'Tower A',
    Floor__c = 1,
    Configuration__c = '2BHK',
    Carpet_Area_in_sq_ft__c = 1200,
    Facing__c = 'Garden',
    Status__c = 'Available'
);
insert unit;

// 2. Verify Lead Before-Save Flow
Lead testLead = new Lead(
    FirstName = 'Aarav',
    LastName = 'Sharma',
    Company = 'PropNest Test Lead',
    Status = 'Open - Not Contacted',
    Country_of_Residence__c = 'India',
    MobilePhone = '9876543210',
    Preferred_Project__c = proj.Id
);
insert testLead;
Lead queriedLead = [SELECT Id, Routing_State__c FROM Lead WHERE Id = :testLead.Id];
System.assertEquals('Telangana', queriedLead.Routing_State__c, 'Lead Routing_State__c should match Project State');

// 3. Verify Opportunity Before-Save + After-Save (Booking -> Unit Booked + 4 Milestones)
Account acc = new Account(Name = 'Bulk Test Buyer');
insert acc;

Opportunity mainOpp = new Opportunity(
    Name = 'Temp Name',
    AccountId = acc.Id,
    StageName = 'Booking',
    CloseDate = Date.today().addDays(15),
    Booking_Date__c = Date.today(),
    Unit__c = unit.Id,
    Final_Price__c = 10000000
);
insert mainOpp;

Opportunity queriedOpp = [SELECT Id, Name, Project__c FROM Opportunity WHERE Id = :mainOpp.Id];
System.assert(queriedOpp.Name.startsWith('Bulk Test Buyer - '), 'Opp Name should auto-format to Account - Unit');
System.assertEquals(proj.Id, queriedOpp.Project__c, 'Opp Project__c should copy from Unit');

Unit__c queriedUnit = [SELECT Id, Status__c FROM Unit__c WHERE Id = :unit.Id];
System.assertEquals('Booked', queriedUnit.Status__c, 'Unit Status should be Booked');

List<Payment_Milestone__c> milestones = [SELECT Id, Milestone__c, Amount__c, Status__c FROM Payment_Milestone__c WHERE Opportunity__c = :mainOpp.Id];
System.assertEquals(4, milestones.size(), 'Should create 4 Payment Milestones from Payment_Plan__mdt');

// 4. Verify Payment Milestone After-Save Completion (All Paid -> Fully_Paid__c + Task)
for (Integer i = 0; i < 3; i++) {
    milestones[i].Status__c = 'Paid';
    milestones[i].Paid_Date__c = Date.today();
}
update new List<Payment_Milestone__c>{ milestones[0], milestones[1], milestones[2] };
System.assertEquals(false, [SELECT Fully_Paid__c FROM Opportunity WHERE Id = :mainOpp.Id].Fully_Paid__c, 'Should not be Fully Paid until all 4 are Paid');

milestones[3].Status__c = 'Paid';
milestones[3].Paid_Date__c = Date.today();
update milestones[3];

Opportunity paidOpp = [SELECT Id, Fully_Paid__c FROM Opportunity WHERE Id = :mainOpp.Id];
System.assertEquals(true, paidOpp.Fully_Paid__c, 'Opportunity should be marked Fully Paid');

List<Task> possessionTasks = [SELECT Id, Subject FROM Task WHERE WhatId = :mainOpp.Id AND Subject = 'Issue possession letter'];
System.assertEquals(1, possessionTasks.size(), 'Should create Issue possession letter Task');

// 5. Bulk 200-Opportunity Update Test
List<Opportunity> bulkOpps = new List<Opportunity>();
for (Integer i = 0; i < 200; i++) {
    bulkOpps.add(new Opportunity(
        Name = 'Bulk Opp ' + i,
        AccountId = acc.Id,
        StageName = 'Prospecting',
        CloseDate = Date.today().addDays(30),
        Project__c = proj.Id
    ));
}
insert bulkOpps;

for (Opportunity o : bulkOpps) {
    o.StageName = 'Qualification';
}
update bulkOpps;

// 6. Clean up all test records to protect 5 MB storage limit
delete possessionTasks;
delete bulkOpps;
delete mainOpp;
delete testLead;
delete acc;
delete unit;
delete proj;

System.debug('SUCCESS: Story 3.2 all 5 Record-Triggered Flows + 200-Opportunity bulk update verified and cleaned up!');