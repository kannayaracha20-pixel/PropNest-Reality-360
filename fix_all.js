const fs = require('fs');

// 1. Fix DuplicateRule XML (<DuplicateRule> root)
fs.writeFileSync('force-app/main/default/duplicateRules/Lead.PropNest_Lead_Duplicate_Rule.duplicateRule-meta.xml',
`<?xml version="1.0" encoding="UTF-8"?>
<DuplicateRule xmlns="http://soap.sforce.com/2006/04/metadata" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
    <actionOnInsert>Allow</actionOnInsert>
    <actionOnUpdate>Allow</actionOnUpdate>
    <alertText>A Lead with this Email or Mobile Phone already exists.</alertText>
    <duplicateRuleMatchRules>
        <matchRuleSObjectType>Lead</matchRuleSObjectType>
        <matchingRule>PropNest_Lead_Email_Mobile_Match</matchingRule>
        <objectMapping xsi:nil="true"/>
    </duplicateRuleMatchRules>
    <isActive>true</isActive>
    <masterLabel>PropNest Lead Duplicate Rule</masterLabel>
    <operationsOnInsert>Alert</operationsOnInsert>
    <operationsOnInsert>Report</operationsOnInsert>
    <operationsOnUpdate>Report</operationsOnUpdate>
    <securityOption>EnforceSharingRules</securityOption>
    <sortOrder>1</sortOrder>
</DuplicateRule>`, 'utf8');

// 2. Fix Preferred_Configuration__c values in story6_verify.apex ('3BHK', '4BHK')
let s6 = fs.readFileSync('scripts/apex/story6_verify.apex', 'utf8');
s6 = s6.replace(/'3 BHK'/g, "'3BHK'").replace(/'4 BHK'/g, "'4BHK'");
fs.writeFileSync('scripts/apex/story6_verify.apex', s6, 'utf8');

// 3. Generate Projects CSV matching exact Project__c fields + CRLF
const projects = [
  'RERA_Registration_Number__c,Name,Country__c,State__c,Status__c,Base_Rate_per_Sq_Ft__c,Floor_Rise_per_Sq_Ft__c',
  'P02400005101,PropNest Skyview Towers,India,Telangana,Under Construction,7500,50',
  'PRM/KA/RERA/1251/446/PR/210510,PropNest Emerald Greens,India,Karnataka,Ready to Move,8800,60',
  'P52100048912,PropNest Crestwood Residences,India,Maharashtra,New Launch,7200,45'
];
fs.writeFileSync('data/projects.csv', projects.join('\r\n') + '\r\n', 'utf8');

// 4. Generate 120 Units CSV matching exact Unit__c fields + CRLF
const configs = ['2BHK', '3BHK', '3BHK', '4BHK'];
const facings = ['East', 'North', 'West', 'North-East'];
const unitRows = ['Unit_Code__c,Name,Project__r.RERA_Registration_Number__c,Tower__c,Floor__c,Configuration__c,Carpet_Area_in_sq_ft__c,Facing__c,Status__c'];
const projMeta = [
  { rera: 'P02400005101', prefix: 'HYD' },
  { rera: 'PRM/KA/RERA/1251/446/PR/210510', prefix: 'BLR' },
  { rera: 'P52100048912', prefix: 'PUN' }
];
projMeta.forEach(p => {
  for (let i = 1; i <= 40; i++) {
    const fl = Math.ceil(i / 4);
    const fn = fl + '0' + (((i - 1) % 4) + 1);
    const cfg = configs[(i - 1) % 4];
    const area = cfg === '2BHK' ? 1150 : cfg === '3BHK' ? 1650 : 2250;
    unitRows.push(`${p.prefix}-T1-${fn},T1-${fn},${p.rera},Tower 1,${fl},${cfg},${area},${facings[(i - 1) % 4]},Available`);
  }
});
fs.writeFileSync('data/units.csv', unitRows.join('\r\n') + '\r\n', 'utf8');

// 5. Generate 100 Leads CSV matching exact Lead picklists + CRLF
const states = ['Telangana', 'Karnataka', 'Maharashtra', 'Telangana', 'NRI'];
const leadRows = ['FirstName,LastName,Company,Email,MobilePhone,Country_of_Residence__c,Routing_State__c,Preferred_Configuration__c,Budget__c,LeadSource'];
for (let i = 1; i <= 100; i++) {
  const sIdx = i > 95 ? i - 95 : i;
  const st = states[(sIdx - 1) % 5];
  leadRows.push(`Buyer${i},Lead${sIdx},Individual Buyer,buyer${sIdx}@propnesttest.com,980000${String(sIdx).padStart(4, '0')},${st === 'NRI' ? 'USA' : 'India'},${st === 'NRI' ? 'Texas' : st},${configs[(sIdx - 1) % 4]},${11000000 + sIdx * 100000},Web`);
}
fs.writeFileSync('data/leads.csv', leadRows.join('\r\n') + '\r\n', 'utf8');
console.log('Updated XML, Apex, and CRLF CSVs!');
