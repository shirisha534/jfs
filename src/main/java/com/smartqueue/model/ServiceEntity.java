package com.smartqueue.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * Model representing a service category in the queue system.
 */
public class ServiceEntity implements Serializable {
    private static final long serialVersionUID = 1L;

    private int serviceId;
    private String serviceName;
    private String serviceCode;
    private String description;
    private int averageServiceTime; // Default in minutes
    private String status; // "ACTIVE" or "INACTIVE"
    private Timestamp createdAt;

    // Additional dynamic fields
    private int activeWaitingCount;
    private double calculatedAvgServiceTime;
    private int estimatedWaitTime;

    public ServiceEntity() {
    }

    public ServiceEntity(String serviceName, String serviceCode, String description, int averageServiceTime, String status) {
        this.serviceName = serviceName;
        this.serviceCode = serviceCode;
        this.description = description;
        this.averageServiceTime = averageServiceTime;
        this.status = status;
    }

    public ServiceEntity(int serviceId, String serviceName, String serviceCode, String description, int averageServiceTime, String status, Timestamp createdAt) {
        this.serviceId = serviceId;
        this.serviceName = serviceName;
        this.serviceCode = serviceCode;
        this.description = description;
        this.averageServiceTime = averageServiceTime;
        this.status = status;
        this.createdAt = createdAt;
    }

    public int getServiceId() {
        return serviceId;
    }

    public void setServiceId(int serviceId) {
        this.serviceId = serviceId;
    }

    public String getServiceName() {
        return serviceName;
    }

    public void setServiceName(String serviceName) {
        this.serviceName = serviceName;
    }

    public String getServiceCode() {
        return serviceCode;
    }

    public void setServiceCode(String serviceCode) {
        this.serviceCode = serviceCode;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getAverageServiceTime() {
        return averageServiceTime;
    }

    public void setAverageServiceTime(int averageServiceTime) {
        this.averageServiceTime = averageServiceTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isActive() {
        return "ACTIVE".equalsIgnoreCase(status);
    }

    public int getActiveWaitingCount() {
        return activeWaitingCount;
    }

    public void setActiveWaitingCount(int activeWaitingCount) {
        this.activeWaitingCount = activeWaitingCount;
    }

    public double getCalculatedAvgServiceTime() {
        return calculatedAvgServiceTime;
    }

    public void setCalculatedAvgServiceTime(double calculatedAvgServiceTime) {
        this.calculatedAvgServiceTime = calculatedAvgServiceTime;
    }

    public int getEstimatedWaitTime() {
        return estimatedWaitTime;
    }

    public void setEstimatedWaitTime(int estimatedWaitTime) {
        this.estimatedWaitTime = estimatedWaitTime;
    }

    @Override
    public String toString() {
        return "ServiceEntity{" +
                "serviceId=" + serviceId +
                ", serviceName='" + serviceName + '\'' +
                ", serviceCode='" + serviceCode + '\'' +
                ", averageServiceTime=" + averageServiceTime +
                ", status='" + status + '\'' +
                '}';
    }
}
