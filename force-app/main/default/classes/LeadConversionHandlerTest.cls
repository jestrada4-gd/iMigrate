@isTest
public class LeadConversionHandlerTest {

    @isTest
    static void testLeadConversionHandlerSuccess() {
        LeadStatus convertibleStatus = [SELECT ApiName FROM LeadStatus WHERE IsConverted = true LIMIT 1];

        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Phone = '1234567990',
            Email = 'testlead@example.com',
            LeadSource = 'iMigrate Landing Page',
            Channel__c = 'Registered',
            Status = convertibleStatus.ApiName
        );
        insert testLead;

        Test.startTest();
        List<Id> leadIds = new List<Id>{testLead.Id};
        List<LeadConversionHandler.LeadConversionResult> results = LeadConversionHandler.convertLead(leadIds);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Debe haber un resultado para el Lead convertido.');
        LeadConversionHandler.LeadConversionResult result = results[0];
        System.assertNotEquals(null, result.accountId, 'La cuenta convertida no debería ser nula.');
        System.assertNotEquals(null, result.contactId, 'El contacto convertido no debería ser nulo.');
        System.assertNotEquals(null, result.opportunityId, 'La oportunidad convertida no debería ser nula.');
    }

    @isTest
    static void testLeadConversionHandlerInvalidLeadId() {
        Test.startTest();
        try {
            List<Id> leadIds = new List<Id>{'001000000000000'};
            LeadConversionHandler.convertLead(leadIds);
            System.assert(false, 'Se esperaba una excepción al intentar convertir un Lead inexistente.');
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Error during lead conversion'), 'El mensaje de error debe indicar un problema durante la conversión.');
        }
        Test.stopTest();
    }
}