package com.voluntrack.bean;

import java.io.Serializable;

/** AttendanceBean - Model untuk table ATTENDANCE */
public class AttendanceBean implements Serializable {

    private int attendanceId;
    private int applicationId;
    private int adminId;
    private String attendanceStatus;   // PRESENT / ABSENT
    private int attendanceHours;
    private String attendanceDate;

    public AttendanceBean() {
    }

    public int getAttendanceId() { return attendanceId; }
    public void setAttendanceId(int attendanceId) { this.attendanceId = attendanceId; }

    public int getApplicationId() { return applicationId; }
    public void setApplicationId(int applicationId) { this.applicationId = applicationId; }

    public int getAdminId() { return adminId; }
    public void setAdminId(int adminId) { this.adminId = adminId; }

    public String getAttendanceStatus() { return attendanceStatus; }
    public void setAttendanceStatus(String attendanceStatus) { this.attendanceStatus = attendanceStatus; }

    public int getAttendanceHours() { return attendanceHours; }
    public void setAttendanceHours(int attendanceHours) { this.attendanceHours = attendanceHours; }

    public String getAttendanceDate() { return attendanceDate; }
    public void setAttendanceDate(String attendanceDate) { this.attendanceDate = attendanceDate; }
}
