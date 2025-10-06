public class LeadConversionHandler {

    @InvocableMethod
    public static List<LeadConversionResult> convertLead(List<Id> leadIds) {
        LeadStatus convertibleStatus = [SELECT ApiName FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        List<LeadConversionResult> resultList = new List<LeadConversionResult>();

        try {
            for (Id leadId : leadIds) {
                Lead leadRecord = [SELECT Id, FirstName, LastName, Phone, Email, Channel__c, Campaign__c, LeadSource, Client_Location__c 
                                   FROM Lead WHERE Id = :leadId];

                Database.LeadConvert lc = new Database.LeadConvert();
                lc.setLeadId(leadRecord.Id);
                lc.setDoNotCreateOpportunity(false);
                lc.setConvertedStatus(convertibleStatus.ApiName);

                Database.LeadConvertResult conversionResult = Database.convertLead(lc);

                if (conversionResult.isSuccess()) {
                    updateConvertedRecords(conversionResult, leadRecord);

                    LeadConversionResult result = new LeadConversionResult();
                    result.accountId = conversionResult.getAccountId();
                    result.contactId = conversionResult.getContactId();
                    result.opportunityId = conversionResult.getOpportunityId();
                    resultList.add(result);
                } else {
                    LeadConversionResult result = new LeadConversionResult();
                    result.errorMessage = 'Conversion failed for Lead ID: ' + leadId;
                    resultList.add(result);
                }
            }
        } catch (Exception e) {
            System.debug('Error durante la conversión de Lead: ' + e.getMessage());
            throw new LeadConversionException('Error during lead conversion: ' + e.getMessage());
        }

        return resultList;
    }

    private static void updateConvertedRecords(Database.LeadConvertResult conversionResult, Lead leadRecord) {
        List<SObject> recordsToUpdate = new List<SObject>();

        if (conversionResult.getAccountId() != null) {
            Account acc = [SELECT Id, Channel__c, Campaign__c, PersonLeadSource, Phone, Client_Location__c, Email__c 
                           FROM Account WHERE Id = :conversionResult.getAccountId()];
            acc.Channel__c = leadRecord.Channel__c;
            acc.Campaign__c = leadRecord.Campaign__c;
            acc.PersonLeadSource = leadRecord.LeadSource;
            acc.Phone = leadRecord.Phone;
            acc.Client_Location__c = leadRecord.Client_Location__c;
            acc.Email__c = leadRecord.Email;
            recordsToUpdate.add(acc);
        }

        if (conversionResult.getOpportunityId() != null) {
            Opportunity opp = [SELECT Id, Channel__c, CampaignId, LeadSource 
                               FROM Opportunity WHERE Id = :conversionResult.getOpportunityId()];
            opp.Channel__c = leadRecord.Channel__c;
            opp.CampaignId = leadRecord.Campaign__c;
            opp.LeadSource = leadRecord.LeadSource;
            recordsToUpdate.add(opp);
        }

        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
    }

    public class LeadConversionException extends Exception {}

    public class LeadConversionResult {
        @InvocableVariable
        public Id accountId;

        @InvocableVariable
        public Id contactId;

        @InvocableVariable
        public Id opportunityId;

        @InvocableVariable
        public String errorMessage;
    }
}