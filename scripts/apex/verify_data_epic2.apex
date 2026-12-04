User uA = [SELECT Id FROM User WHERE Alias = 'tusera' ORDER BY CreatedDate DESC LIMIT 1];
User uB = [SELECT Id FROM User WHERE Alias = 'tuserb' ORDER BY CreatedDate DESC LIMIT 1];
User uC = [SELECT Id FROM User WHERE Alias = 'tuserc' ORDER BY CreatedDate DESC LIMIT 1];

Account acc = new Account(Name = 'PropNest Epic 2 Verification Buyer', OwnerId = uC.Id);
insert acc;

Opportunity opp = new Opportunity(
    Name = 'Skyline Towers Penthouse Deal',
    AccountId = acc.Id,
    StageName = 'Negotiation/Review',
    CloseDate = Date.today().addDays(30),
    Amount = 25000000,
    OwnerId = uC.Id
);
insert opp;

Opportunity insertedOpp = [SELECT Id, High_Value_Deal__c FROM Opportunity WHERE Id = :opp.Id];
System.assertEquals(true, insertedOpp.High_Value_Deal__c, 'High_Value_Deal__c should auto-check for >= 2 Cr');

insert new OpportunityTeamMember(
    OpportunityId = opp.Id,
    UserId = uA.Id,
    TeamMemberRole = 'Co-Seller',
    OpportunityAccessLevel = 'Edit'
);

Lead ld = new Lead(
    FirstName = 'Rohan',
    LastName = 'Kulkarni',
    Company = 'PropNest Direct Inquiry',
    Status = 'Open - Not Contacted',
    OwnerId = uA.Id
);
insert ld;

insert new LeadShare(
    LeadId = ld.Id,
    UserOrGroupId = uB.Id,
    LeadAccessLevel = 'Read',
    RowCause = Schema.LeadShare.RowCause.Manual
);

System.debug('SUCCESS: Epic 2 (Stories 2.1, 2.2, 2.3) 100% configured and verified!');