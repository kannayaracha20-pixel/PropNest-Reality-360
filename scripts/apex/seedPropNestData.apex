// PropNest Realty 360 — Sample Seed Data Script (Run via: sf apex run --file scripts/apex/seedPropNestData.apex)
Project__c proj = new Project__c(
    Name = 'PropNest Skyline',
    RERA_Registration_Number__c = 'P02400009999',
    Status__c = 'Under Construction',
    Base_Rate_per_Sq_Ft__c = 6500,
    Floor_Rise_per_Sq_Ft__c = 50,
    State__c = 'Telangana',
    Country__c = 'India'
);
upsert proj RERA_Registration_Number__c;

List<Unit__c> units = new List<Unit__c>{
    new Unit__c(Project__c = proj.Id, Tower__c = 'Tower A', Floor__c = 5, Unit_Code__c = 'SKY-A-501', Configuration__c = '3BHK', Facing__c = 'Lake', Carpet_Area_in_sq_ft__c = 1650, Status__c = 'Available'),
    new Unit__c(Project__c = proj.Id, Tower__c = 'Tower A', Floor__c = 5, Unit_Code__c = 'SKY-A-502', Configuration__c = '2BHK', Facing__c = 'East', Carpet_Area_in_sq_ft__c = 1200, Status__c = 'Available'),
    new Unit__c(Project__c = proj.Id, Tower__c = 'Tower A', Floor__c = 4, Unit_Code__c = 'SKY-A-401', Configuration__c = '3BHK', Facing__c = 'Park', Carpet_Area_in_sq_ft__c = 1650, Status__c = 'Available')
};
upsert units Unit_Code__c;
System.debug('Seeded PropNest Skyline and 3 sample units successfully.');