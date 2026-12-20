public class MeritListJob implements Queueable {
    private Id programmeId;

    public MeritListJob(Id programmeId) {
        this.programmeId = programmeId;
    }

    public void execute(QueueableContext context) {
        List<Application__c> apps = [
            SELECT Id, Merit_Score__c, Merit_Rank__c, Status__c
            FROM Application__c
            WHERE Programme__c = :programmeId
              AND Status__c IN ('Eligible', 'Shortlisted', 'Offered')
            ORDER BY Merit_Score__c DESC NULLS LAST, CreatedDate ASC
        ];

        Integer rank = 1;
        for (Application__c app : apps) {
            app.Merit_Rank__c = rank++;
        }

        if (!apps.isEmpty()) {
            update apps;
        }

        // Publish Platform Event to notify downstream systems / UI
        Merit_List_Published_Event__e evt = new Merit_List_Published_Event__e(
            Programme_Id__c = String.valueOf(programmeId),
            Total_Ranked__c = apps.size()
        );
        EventBus.publish(evt);
    }
}