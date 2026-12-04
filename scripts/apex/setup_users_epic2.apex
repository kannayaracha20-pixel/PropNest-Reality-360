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

Group finGroup = [SELECT Id FROM Group WHERE DeveloperName = 'Finance_Review' LIMIT 1];
List<GroupMember> existingGm = [SELECT Id FROM GroupMember WHERE GroupId = :finGroup.Id AND UserOrGroupId = :uA.Id];
if (existingGm.isEmpty()) {
    insert new GroupMember(GroupId = finGroup.Id, UserOrGroupId = uA.Id);
}
System.debug('STEP 1 DONE: Roles and Finance_Review group membership updated.');