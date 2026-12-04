public class PricingEngine {
    public class RuleLineItem {
        @AuraEnabled public String ruleName;
        @AuraEnabled public Decimal orderNumber;
        @AuraEnabled public Decimal priceBefore;
        @AuraEnabled public Decimal priceAfter;
        @AuraEnabled public Decimal deltaAmount;
        @AuraEnabled public Boolean applied;

        public RuleLineItem(String ruleName, Decimal orderNumber, Decimal priceBefore, Decimal priceAfter) {
            this.ruleName = ruleName;
            this.orderNumber = orderNumber;
            this.priceBefore = priceBefore;
            this.priceAfter = priceAfter;
            this.deltaAmount = (priceAfter != null && priceBefore != null) ? (priceAfter - priceBefore) : 0;
            this.applied = (this.deltaAmount != 0);
        }
    }

    public class PricingBreakdown {
        @AuraEnabled public Decimal baseListPrice;
        @AuraEnabled public Decimal finalPrice;
        @AuraEnabled public List<RuleLineItem> lines;

        public PricingBreakdown(Decimal baseListPrice) {
            this.baseListPrice = baseListPrice;
            this.finalPrice = baseListPrice;
            this.lines = new List<RuleLineItem>();
        }
    }

    @TestVisible
    private static List<Price_Rule__mdt> mockRules;

    public static List<Price_Rule__mdt> getActiveRules() {
        if (Test.isRunningTest() && mockRules != null) {
            return mockRules;
        }
        return [
            SELECT DeveloperName, MasterLabel, Order__c, Percentage__c, Is_Active__c, Rule_Type__c, Condition_Key__c
            FROM Price_Rule__mdt
            WHERE Is_Active__c = true
            ORDER BY Order__c ASC
        ];
    }

    private static IPricingRule instantiateRule(Price_Rule__mdt meta) {
        if (meta.Rule_Type__c == 'LocationPremium') {
            return new LocationPremiumRule(meta);
        } else if (meta.Rule_Type__c == 'EarlyBirdDiscount') {
            return new EarlyBirdDiscountRule(meta);
        } else if (meta.Rule_Type__c == 'NegotiatedDiscount') {
            return new NegotiatedDiscountRule(meta);
        } else if (meta.Rule_Type__c == 'Gst') {
            return new GstRule(meta);
        }
        return null;
    }

    public static PricingBreakdown calculate(PricingContext ctx) {
        Unit__c u = ctx != null ? ctx.getUnit() : null;
        Decimal startPrice = (u != null && u.List_Price__c != null) ? u.List_Price__c.setScale(2, RoundingMode.HALF_UP) : 0;
        PricingBreakdown breakdown = new PricingBreakdown(startPrice);

        if (u == null || startPrice == 0) {
            return breakdown;
        }

        Decimal runningPrice = startPrice;
        for (Price_Rule__mdt meta : getActiveRules()) {
            ctx.setRuleMetadata(meta);
            IPricingRule rule = instantiateRule(meta);
            if (rule == null) {
                continue;
            }
            Decimal beforePrice = runningPrice;
            Decimal afterPrice = rule.apply(runningPrice, ctx);
            breakdown.lines.add(new RuleLineItem(rule.getRuleName(), meta.Order__c, beforePrice, afterPrice));
            runningPrice = afterPrice;
        }

        breakdown.finalPrice = runningPrice.setScale(2, RoundingMode.HALF_UP);
        return breakdown;
    }
}