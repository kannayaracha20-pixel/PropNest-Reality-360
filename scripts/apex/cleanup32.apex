delete [SELECT Id FROM Task WHERE Subject = 'Issue possession letter'];
delete [SELECT Id FROM Opportunity WHERE Name LIKE 'Bulk Test Buyer%' OR Name LIKE 'Bulk Opp %'];
delete [SELECT Id FROM Lead WHERE Company = 'PropNest Test Lead'];
delete [SELECT Id FROM Account WHERE Name = 'Bulk Test Buyer'];
delete [SELECT Id FROM Unit__c WHERE Unit_Code__c = 'BLK32-A101'];
delete [SELECT Id FROM Project__c WHERE RERA_Registration_Number__c = 'RERA-BULK-32-TEST'];
System.debug('Cleanup complete.');