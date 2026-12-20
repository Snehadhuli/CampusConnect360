public with sharing class OfferLetterExtension {
    public Application__c app { get; private set; }
    public Decimal annualFee { get; private set; }
    public Decimal scholarshipAmount { get; private set; }
    public Decimal netFee { get; private set; }
    public Boolean isOffered { get; private set; }

    public OfferLetterExtension(ApexPages.StandardController stdCtrl) {
        Id appId = stdCtrl.getId();
        this.app = [
            SELECT Id, Name, Status__c, Quota__c, Merit_Score__c, Merit_Rank__c, Offer_Deadline__c,
                   Applicant__r.Name, Applicant__r.MailingStreet, Applicant__r.MailingCity,
                   Applicant__r.MailingState, Applicant__r.MailingPostalCode,
                   Programme__r.Name, Programme__r.Campus__r.Name
            FROM Application__c
            WHERE Id = :appId
            LIMIT 1
        ];
        this.isOffered = (this.app.Status__c == 'Offered');

        // Default fee breakdown (replace with your exact fee fields if you have them)
        this.annualFee = 150000;
        this.scholarshipAmount = (this.app.Quota__c == 'Merit') ? 25000 : 0;
        this.netFee = this.annualFee - this.scholarshipAmount;
    }

    @AuraEnabled
    public static Id generateAndSaveOfferPdf(Id applicationId) {
        Application__c a = [SELECT Id, Name, Status__c FROM Application__c WHERE Id = :applicationId LIMIT 1];
        if (a.Status__c != 'Offered') {
            throw new AuraHandledException('Offer letter can only be generated when Application Status is Offered.');
        }

        PageReference pdfPage = Page.OfferLetter;
        pdfPage.getParameters().put('id', applicationId);
        Blob pdfBlob = Test.isRunningTest() ? Blob.valueOf('Test PDF') : pdfPage.getContentAsPDF();

        ContentVersion cv = new ContentVersion(
            Title = 'Offer_Letter_' + a.Name,
            PathOnClient = 'Offer_Letter_' + a.Name + '.pdf',
            VersionData = pdfBlob,
            FirstPublishLocationId = applicationId
        );
        insert cv;
        return cv.Id;
    }
}