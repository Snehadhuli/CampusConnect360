public class InterviewShareService {
    public static void shareWithInterviewer(List<Application__c> applications, Id interviewerUserId) {
        List<Application__Share> sharesToInsert = new List<Application__Share>();

        for (Application__c app : applications) {
            if (interviewerUserId != null && interviewerUserId != app.OwnerId) {
                Application__Share share = new Application__Share();
                share.ParentId = app.Id;
                share.UserOrGroupId = interviewerUserId;
                share.AccessLevel = 'Edit';
                share.RowCause = Schema.Application__Share.RowCause.Manual;
                sharesToInsert.add(share);
            }
        }

        if (!sharesToInsert.isEmpty()) {
            Database.insert(sharesToInsert, false);
        }
    }
}