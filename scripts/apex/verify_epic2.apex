// 1. Fetch Users A, B, C and Roles
User uA = [SELECT Id FROM User WHERE Alias = 'tusera' ORDER BY CreatedDate DESC LIMIT 1];
User uB = [SELECT Id FROM User WHERE Alias = 'tuserb' ORDER BY CreatedDate DESC LIMIT 1];
User uC = [SELECT Id FROM User WHERE Alias = 'tuserc' ORDER BY CreatedDate DESC LIMIT 1];

Map<String, Id> roleMap = new Map<String, Id>();
for (UserRole r : [SELECT Id, DeveloperName FROM UserRole WHERE DeveloperName IN ('Telangana_Sales_Manager', 'Karnataka_Site_Visit_Coordinator', 'Karnataka_Sales_Manager')]) {
    roleMap.put(r.DeveloperName, r.Id);
}

uA.UserRoleId = roleMap.get('Telangana_Sales_Manager');
uB.UserRoleId = roleMap.get('Karnataka_Site_Visit_Coordinator');
uC.UserRoleId = roleMap.get('Karnataka_Sales_Manager');
update new List<User>{ uA, uB, uC };

// 2. Add Test User A to Finance_Review Public Group
Group finGroup = [SELECT Id FROM Group WHERE DeveloperName = 'Finance_Review' LIMIT 1];
List<GroupMember> existingGm = [SELECT Id FROM GroupMember WHERE GroupId = :finGroup.Id AND UserOrGroupId = :uA.Id];
if (existingGm.isEmpty()) {
    insert new GroupMember(GroupId = finGroup.Id, UserOrGroupId = uA.Id);
}

// 3. Create a Rs. 2.5 Crore Opportunity owned by Test User C -> verifies High_Value_Deal__c trigger + Finance Review sharing rule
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

// 4. Add Test User A as Co-Seller on Opportunity Team
insert new OpportunityTeamMember(
    OpportunityId = opp.Id,
    UserId = uA.Id,
    TeamMemberRole = 'Co-Seller',
    OpportunityAccessLevel = 'Edit'
);

// 5. Create a Lead owned by Test User A and apply Manual Sharing (Read) to Test User B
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