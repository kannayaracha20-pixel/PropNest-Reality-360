const fs = require('fs'), path = require('path');
const w = (p, c) => { fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, c.trimStart(), 'utf8'); console.log('Created:', p); };

w('propnest_web_to_lead.html', `<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8" /><title>PropNest Realty 360 - Enquiry</title></head>
<body style="font-family:Arial;max-width:460px;margin:40px auto">
<h2>PropNest Realty 360 — Property Enquiry</h2>
<form action="https://webto.salesforce.com/servlet/servlet.WebToLead?encoding=UTF-8" method="POST">
<input type="hidden" name="oid" value="YOUR_15_CHAR_ORG_ID" />
<input type="hidden" name="retURL" value="https://www.salesforce.com" />
<input type="hidden" name="company" value="PropNest Individual Buyer" />
<label>First Name</label><input name="first_name" required /><br/><br/>
<label>Last Name</label><input name="last_name" required /><br/><br/>
<label>Email</label><input name="email" type="email" required /><br/><br/>
<label>Mobile</label><input name="mobile" /><br/><br/>
<label>Country of Residence</label><input name="Country_of_Residence__c" value="India" required /><br/><br/>
<label>Routing State</label><input name="Routing_State__c" value="Telangana" /><br/><br/>
<label>Preferred Configuration</label><select name="Preferred_Configuration__c"><option value="2 BHK">2 BHK</option><option value="3 BHK" selected>3 BHK</option><option value="4 BHK">4 BHK</option></select><br/><br/>
<label>Budget</label><input name="Budget__c" type="number" value="15000000" /><br/><br/>
<button type="submit">Submit Enquiry</button>
</form></body></html>`);

w('scripts/apex/story6_verify.apex', `
Database.DMLOptions dmlOpts = new Database.DMLOptions();
dmlOpts.assignmentRuleHeader.useDefaultRule = true;
dmlOpts.emailHeader.triggerAutoResponseEmail = true;
List<Project__c> projects = [SELECT Id FROM Project__c LIMIT 1];
Id projId = projects.isEmpty() ? null : projects[0].Id;

Lead telanganaLead = new Lead(FirstName='Rohan', LastName='Kulkarni', Company='Individual Buyer', Email='kannayaracha20@gmail.com', MobilePhone='9849011111', Country_of_Residence__c='India', Routing_State__c='Telangana', Preferred_Configuration__c='3 BHK', Budget__c=15000000, Preferred_Project__c=projId);
telanganaLead.setOptions(dmlOpts);

Lead nriLead = new Lead(FirstName='Meera', LastName='Menon', Company='Individual Buyer', Email='kannayaracha20@gmail.com', MobilePhone='9849022222', Country_of_Residence__c='UAE', Routing_State__c='Dubai', Preferred_Configuration__c='4 BHK', Budget__c=25000000, Preferred_Project__c=projId);
nriLead.setOptions(dmlOpts);

insert new List<Lead>{ telanganaLead, nriLead };
for (Lead l : [SELECT Name, Owner.Name, Country_of_Residence__c FROM Lead WHERE Id IN :new List<Id>{ telanganaLead.Id, nriLead.Id }]) {
    System.debug('ROUTED LEAD => ' + l.Name + ' | Owner: ' + l.Owner.Name + ' | Country: ' + l.Country_of_Residence__c);
}

LeadStatus convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
Database.LeadConvert lc = new Database.LeadConvert();
lc.setLeadId(telanganaLead.Id);
lc.setConvertedStatus(convertStatus.MasterLabel);
lc.setOpportunityName('Rohan Kulkarni - 3 BHK Direct');
Database.LeadConvertResult lcr = Database.convertLead(lc);
System.assert(lcr.isSuccess(), 'Lead conversion failed');

Map<String, Schema.RecordTypeInfo> oppRts = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();
if (oppRts.containsKey('Direct_Sale')) {
    update new Opportunity(Id = lcr.getOpportunityId(), RecordTypeId = oppRts.get('Direct_Sale').getRecordTypeId());
}
System.debug('STORY 6 COMPLETE => Opp ID: ' + lcr.getOpportunityId());
`);

