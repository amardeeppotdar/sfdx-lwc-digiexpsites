public with sharing class LoveCertService {
    public static void addCertNumber(List<Love_Promise_Certificate__c> certList) {
        for (Love_Promise_Certificate__c cert : certList) {
            if (String.isNotBlank(cert.Certificate_To__c) &&
                String.isNotBlank(cert.Certificate_From__c) &&
                String.isNotBlank(cert.Mobile_Number__c)) {

                String toInitial = cert.Certificate_To__c.substring(0,1).toUpperCase();
                String fromInitial = cert.Certificate_From__c.substring(0,1).toUpperCase();
                String mobile = cert.Mobile_Number__c;
                String seq = LoveCertHelper.getNextSequence(mobile);
                String mobilePart = mobile.right(5);
                cert.Name = toInitial + fromInitial + mobilePart + seq;
            }
        }
    }
}