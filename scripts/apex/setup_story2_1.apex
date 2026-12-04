Profile pBase = [SELECT Id FROM Profile WHERE Name = 'PropNest Base' LIMIT 1];
Profile pPlat = [SELECT Id FROM Profile WHERE Name = 'PropNest Platform Base' LIMIT 1];
String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-','').left(5);

User uA = new User(
    FirstName = 'Test User', LastName = 'A', Alias = 'tusera',
    Email = 'kannayaracha20+usera@gmail.com',
    Username = 'testusera.' + suffix + '@propnest360.com',
    ProfileId = pBase.Id, TimeZoneSidKey = 'Asia/Kolkata',
    LocaleSidKey = 'en_IN', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US',
    UserPermissionsSFContentUser = false
);
User uB = new User(
    FirstName = 'Test User', LastName = 'B', Alias = 'tuserb',
    Email = 'kannayaracha20+userb@gmail.com',
    Username = 'testuserb.' + suffix + '@propnest360.com',
    ProfileId = pPlat.Id, TimeZoneSidKey = 'Asia/Kolkata',
    LocaleSidKey = 'en_IN', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US',
    UserPermissionsSFContentUser = false
);
User uC = new User(
    FirstName = 'Test User', LastName = 'C', Alias = 'tuserc',
    Email = 'kannayaracha20+userc@gmail.com',
    Username = 'testuserc.' + suffix + '@propnest360.com',
    ProfileId = pPlat.Id, TimeZoneSidKey = 'Asia/Kolkata',
    LocaleSidKey = 'en_IN', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US',
    UserPermissionsSFContentUser = false
);
insert new List<User>{ uA, uB, uC };

PermissionSetGroup psgMgr = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'Sales_Manager' LIMIT 1];
PermissionSet psSvc = [SELECT Id FROM PermissionSet WHERE Name = 'Site_Visit_Coordination' LIMIT 1];
PermissionSet psInv = [SELECT Id FROM PermissionSet WHERE Name = 'Inventory_Management' LIMIT 1];

insert new List<PermissionSetAssignment>{
    new PermissionSetAssignment(AssigneeId = uA.Id, PermissionSetGroupId = psgMgr.Id),
    new PermissionSetAssignment(AssigneeId = uB.Id, PermissionSetId = psSvc.Id),
    new PermissionSetAssignment(AssigneeId = uC.Id, PermissionSetId = psInv.Id)
};

PermissionSet platProfilePs = [SELECT Id FROM PermissionSet WHERE ProfileId = :pPlat.Id LIMIT 1];
PermissionSet baseProfilePs = [SELECT Id FROM PermissionSet WHERE ProfileId = :pBase.Id LIMIT 1];
List<FieldPermissions> fps = [
    SELECT Id FROM FieldPermissions
    WHERE ParentId IN (:platProfilePs.Id, :baseProfilePs.Id)
    AND Field IN ('Unit__c.List_Price__c', 'Project__c.Base_Rate_per_Sq_Ft__c', 'Project__c.Floor_Rise_per_Sq_Ft__c', 'Account.Commission__c', 'Opportunity.Commission__c')
];
if (!fps.isEmpty()) delete fps;

System.debug('SUCCESS: Created Users A, B, C and enforced exact FLS matrix!');