w('scripts/apex/story7_setup.apex', `
List<Product2> products = new List<Product2>{
    new Product2(Name='Base Flat Cost', ProductCode='PN-BASE', Family='Real Estate', IsActive=true),
    new Product2(Name='Floor Rise Charge', ProductCode='PN-FLOOR', Family='Real Estate', IsActive=true),
    new Product2(Name='Car Parking', ProductCode='PN-PARK', Family='Amenities', IsActive=true),
    new Product2(Name='Clubhouse Membership', ProductCode='PN-CLUB', Family='Amenities', IsActive=true),
    new Product2(Name='Legal and Registration', ProductCode='PN-LEGAL', Family='Charges', IsActive=true)
};
insert products;

Pricebook2 stdPb = [SELECT Id, IsActive FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
if (!stdPb.IsActive) { stdPb.IsActive = true; update stdPb; }

Map<String, Decimal> stdPrices = new Map<String, Decimal>{ 'PN-BASE'=>12000000, 'PN-FLOOR'=>450000, 'PN-PARK'=>500000, 'PN-CLUB'=>350000, 'PN-LEGAL'=>700000 };
List<PricebookEntry> stdEntries = new List<PricebookEntry>();
for (Product2 p : products) stdEntries.add(new PricebookEntry(Pricebook2Id=stdPb.Id, Product2Id=p.Id, UnitPrice=stdPrices.get(p.ProductCode), IsActive=true));
insert stdEntries;

Pricebook2 cpPb = new Pricebook2(Name='Channel Partner Price Book', Description='Channel Partner Pricing', IsActive=true);
insert cpPb;

List<PricebookEntry> cpEntries = new List<PricebookEntry>();
for (Product2 p : products) cpEntries.add(new PricebookEntry(Pricebook2Id=cpPb.Id, Product2Id=p.Id, UnitPrice=(stdPrices.get(p.ProductCode)*0.98).setScale(2), IsActive=true));
insert cpEntries;

Opportunity opp = [SELECT Id, Name FROM Opportunity ORDER BY CreatedDate DESC LIMIT 1];
opp.Pricebook2Id = stdPb.Id;
update opp;

List<OpportunityLineItem> olis = new List<OpportunityLineItem>();
for (PricebookEntry pbe : stdEntries) olis.add(new OpportunityLineItem(OpportunityId=opp.Id, PricebookEntryId=pbe.Id, Quantity=1, UnitPrice=pbe.UnitPrice));
insert olis;

Quote q = new Quote(Name=opp.Name + ' - PropNest Cost Sheet', OpportunityId=opp.Id, Pricebook2Id=stdPb.Id, Status='Draft', ExpirationDate=Date.today().addDays(15));
insert q;

List<QuoteLineItem> qlis = new List<QuoteLineItem>();
for (PricebookEntry pbe : stdEntries) qlis.add(new QuoteLineItem(QuoteId=q.Id, PricebookEntryId=pbe.Id, Quantity=1, UnitPrice=pbe.UnitPrice));
insert qlis;

opp.SyncedQuoteId = q.Id;
update opp;
System.debug('STORY 7 COMPLETE => Synced Quote ID: ' + q.Id);
`);

w('force-app/main/default/matchingRules/Lead.matchingRule-meta.xml', `<?xml version="1.0" encoding="UTF-8"?>
<MatchingRules xmlns="http://soap.sforce.com/2006/04/metadata">
    <matchingRules>
        <fullName>PropNest_Lead_Email_Mobile_Match</fullName>
        <booleanFilter>1 OR 2</booleanFilter>
        <label>PropNest Lead Email or Mobile Match</label>
        <matchingRuleItems><blankValueBehavior>NullNotAllowed</blankValueBehavior><fieldName>Email</fieldName><matchingMethod>Exact</matchingMethod></matchingRuleItems>
        <matchingRuleItems><blankValueBehavior>NullNotAllowed</blankValueBehavior><fieldName>MobilePhone</fieldName><matchingMethod>Exact</matchingMethod></matchingRuleItems>
        <ruleStatus>Active</ruleStatus>
    </matchingRules>
</MatchingRules>`);

