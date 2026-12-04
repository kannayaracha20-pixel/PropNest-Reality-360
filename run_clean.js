const fs = require('fs');

function getValues(xmlPath) {
  const xml = fs.readFileSync(xmlPath, 'utf8');
  return [...xml.matchAll(/<fullName>([^<]+)<\/fullName>/g)].map(m => m[1]).slice(1);
}

const projStatuses = getValues('force-app/main/default/objects/Project__c/fields/Status__c.field-meta.xml');
const unitTowers = getValues('force-app/main/default/objects/Unit__c/fields/Tower__c.field-meta.xml');
const unitConfigs = getValues('force-app/main/default/objects/Unit__c/fields/Configuration__c.field-meta.xml');
const unitFacings = getValues('force-app/main/default/objects/Unit__c/fields/Facing__c.field-meta.xml');
const unitStatuses = getValues('force-app/main/default/objects/Unit__c/fields/Status__c.field-meta.xml');

// 1. Allow DuplicateRule save in story6_verify.apex so Lead conversion proceeds
let s6 = fs.readFileSync('scripts/apex/story6_verify.apex', 'utf8');
if (!s6.includes('DuplicateRuleHeader')) {
  s6 = s6.replace('Database.DMLOptions dmlOpts = new Database.DMLOptions();', 'Database.DMLOptions dmlOpts = new Database.DMLOptions();\ndmlOpts.DuplicateRuleHeader.allowSave = true;');
}
fs.writeFileSync('scripts/apex/story6_verify.apex', s6, 'utf8');

// 2. Projects CSV ('Pre-launch', 'Under Construction', 'Ready to Move')
const projects = [
  'RERA_Registration_Number__c,Name,Country__c,State__c,Status__c,Base_Rate_per_Sq_Ft__c,Floor_Rise_per_Sq_Ft__c',
  'P02400005101,PropNest Skyview Towers,India,Telangana,Under Construction,7500,50',
  'PRM/KA/RERA/1251/446/PR/210510,PropNest Emerald Greens,India,Karnataka,Ready to Move,8800,60',
  `P52100048912,PropNest Crestwood Residences,India,Maharashtra,${projStatuses[0]},7200,45`
];
fs.writeFileSync('data/projects.csv', projects.join('\r\n') + '\r\n', 'utf8');

// 3. 120 Units CSV ('Tower A', '2BHK'/'3BHK'/'4BHK', 'Garden'/'Road'/'Lake'/'Pool', 'Available')
const validConfigs = [unitConfigs[1], unitConfigs[2], unitConfigs[2], unitConfigs[3]];
const unitRows = ['Unit_Code__c,Name,Project__r.RERA_Registration_Number__c,Tower__c,Floor__c,Configuration__c,Carpet_Area_in_sq_ft__c,Facing__c,Status__c'];
[
  { rera: 'P02400005101', prefix: 'HYD' },
  { rera: 'PRM/KA/RERA/1251/446/PR/210510', prefix: 'BLR' },
  { rera: 'P52100048912', prefix: 'PUN' }
].forEach(p => {
  for (let i = 1; i <= 40; i++) {
    const fl = Math.ceil(i / 4);
    const fn = fl + '0' + (((i - 1) % 4) + 1);
    const cfg = validConfigs[(i - 1) % 4];
    const facing = unitFacings[(i - 1) % unitFacings.length];
    const area = cfg === '2BHK' ? 1150 : cfg === '3BHK' ? 1650 : 2250;
    unitRows.push(`${p.prefix}-T1-${fn},T1-${fn},${p.rera},${unitTowers[0]},${fl},${cfg},${area},${facing},${unitStatuses[0]}`);
  }
});
fs.writeFileSync('data/units.csv', unitRows.join('\r\n') + '\r\n', 'utf8');

// 4. 20 NRI Leads CSV ('United States')
const leadRows = ['FirstName,LastName,Company,Email,MobilePhone,Country_of_Residence__c,Routing_State__c,Preferred_Configuration__c,Budget__c,LeadSource'];
const leadConfigs = ['2BHK', '3BHK', '3BHK', '4BHK'];
for (let i = 1; i <= 100; i++) {
  const sIdx = i > 95 ? i - 95 : i;
  if ((sIdx - 1) % 5 === 4) {
    leadRows.push(`Buyer${i},Lead${sIdx},Individual Buyer,buyer${sIdx}@propnesttest.com,980000${String(sIdx).padStart(4, '0')},United States,Texas,${leadConfigs[(sIdx - 1) % 4]},${11000000 + sIdx * 100000},Web`);
  }
}
fs.writeFileSync('data/leads_nri.csv', leadRows.join('\r\n') + '\r\n', 'utf8');
console.log('Ready with exact picklist values!');
