@isTest
public class IMigrateUtilityTest {

    @isTest
    static void testInvokeCalloutWithMetadata() {
        API_Consumer__mdt testMetadata = new API_Consumer__mdt(
            DeveloperName = 'TestMetadata',
            Named_Credential__c = 'https://test.salesforce.com',
            apiUrl__c = '/services/apexrest/testendpoint',
            Method__c = 'GET',
            Key__c = 'TestSecretKey'
        );

        String caseId = '500xx0000000abcd';
        Map<String, String> mapHeaders = new Map<String, String>{'Custom-Header' => 'HeaderValue'};

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        HttpResponse response = IMigrateUtility.invokeCalloutWithMetadata(testMetadata, caseId, mapHeaders);

        System.assertNotEquals(null, response, 'Response should not be null.');
        System.assertEquals(200, response.getStatusCode(), 'Status code should be 200.');
        System.assertEquals('Success', response.getBody(), 'Response body should indicate success.');
    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('Success');
            res.setStatusCode(200);
            return res;
        }
    }
}