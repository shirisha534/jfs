package com.smartqueue.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * Model representing a completed service record for reporting and duration tracking.
 */
public class ServiceRecord implements Serializable {
    private static final long serialVersionUID = 1L;

    private int recordId;
    private int tokenId;
    private int serviceId;
    private double actualServiceTime; // In minutes
    private Timestamp completionDate;

    // Joined fields
    private String tokenNumber;
    private String serviceName;
    private String customerName;

    public ServiceRecord() {
    }

    public ServiceRecord(int tokenId, int serviceId, double actualServiceTime, Timestamp completionDate) {
        this.tokenId = tokenId;
        this.serviceId = serviceId;
        this.actualServiceTime = actualServiceTime;
        this.completionDate = completionDate;
    }

    public int getRecordId() {
        return recordId;
    }

    public void setRecordId(int recordId) {
        this.recordId = recordId;
    }

    public int getTokenId() {
        return tokenId;
    }

    public void setTokenId(int tokenId) {
        this.tokenId = tokenId;
    }

    public int getServiceId() {
        return serviceId;
    }

    public void setServiceId(int serviceId) {
        this.serviceId = serviceId;
    }

    public double getActualServiceTime() {
        return actualServiceTime;
    }

    public void setActualServiceTime(double actualServiceTime) {
        this.actualServiceTime = actualServiceTime;
    }

    public Timestamp getCompletionDate() {
        return completionDate;
    }

    public void setCompletionDate(Timestamp completionDate) {
        this.completionDate = completionDate;
    }

    public String getTokenNumber() {
        return tokenNumber;
    }

    public void setTokenNumber(String tokenNumber) {
        this.tokenNumber = tokenNumber;
    }

    public String getServiceName() {
        return serviceName;
    }

    public void setServiceName(String serviceName) {
        this.serviceName = serviceName;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }
}
