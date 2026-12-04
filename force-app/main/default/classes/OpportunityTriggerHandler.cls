public class OpportunityTriggerHandler extends TriggerHandler {
    private static final Set<String> BOOKED_OR_LATER_STAGES = new Set<String>{
        'Booking',
        'Agreement',
        'Registration',
        'Closed Won'
    };

    private static Set<Id> processedUpdateIds = new Set<Id>();

    @TestVisible
    private static void resetRecursionGuard() {
        processedUpdateIds.clear();
    }

    protected override Boolean isBypassed() {
        if (super.isBypassed()) {
            return true;
        }
        PropNest_Trigger_Settings__c settings = PropNest_Trigger_Settings__c.getInstance();
        return settings != null && settings.Disable_Opportunity_Trigger__c == true;
    }

    protected override void beforeInsert() {
        List<Opportunity> newList = (List<Opportunity>) Trigger.new;
        guardAgainstDoubleBooking(newList, null);
        applyPricingAndHighValue(newList, null);
    }

    protected override void beforeUpdate() {
        List<Opportunity> newList = (List<Opportunity>) Trigger.new;
        Map<Id, Opportunity> oldMap = (Map<Id, Opportunity>) Trigger.oldMap;

        List<Opportunity> eligibleOpps = new List<Opportunity>();
        for (Opportunity opp : newList) {
            if (!processedUpdateIds.contains(opp.Id)) {
                processedUpdateIds.add(opp.Id);
                eligibleOpps.add(opp);
            }
        }
        if (eligibleOpps.isEmpty()) {
            return;
        }

        guardAgainstDoubleBooking(eligibleOpps, oldMap);
        applyPricingAndHighValue(eligibleOpps, oldMap);
    }

    private void guardAgainstDoubleBooking(List<Opportunity> opps, Map<Id, Opportunity> oldMap) {
        Set<Id> candidateUnitIds = new Set<Id>();
        List<Opportunity> bookingOpps = new List<Opportunity>();

        for (Opportunity opp : opps) {
            if (opp.Unit__c != null && BOOKED_OR_LATER_STAGES.contains(opp.StageName)) {
                candidateUnitIds.add(opp.Unit__c);
                bookingOpps.add(opp);
            }
        }

        if (bookingOpps.isEmpty()) {
            return;
        }

        Set<Id> excludeOppIds = new Set<Id>();
        if (oldMap != null) {
            excludeOppIds.addAll(oldMap.keySet());
        }

        // Single SOQL query into a Map per transaction
        Map<Id, Opportunity> dbBookedByUnit = new Map<Id, Opportunity>();
        for (Opportunity existing : [
            SELECT Id, Name, Unit__c, StageName
            FROM Opportunity
            WHERE Unit__c IN :candidateUnitIds
              AND StageName IN :BOOKED_OR_LATER_STAGES
              AND IsClosed = false
              AND Id NOT IN :excludeOppIds
        ]) {
            if (!dbBookedByUnit.containsKey(existing.Unit__c)) {
                dbBookedByUnit.put(existing.Unit__c, existing);
            }
        }

        // Also guard against two Opportunities in the same batch booking the same Unit
        Map<Id, Opportunity> batchBookedByUnit = new Map<Id, Opportunity>();
        for (Opportunity opp : bookingOpps) {
            if (dbBookedByUnit.containsKey(opp.Unit__c)) {
                Opportunity conflict = dbBookedByUnit.get(opp.Unit__c);
                opp.addError('Unit is already booked on ' + conflict.Name + ' (' + conflict.StageName + ').');
            } else if (batchBookedByUnit.containsKey(opp.Unit__c)) {
                Opportunity batchConflict = batchBookedByUnit.get(opp.Unit__c);
                opp.addError('Unit is already booked on ' + batchConflict.Name + ' in the same batch.');
            } else {
                batchBookedByUnit.put(opp.Unit__c, opp);
            }
        }
    }

    private void applyPricingAndHighValue(List<Opportunity> opps, Map<Id, Opportunity> oldMap) {
        Set<Id> unitIdsToLoad = new Set<Id>();
        List<Opportunity> oppsNeedingPricing = new List<Opportunity>();

        for (Opportunity opp : opps) {
            if (opp.Unit__c == null) {
                if (oldMap != null && oldMap.get(opp.Id).Unit__c != null) {
                    opp.Final_Price__c = null;
                }
                updateHighValueFlag(opp);
                continue;
            }

            Boolean needsRecalc = false;
            if (oldMap == null) {
                needsRecalc = true;
            } else {
                Opportunity oldOpp = oldMap.get(opp.Id);
                if (opp.Unit__c != oldOpp.Unit__c ||
                    opp.Discount__c != oldOpp.Discount__c ||
                    opp.Discount_Approved__c != oldOpp.Discount_Approved__c ||
                    opp.Final_Price__c == null) {
                    needsRecalc = true;
                }
            }

            if (needsRecalc) {
                unitIdsToLoad.add(opp.Unit__c);
                oppsNeedingPricing.add(opp);
            } else {
                updateHighValueFlag(opp);
            }
        }

        if (!unitIdsToLoad.isEmpty()) {
            // Single SOQL query into a Map for Units and parent Projects
            Map<Id, Unit__c> unitMap = new Map<Id, Unit__c>([
                SELECT Id, Name, Unit_Code__c, Facing__c, List_Price__c, Project__c,
                       Project__r.Id, Project__r.Name, Project__r.Status__c
                FROM Unit__c
                WHERE Id IN :unitIdsToLoad
            ]);

            for (Opportunity opp : oppsNeedingPricing) {
                Unit__c unitRec = unitMap.get(opp.Unit__c);
                if (unitRec != null) {
                    PricingContext ctx = new PricingContext(unitRec, unitRec.Project__r, opp);
                    PricingEngine.PricingBreakdown breakdown = PricingEngine.calculate(ctx);
                    opp.Final_Price__c = breakdown.finalPrice;
                }
                updateHighValueFlag(opp);
            }
        }
    }

    private void updateHighValueFlag(Opportunity opp) {
        opp.High_Value_Deal__c =
            (opp.Amount != null && opp.Amount >= 20000000) ||
            (opp.Final_Price__c != null && opp.Final_Price__c >= 20000000);
    }
}