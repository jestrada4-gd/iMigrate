public with sharing class IMigrateUtility {

    public static HttpResponse invokeCalloutWithCaseId(String endPointMetadataDevName, String caseId, Map<String, String> mapHeaders) {
        API_Consumer__mdt met = API_Consumer__mdt.getInstance(endPointMetadataDevName);
        return invokeCalloutWithMetadata(met, caseId, mapHeaders);
    }

    @TestVisible
    static HttpResponse invokeCalloutWithMetadata(API_Consumer__mdt met, String caseId, Map<String, String> mapHeaders) {
        if (met == null) {
            throw new IllegalArgumentException('Metadata with Developer Name not found.');
        }

        Http http = new Http();
        HttpRequest request = new HttpRequest();

        String endPoint = met.Named_Credential__c + met.apiUrl__c;
        request.setEndpoint(endPoint);
        request.setMethod(met.Method__c);
        if (request.getMethod() == 'GET') {
            String token = generateToken(met.Key__c, caseId);
            System.debug('Generated Token: ' + token);
            request.setHeader('Authorization', 'Bearer ' + token);
        }

        if (!mapHeaders.isEmpty()) {
            for (String mapKey : mapHeaders.keySet()) {
                request.setHeader(mapKey, mapHeaders.get(mapKey));
            }
        }

        HttpResponse response = http.send(request);
        return response;
    }

    public static String generateToken(String key, String caseId) {
        String secretKey = key.trim();
        System.debug('Secret Key After Trim: ' + secretKey);
        System.debug('Secret Key Length After Trim: ' + secretKey.length());

        Map<String, Object> payload = new Map<String, Object>();
        payload.put('id', caseId);
        String jsonPayload = JSON.serialize(payload);

        String header = '{"alg": "HS256", "typ": "JWT"}';
        String base64header = replaceSpecialChars(EncodingUtil.base64Encode(Blob.valueOf(header)));

        String base64payload = replaceSpecialChars(EncodingUtil.base64Encode(Blob.valueOf(jsonPayload)));

        String dataToSign = base64header + '.' + base64payload;

        Blob signatureBlob = Crypto.generateMac('HmacSHA256', Blob.valueOf(dataToSign), Blob.valueOf(secretKey));
        String base64signature = replaceSpecialChars(EncodingUtil.base64Encode(signatureBlob));

        return base64header + '.' + base64payload + '.' + base64signature;
    }

    public static String replaceSpecialChars(String b64string) {
        b64string = b64string.replace('=', '');
        b64string = b64string.replace('+', '-');
        b64string = b64string.replace('/', '_');
        return b64string;
    }
}