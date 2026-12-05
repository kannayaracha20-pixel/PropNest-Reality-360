@IsTest
public class TestDataFactory {
    public static Project__c createProject(String name, String rera, String status, Boolean doInsert) {
        Project__c p = new Project__c(
            Name = name,
            RERA_Registration_Number__c = rera,
            Country__c = 'India',
            State__c = 'Telangana',
            Status__c = status,
            Base_Rate_per_Sq_Ft__c = 6000,
            Floor_Rise_per_Sq_Ft__c = 50,
            Launch_Date__c = Date.today().addMonths(-3),
            Possession_Date__c = Date.today().addMonths(18)
        );
        if (doInsert) { insert p; }
        return p;
    }

    public static Unit__c createUnit(Id projectId, String code, String facing, Decimal area, Boolean doInsert) {
        Unit__c u = new Unit__c(
            Project__c = projectId,
            Unit_Code__c = code,
            Tower__c = 'Tower A',
            Floor__c = 2,
            Configuration__c = '2BHK',
            Carpet_Area_in_sq_ft__c = area,
            Facing__c = facing,
            Status__c = 'Available'
        );
        if (doInsert) { insert u; }
        return u;
    }

    public static User createPlatformTestUser(String aliasPrefix) {
        List<Profile> profiles = [
            SELECT Id FROM Profile
            WHERE Name IN ('Standard Platform User', 'Salesforce Platform', 'Minimum Access - Salesforce', 'Standard User')
            ORDER BY Name ASC LIMIT 1
        ];
        String uniq = String.valueOf(Crypto.getRandomInteger()).replace('-', '');
        User u = new User(
            FirstName = 'Test',
            LastName = 'Coordinator',
            Email = aliasPrefix + uniq + '@propnesttest.example.com',
            Username = aliasPrefix + uniq + '@propnesttest.example.com',
            Alias = aliasPrefix.left(4) + uniq.left(4),
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = profiles[0].Id
        );
        insert u;
        return u;
    }
}