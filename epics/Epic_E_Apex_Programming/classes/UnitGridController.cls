public with sharing class UnitGridController {
    public class TowerWrapper {
        @AuraEnabled public String towerName;
        @AuraEnabled public List<FloorWrapper> floors;

        public TowerWrapper(String towerName) {
            this.towerName = towerName;
            this.floors = new List<FloorWrapper>();
        }
    }

    public class FloorWrapper implements Comparable {
        @AuraEnabled public Integer floorNumber;
        @AuraEnabled public String floorLabel;
        @AuraEnabled public List<UnitWrapper> units;

        public FloorWrapper(Integer floorNumber) {
            this.floorNumber = floorNumber;
            this.floorLabel = 'Floor ' + String.valueOf(floorNumber);
            this.units = new List<UnitWrapper>();
        }

        public Integer compareTo(Object compareToObj) {
            FloorWrapper other = (FloorWrapper) compareToObj;
            // Top floor first (descending order)
            if (this.floorNumber == other.floorNumber) {
                return 0;
            }
            return (this.floorNumber > other.floorNumber) ? -1 : 1;
        }
    }

    public class UnitWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String unitCode;
        @AuraEnabled public String tower;
        @AuraEnabled public Integer floor;
        @AuraEnabled public String configuration;
        @AuraEnabled public String facing;
        @AuraEnabled public Decimal carpetArea;
        @AuraEnabled public Decimal listPrice;
        @AuraEnabled public String status;
        @AuraEnabled public Datetime blockedUntil;
        @AuraEnabled public Boolean isAvailable;

        public UnitWrapper(Unit__c u) {
            this.id = u.Id;
            this.unitCode = u.Unit_Code__c;
            this.tower = String.isNotBlank(u.Tower__c) ? u.Tower__c : 'Main Tower';
            this.floor = u.Floor__c != null ? Integer.valueOf(u.Floor__c) : 0;
            this.configuration = u.Configuration__c;
            this.facing = u.Facing__c;
            this.carpetArea = u.Carpet_Area_in_sq_ft__c;
            this.listPrice = u.List_Price__c;
            this.status = String.isNotBlank(u.Status__c) ? u.Status__c : 'Available';
            this.blockedUntil = u.Blocked_Until__c;
            this.isAvailable = (this.status == 'Available');
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<TowerWrapper> getUnits(Id projectId) {
        if (projectId == null) {
            return new List<TowerWrapper>();
        }

        List<Unit__c> unitRecords = [
            SELECT Id, Name, Unit_Code__c, Tower__c, Floor__c, Configuration__c,
                   Facing__c, Carpet_Area_in_sq_ft__c, List_Price__c, Status__c, Blocked_Until__c
            FROM Unit__c
            WHERE Project__c = :projectId
            WITH USER_MODE
            ORDER BY Tower__c ASC, Floor__c DESC, Unit_Code__c ASC
        ];

        Map<String, Map<Integer, FloorWrapper>> towerFloorMap = new Map<String, Map<Integer, FloorWrapper>>();
        List<String> towerOrder = new List<String>();

        for (Unit__c u : unitRecords) {
            UnitWrapper uw = new UnitWrapper(u);
            if (!towerFloorMap.containsKey(uw.tower)) {
                towerFloorMap.put(uw.tower, new Map<Integer, FloorWrapper>());
                towerOrder.add(uw.tower);
            }
            Map<Integer, FloorWrapper> floorsForTower = towerFloorMap.get(uw.tower);
            if (!floorsForTower.containsKey(uw.floor)) {
                floorsForTower.put(uw.floor, new FloorWrapper(uw.floor));
            }
            floorsForTower.get(uw.floor).units.add(uw);
        }

        List<TowerWrapper> result = new List<TowerWrapper>();
        for (String towerName : towerOrder) {
            TowerWrapper tw = new TowerWrapper(towerName);
            List<FloorWrapper> sortedFloors = towerFloorMap.get(towerName).values();
            sortedFloors.sort(); // Top floor first
            tw.floors = sortedFloors;
            result.add(tw);
        }
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getOpenOpportunities(Id projectId) {
        if (projectId == null) {
            return new List<Opportunity>();
        }
        return [
            SELECT Id, Name, StageName, Account.Name, Unit__c
            FROM Opportunity
            WHERE Project__c = :projectId
              AND IsClosed = false
              AND OwnerId = :UserInfo.getUserId()
            WITH USER_MODE
            ORDER BY LastModifiedDate DESC
            LIMIT 50
        ];
    }

    @AuraEnabled
    public static void holdUnitForOpportunity(Id unitId, Id opportunityId) {
        if (unitId == null || opportunityId == null) {
            throw new AuraHandledException('Both a Unit and an Open Opportunity must be selected.');
        }
        try {
            Opportunity existingOpp = [
                SELECT Id, StageName
                FROM Opportunity
                WHERE Id = :opportunityId
                WITH USER_MODE
                LIMIT 1
            ];
            Opportunity oppToUpdate = new Opportunity(
                Id = opportunityId,
                Unit__c = unitId
            );
            if (existingOpp.StageName == 'Prospecting' || existingOpp.StageName == 'Qualification' || existingOpp.StageName == 'Site Visit') {
                oppToUpdate.StageName = 'Negotiation';
            }
            update as user oppToUpdate;
        } catch (DmlException dmle) {
            String msg = dmle.getNumDml() > 0 ? dmle.getDmlMessage(0) : dmle.getMessage();
            throw new AuraHandledException(msg);
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
}