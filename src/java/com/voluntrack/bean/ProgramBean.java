/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.bean;
import java.io.Serializable;
import java.time.LocalDate;
/**
 *
 * @author nikmo
 */
public class ProgramBean implements Serializable {

    private int programId;
    private int categoryId;
    private String categoryName;   // dari JOIN categories
    private String title;
    private String description;
    private String startDate;      // yyyy-MM-dd
    private String endDate;
    private String startTime;      // HH:mm:ss
    private String endTime;
    private String location;
    private int quota;
    private int volunteerHours;
    private String regDeadline;
    private String status;         // OPEN / CLOSED
    private String imagePath;      // contoh: image/Tree Planting.jpg
    private int approvedCount;     // bilangan volunteer yang APPROVED

    public ProgramBean() {
    }

    // ---------- helper untuk paparan ----------
    public int getSlotsLeft() {
        return Math.max(0, quota - approvedCount);
    }

    public boolean isFull() {
        return approvedCount >= quota;
    }

    public boolean isDeadlinePassed() {
        try {
            return LocalDate.parse(regDeadline).isBefore(LocalDate.now());
        } catch (Exception e) {
            return false;
        }
    }

    /** Boleh mohon? OPEN + belum penuh + deadline belum lepas */
    public boolean isAvailable() {
        return "OPEN".equals(status) && !isFull() && !isDeadlinePassed();
    }

    /** Peratus kuota yang sudah diisi (0 - 100) */
    public int getFillPercent() {
        if (quota <= 0) {
            return 0;
        }
        return Math.min(100, Math.round(approvedCount * 100f / quota));
    }

    // ---------- getters & setters ----------
    public int getProgramId() { return programId; }
    public void setProgramId(int programId) { this.programId = programId; }

    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }

    public String getEndDate() { return endDate; }
    public void setEndDate(String endDate) { this.endDate = endDate; }

    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }

    public String getEndTime() { return endTime; }
    public void setEndTime(String endTime) { this.endTime = endTime; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public int getQuota() { return quota; }
    public void setQuota(int quota) { this.quota = quota; }

    public int getVolunteerHours() { return volunteerHours; }
    public void setVolunteerHours(int volunteerHours) { this.volunteerHours = volunteerHours; }

    public String getRegDeadline() { return regDeadline; }
    public void setRegDeadline(String regDeadline) { this.regDeadline = regDeadline; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public int getApprovedCount() { return approvedCount; }
    public void setApprovedCount(int approvedCount) { this.approvedCount = approvedCount; }
}
