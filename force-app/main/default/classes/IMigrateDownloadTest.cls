@isTest
public class IMigrateDownloadTest {

    @isTest
    static void testDownloadDocumentSuccess() {
        String caseId = '500xx0000000abcd';

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        String base64Content = IMigrateDownload.downloadDocument(caseId);
        Test.stopTest();

        System.assertNotEquals(null, base64Content, 'El contenido en base64 no debe ser nulo.');
    }

    @isTest
    static void testDownloadDocumentMetadataNotFound() {
        String caseId = '500xx0000000abcd';

        Test.startTest();
        try {
            IMigrateDownload.downloadDocument(caseId);
            System.assert(false, 'Se esperaba una excepción al no encontrar el metadato.');
        } catch (Exception e) {
            System.assert(true, 'Excepción capturada correctamente.');
        }
        Test.stopTest();
    }

    @isTest
    static void testDownloadDocumentHttpError() {
        String caseId = '500xx0000000abcd';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorGenerator());

        Test.startTest();
        try {
            IMigrateDownload.downloadDocument(caseId);
            System.assert(false, 'Se esperaba una excepción al recibir un error HTTP.');
        } catch (Exception e) {
            System.assert(true, 'Excepción capturada correctamente.');
        }
        Test.stopTest();
    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/octet-stream');
            res.setBodyAsBlob(Blob.valueOf('Success'));
            res.setStatusCode(200);
            return res;
        }
    }

    private class MockHttpErrorGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error":"Invalid Request"}');
            res.setStatusCode(400);
            return res;
        }
    }
}