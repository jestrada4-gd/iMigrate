public with sharing class IMigrateDownload {
    @AuraEnabled
    public static String downloadDocument(String caseId) {
        System.debug('downloadDocument called with caseId: ' + caseId);
        try {
            API_Consumer__mdt met = API_Consumer__mdt.getInstance('Documents_IMigrate');
            if (met == null) {
                throw new IllegalArgumentException('Metadata not configured for Documents_IMigrate.');
            }

            String token = IMigrateUtility.generateToken(met.Key__c, caseId);
            System.debug('Generated token: ' + token);

            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(met.Named_Credential__c + met.apiUrl__c);
            request.setMethod(met.Method__c);
            request.setHeader('Authorization', 'Bearer ' + token);

            System.debug('Request: ' + request);

            HttpResponse response = http.send(request);
            System.debug('Response status code: ' + response.getStatusCode());
            System.debug('Response body: ' + response.getBody());

            if (response.getStatusCode() == 200) {
                Blob responseBlob = response.getBodyAsBlob();
                String base64Content = EncodingUtil.base64Encode(responseBlob);
                System.debug('Base64 encoded content: ' + base64Content);
                return base64Content;
            } else {
                System.debug('Failed response body: ' + response.getBody());
                throw new CalloutException('Failed to download document: ' + response.getBody());
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            throw new AuraHandledException('Unable to download document. Please contact your administrator.');
        }
    }
}