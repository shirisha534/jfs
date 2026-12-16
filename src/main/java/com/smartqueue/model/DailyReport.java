package com.smartqueue.model;

import java.io.Serializable;

/**
 * DTO for analytical reports aggregated by date and service.
 */
public class DailyReport implements Serializable {
    private static final long serialVersionUID = 1L;

    private String date;
    private String serviceName;
    private int totalTokens;
    private int completedTokens;
    private int cancelledTokens;
    private double avgServiceDuration; // in minutes
    private double avgWaitTime; // in minutes

    public DailyReport() {
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public String getServiceName() {
        return serviceName;
    }

    public void setServiceName(String serviceName) {
        this.serviceName = serviceName;
    }

    public int getTotalTokens() {
        return totalTokens;
    }

    public void setTotalTokens(int totalTokens) {
        this.totalTokens = totalTokens;
    }

    public int getCompletedTokens() {
        return completedTokens;
    }

    public void setCompletedTokens(int completedTokens) {
        this.completedTokens = completedTokens;
    }

    public int getCancelledTokens() {
        return cancelledTokens;
    }

    public void setCancelledTokens(int cancelledTokens) {
        this.cancelledTokens = cancelledTokens;
    }

    public double getAvgServiceDuration() {
        return avgServiceDuration;
    }

    public void setAvgServiceDuration(double avgServiceDuration) {
        this.avgServiceDuration = avgServiceDuration;
    }

    public double getAvgWaitTime() {
        return avgWaitTime;
    }

    public void setAvgWaitTime(double avgWaitTime) {
        this.avgWaitTime = avgWaitTime;
    }
}
