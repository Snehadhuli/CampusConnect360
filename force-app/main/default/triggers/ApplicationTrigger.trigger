trigger ApplicationTrigger on Application__c (before insert, before update) {
    ApplicationTriggerHandler.handleBeforeSave(Trigger.new, Trigger.oldMap);
}