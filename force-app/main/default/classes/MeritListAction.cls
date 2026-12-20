public with sharing class MeritListAction {
    public class Request {
        @InvocableVariable(required=true label='Programme ID')
        public Id programmeId;
    }

    @InvocableMethod(label='Generate Merit List' description='Enqueues MeritListJob for the selected Programme.')
    public static void runMeritList(List<Request> requests) {
        for (Request req : requests) {
            if (req.programmeId != null) {
                System.enqueueJob(new MeritListJob(req.programmeId));
            }
        }
    }
}