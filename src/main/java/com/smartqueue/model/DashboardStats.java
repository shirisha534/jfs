package com.smartqueue.model;

import java.io.Serializable;

/**
 * Data Transfer Object for Admin & Staff Dashboard Summary Metrics.
 */
public class DashboardStats implements Serializable {
    private static final long serialVersionUID = 1L;

    private int totalRegisteredCustomers;
    private int totalTokensToday;
    private int waitingCustomersToday;
    private int currentlyServingToday;
    private int completedTokensToday;
    private int cancelledTokensToday;
    private double averageServiceTimeMinutes;
    private double averageWaitTimeMinutes;

    public DashboardStats() {
    }

    public int getTotalRegisteredCustomers() {
        return totalRegisteredCustomers;
    }

    public void setTotalRegisteredCustomers(int totalRegisteredCustomers) {
        this.totalRegisteredCustomers = totalRegisteredCustomers;
    }

    public int getTotalTokensToday() {
        return totalTokensToday;
    }

    public void setTotalTokensToday(int totalTokensToday) {
        this.totalTokensToday = totalTokensToday;
    }

    public int getWaitingCustomersToday() {
        return waitingCustomersToday;
    }

    public void setWaitingCustomersToday(int waitingCustomersToday) {
        this.waitingCustomersToday = waitingCustomersToday;
    }

    public int getCurrentlyServingToday() {
        return currentlyServingToday;
    }

    public void setCurrentlyServingToday(int currentlyServingToday) {
        this.currentlyServingToday = currentlyServingToday;
    }

    public int getCompletedTokensToday() {
        return completedTokensToday;
    }

    public void setCompletedTokensToday(int completedTokensToday) {
        this.completedTokensToday = completedTokensToday;
    }

    public int getCancelledTokensToday() {
        return cancelledTokensToday;
    }

    public void setCancelledTokensToday(int cancelledTokensToday) {
        this.cancelledTokensToday = cancelledTokensToday;
    }

    public double getAverageServiceTimeMinutes() {
        return averageServiceTimeMinutes;
    }

    public void setAverageServiceTimeMinutes(double averageServiceTimeMinutes) {
        this.averageServiceTimeMinutes = averageServiceTimeMinutes;
    }

    public double getAverageWaitTimeMinutes() {
        return averageWaitTimeMinutes;
    }

    public void setAverageWaitTimeMinutes(double averageWaitTimeMinutes) {
        this.averageWaitTimeMinutes = averageWaitTimeMinutes;
    }
}