w('force-app/main/default/duplicateRules/Lead.PropNest_Lead_Duplicate_Rule.duplicateRule-meta.xml', `<?xml version="1.0" encoding="UTF-8"?>
<DuplicateRules xmlns="http://soap.sforce.com/2006/04/metadata">
    <duplicateRule>
        <actionOnInsert>Allow</actionOnInsert>
        <actionOnUpdate>Allow</actionOnUpdate>
        <alertText>A Lead with this Email or Mobile Phone already exists.</alertText>
        <duplicateRuleMatchRules>
            <matchRuleSObjectType>Lead</matchRuleSObjectType>
            <matchingRule>PropNest_Lead_Email_Mobile_Match</matchingRule>
            <objectMapping xsi:nil="true" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"/>
        </duplicateRuleMatchRules>
        <isActive>true</isActive>
        <masterLabel>PropNest Lead Duplicate Rule</masterLabel>
        <operationsOnInsert>Alert</operationsOnInsert>
        <operationsOnInsert>Report</operationsOnInsert>
        <operationsOnUpdate>Report</operationsOnUpdate>
        <securityOption>EnforceSharingRules</securityOption>
        <sortOrder>1</sortOrder>
    </duplicateRule>
</DuplicateRules>`);

w('data/projects.csv', [
  'Project_Code__c,Name,City__c,State__c,Status__c,RERA_Number__c',
  'PRJ-HYD-01,PropNest Skyview Towers,Hyderabad,Telangana,Under Construction,P02400005101',
  'PRJ-BLR-02,PropNest Emerald Greens,Bengaluru,Karnataka,Ready to Move,PRM/KA/RERA/1251/446/PR/210510',
  'PRJ-PUN-03,PropNest Crestwood Residences,Pune,Maharashtra,New Launch,P52100048912'
].join('\n'));

const configs = ['2 BHK', '3 BHK', '3 BHK', '4 BHK'], facings = ['East', 'North', 'West', 'North-East'];
const unitRows = ['Unit_Code__c,Name,Project__r.Project_Code__c,Tower__c,Floor__c,Configuration__c,Carpet_Area_SqFt__c,Base_Price__c,Facing__c,Status__c'];
[{ code: 'PRJ-HYD-01', prefix: 'HYD', base: 11500000 }, { code: 'PRJ-BLR-02', prefix: 'BLR', base: 13500000 }, { code: 'PRJ-PUN-03', prefix: 'PUN', base: 10500000 }].forEach(p => {
  for (let i = 1; i <= 40; i++) {
    const fl = Math.ceil(i / 4), fn = fl + '0' + (((i - 1) % 4) + 1), cfg = configs[(i - 1) % 4];
    unitRows.push(p.prefix + '-T1-' + fn + ',T1-' + fn + ',' + p.code + ',Tower 1,' + fl + ',' + cfg + ',' + (cfg==='2 BHK'?1150:cfg==='3 BHK'?1650:2250) + ',' + (p.base + fl*50000 + (cfg==='4 BHK'?4000000:cfg==='3 BHK'?1500000:0)) + ',' + facings[(i - 1) % 4] + ',Available');
  }
});
w('data/units.csv', unitRows.join('\n'));

const states = ['Telangana', 'Karnataka', 'Maharashtra', 'Telangana', 'NRI'];
const leadRows = ['FirstName,LastName,Company,Email,MobilePhone,Country_of_Residence__c,Routing_State__c,Preferred_Configuration__c,Budget__c,LeadSource'];
for (let i = 1; i <= 100; i++) {
  const sIdx = i > 95 ? i - 95 : i, st = states[(sIdx - 1) % 5];
  leadRows.push('Buyer' + i + ',Lead' + sIdx + ',Individual Buyer,buyer' + sIdx + '@propnesttest.com,980000' + String(sIdx).padStart(4, '0') + ',' + (st==='NRI'?'USA':'India') + ',' + (st==='NRI'?'Texas':st) + ',' + configs[(sIdx - 1) % 4] + ',' + (11000000 + sIdx*100000) + ',Web');
}
w('data/leads.csv', leadRows.join('\n'));
