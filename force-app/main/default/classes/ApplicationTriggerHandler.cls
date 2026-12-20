public class ApplicationTriggerHandler {
    private static Boolean isExecuting = false;
    private static final Set<String> SEAT_STATUSES = new Set<String>{ 'Offered', 'Accepted', 'Enrolled' };

    public static void handleBeforeSave(List<Application__c> newList, Map<Id, Application__c> oldMap) {
        if (isExecuting) return;
        Trigger_Settings__c settings = Trigger_Settings__c.getInstance();
        if (settings != null && settings.Disable_Application_Trigger__c) return;

        isExecuting = true;
        try {
            checkSeatIntake(newList, oldMap);
        } finally {
            isExecuting = false;
        }
    }

    private static void checkSeatIntake(List<Application__c> newList, Map<Id, Application__c> oldMap) {
        List<Application__c> toCheck = new List<Application__c>();
        Set<Id> progIds = new Set<Id>();

        for (Application__c app : newList) {
            String oldStatus = (oldMap != null && oldMap.containsKey(app.Id)) ? oldMap.get(app.Id).Status__c : null;
            Boolean movingIntoSeat = SEAT_STATUSES.contains(app.Status__c) && !SEAT_STATUSES.contains(oldStatus);
            if (movingIntoSeat && app.Programme__c != null && String.isNotBlank(app.Quota__c)) {
                toCheck.add(app);
                progIds.add(app.Programme__c);
            }
        }
        if (toCheck.isEmpty()) return;

        // Fetch seat limits per Programme
        Map<Id, Programme__c> progMap = new Map<Id, Programme__c>([
            SELECT Id, Name, Merit_Seats__c, Management_Seats__c, International_Seats__c
            FROM Programme__c
            WHERE Id IN :progIds
        ]);

        // Single aggregate query counting existing occupied seats per Programme + Quota
        Map<String, Integer> occupiedMap = new Map<String, Integer>();
        for (AggregateResult ar : [
            SELECT Programme__c progId, Quota__c quota, COUNT(Id) cnt
            FROM Application__c
            WHERE Programme__c IN :progIds
              AND Status__c IN :SEAT_STATUSES
            GROUP BY Programme__c, Quota__c
        ]) {
            String key = (Id) ar.get('progId') + '_' + (String) ar.get('quota');
            occupiedMap.put(key, (Integer) ar.get('cnt'));
        }

        // Validate including multiple records in the same batch
        for (Application__c app : toCheck) {
            Programme__c prog = progMap.get(app.Programme__c);
            if (prog == null) continue;

            Decimal maxSeats = 0;
            if (app.Quota__c == 'Merit') maxSeats = prog.Merit_Seats__c != null ? prog.Merit_Seats__c : 0;
            else if (app.Quota__c == 'Management') maxSeats = prog.Management_Seats__c != null ? prog.Management_Seats__c : 0;
            else if (app.Quota__c == 'International') maxSeats = prog.International_Seats__c != null ? prog.International_Seats__c : 0;

            String key = app.Programme__c + '_' + app.Quota__c;
            Integer used = occupiedMap.containsKey(key) ? occupiedMap.get(key) : 0;

            if (used + 1 > maxSeats) {
                app.addError('No ' + app.Quota__c + ' seats left in ' + prog.Name);
            } else {
                occupiedMap.put(key, used + 1);
            }
        }
    }
}