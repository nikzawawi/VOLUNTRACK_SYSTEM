package com.voluntrack.bean;

import java.io.Serializable;


public class ApplicationBean implements Serializable {

    private int applicationId;
    private int volunteerId;
    private int programId;
    private int adminId;           // 0 = belum disemak
    private String status;         // PENDING / APPROVED / REJECTED
    private int rating;            // 0 = belum bagi feedback
    private String feedbackComment;
    private String feedbackDate;
    private String appliedDate;

    // ----- medan tambahan dari JOIN (untuk paparan sahaja) -----
    private String volunteerName;
    private String programTitle;
    private String programImage;
    private String programDate;
    private String attendanceStatus;   // PRESENT / ABSENT / null

    public ApplicationBean() {
    }

    /** ID cantik: 7 -> APP007 */
    public String getCode() {
        return String.format("APP%03d", applicationId);
    }

    // ---------- getters & setters ----------
    public int getApplicationId() { return applicationId; }
    public void setApplicationId(int applicationId) { this.applicationId = applicationId; }

    public int getVolunteerId() { return volunteerId; }
    public void setVolunteerId(int volunteerId) { this.volunteerId = volunteerId; }

    public int getProgramId() { return programId; }
    public void setProgramId(int programId) { this.programId = programId; }

    public int getAdminId() { return adminId; }
    public void setAdminId(int adminId) { this.adminId = adminId; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getFeedbackComment() { return feedbackComment; }
    public void setFeedbackComment(String feedbackComment) { this.feedbackComment = feedbackComment; }

    public String getFeedbackDate() { return feedbackDate; }
    public void setFeedbackDate(String feedbackDate) { this.feedbackDate = feedbackDate; }

    public String getAppliedDate() { return appliedDate; }
    public void setAppliedDate(String appliedDate) { this.appliedDate = appliedDate; }

    public String getVolunteerName() { return volunteerName; }
    public void setVolunteerName(String volunteerName) { this.volunteerName = volunteerName; }

    public String getProgramTitle() { return programTitle; }
    public void setProgramTitle(String programTitle) { this.programTitle = programTitle; }

    public String getProgramImage() { return programImage; }
    public void setProgramImage(String programImage) { this.programImage = programImage; }

    public String getProgramDate() { return programDate; }
    public void setProgramDate(String programDate) { this.programDate = programDate; }

    public String getAttendanceStatus() { return attendanceStatus; }
    public void setAttendanceStatus(String attendanceStatus) { this.attendanceStatus = attendanceStatus; }
}
