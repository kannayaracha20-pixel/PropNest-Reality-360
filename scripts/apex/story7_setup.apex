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
