package com.smartqueue.model;

import java.io.Serializable;
import java.sql.Date;
import java.sql.Timestamp;

/**
 * Model representing a Queue Token.
 */
public class Token implements Serializable {
    private static final long serialVersionUID = 1L;

    private int tokenId;
    private String tokenNumber;
    private int userId;
    private int serviceId;
    private Date tokenDate;
    private Timestamp createdAt;
    private Timestamp startTime;
    private Timestamp completedAt;
    private String status; // "WAITING", "SERVING", "COMPLETED", "CANCELLED"
    private String notes;

    // Joined / Calculated fields for UI display
    private String userName;
    private String userEmail;
    private String userPhone;
    private String serviceName;
    private String serviceCode;
    private int averageServiceTime;
    private int queuePosition;
    private int customersAhead;
    private int estimatedWaitTimeMinutes;
    private double actualServiceDurationMinutes;

    public Token() {
    }

    public Token(String tokenNumber, int userId, int serviceId, Date tokenDate, String status, String notes) {
        this.tokenNumber = tokenNumber;
        this.userId = userId;
        this.serviceId = serviceId;
        this.tokenDate = tokenDate;
        this.status = status;
        this.notes = notes;
    }

    public int getTokenId() {
        return tokenId;
    }

    public void setTokenId(int tokenId) {
        this.tokenId = tokenId;
    }

    public String getTokenNumber() {
        return tokenNumber;
    }

    public void setTokenNumber(String tokenNumber) {
        this.tokenNumber = tokenNumber;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getServiceId() {
        return serviceId;
    }

    public void setServiceId(int serviceId) {
        this.serviceId = serviceId;
    }

    public Date getTokenDate() {
        return tokenDate;
    }

    public void setTokenDate(Date tokenDate) {
        this.tokenDate = tokenDate;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getStartTime() {
        return startTime;
    }

    public void setStartTime(Timestamp startTime) {
        this.startTime = startTime;
    }

    public Timestamp getCompletedAt() {
        return completedAt;
    }

    public void setCompletedAt(Timestamp completedAt) {
        this.completedAt = completedAt;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getUserEmail() {
        return userEmail;
    }

    public void setUserEmail(String userEmail) {
        this.userEmail = userEmail;
    }

    public String getUserPhone() {
        return userPhone;
    }

    public void setUserPhone(String userPhone) {
        this.userPhone = userPhone;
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

    public int getAverageServiceTime() {
        return averageServiceTime;
    }

    public void setAverageServiceTime(int averageServiceTime) {
        this.averageServiceTime = averageServiceTime;
    }

    public int getQueuePosition() {
        return queuePosition;
    }

    public void setQueuePosition(int queuePosition) {
        this.queuePosition = queuePosition;
    }

    public int getCustomersAhead() {
        return customersAhead;
    }

    public void setCustomersAhead(int customersAhead) {
        this.customersAhead = customersAhead;
    }

    public int getEstimatedWaitTimeMinutes() {
        return estimatedWaitTimeMinutes;
    }

    public void setEstimatedWaitTimeMinutes(int estimatedWaitTimeMinutes) {
        this.estimatedWaitTimeMinutes = estimatedWaitTimeMinutes;
    }

    public double getActualServiceDurationMinutes() {
        return actualServiceDurationMinutes;
    }

    public void setActualServiceDurationMinutes(double actualServiceDurationMinutes) {
        this.actualServiceDurationMinutes = actualServiceDurationMinutes;
    }

    public boolean isWaiting() {
        return "WAITING".equalsIgnoreCase(status);
    }

    public boolean isServing() {
        return "SERVING".equalsIgnoreCase(status);
    }

    public boolean isCompleted() {
        return "COMPLETED".equalsIgnoreCase(status);
    }

    public boolean isCancelled() {
        return "CANCELLED".equalsIgnoreCase(status);
    }

    public boolean isActive() {
        return isWaiting() || isServing();
    }

    @Override
    public String toString() {
        return "Token{" +
                "tokenId=" + tokenId +
                ", tokenNumber='" + tokenNumber + '\'' +
                ", status='" + status + '\'' +
                ", serviceName='" + serviceName + '\'' +
                ", queuePosition=" + queuePosition +
                ", estimatedWaitTimeMinutes=" + estimatedWaitTimeMinutes +
                '}';
    }
}
