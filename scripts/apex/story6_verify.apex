Database.DMLOptions dmlOpts = new Database.DMLOptions();
dmlOpts.DuplicateRuleHeader.allowSave = true;
dmlOpts.assignmentRuleHeader.useDefaultRule = true;
dmlOpts.emailHeader.triggerAutoResponseEmail = true;
List<Project__c> projects = [SELECT Id FROM Project__c LIMIT 1];
Id projId = projects.isEmpty() ? null : projects[0].Id;

Lead telanganaLead = new Lead(FirstName='Rohan', LastName='Kulkarni', Company='Individual Buyer', Email='kannayaracha20@gmail.com', MobilePhone='9849011111', Country_of_Residence__c='India', Routing_State__c='Telangana', Preferred_Configuration__c='3BHK', Budget__c=15000000, Preferred_Project__c=projId);
telanganaLead.setOptions(dmlOpts);

Lead nriLead = new Lead(FirstName='Meera', LastName='Menon', Company='Individual Buyer', Email='kannayaracha20@gmail.com', MobilePhone='9849022222', Country_of_Residence__c='United Arab Emirates', Routing_State__c='Dubai', Preferred_Configuration__c='4BHK', Budget__c=25000000, Preferred_Project__c=projId);
nriLead.setOptions(dmlOpts);

Database.insert(new List<Lead>{ telanganaLead, nriLead }, dmlOpts);
for (Lead l : [SELECT Name, Owner.Name, Country_of_Residence__c FROM Lead WHERE Id IN :new List<Id>{ telanganaLead.Id, nriLead.Id }]) {
    System.debug('ROUTED LEAD => ' + l.Name + ' | Owner: ' + l.Owner.Name + ' | Country: ' + l.Country_of_Residence__c);
}

LeadStatus convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
Database.LeadConvert lc = new Database.LeadConvert();
lc.setLeadId(telanganaLead.Id);
lc.setOwnerId(UserInfo.getUserId());
lc.setConvertedStatus(convertStatus.MasterLabel);
lc.setOpportunityName('Rohan Kulkarni - 3 BHK Direct');
Database.LeadConvertResult lcr = Database.convertLead(lc);
System.assert(lcr.isSuccess(), 'Lead conversion failed');

Map<String, Schema.RecordTypeInfo> oppRts = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();
if (oppRts.containsKey('Direct_Sale')) {
    update new Opportunity(Id = lcr.getOpportunityId(), RecordTypeId = oppRts.get('Direct_Sale').getRecordTypeId());
}
System.debug('STORY 6 COMPLETE => Opp ID: ' + lcr.getOpportunityId());
