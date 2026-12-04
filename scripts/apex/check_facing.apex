for (Schema.PicklistEntry pe : Unit__c.Facing__c.getDescribe().getPicklistValues()) { System.debug('Facing: ' + pe.getValue() + ' | Active: ' + pe.isActive()); }
