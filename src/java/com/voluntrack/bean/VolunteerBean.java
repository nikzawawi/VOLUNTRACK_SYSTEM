/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.bean;
import java.io.Serializable;
/**
 *
 * @author nikmo
 */
public class VolunteerBean implements Serializable {

    private int volunteerId;
    private String fullName;
    private String icNumber;
    private String email;
    private String password;
    private String gender;
    private String dateOfBirth;     // yyyy-MM-dd
    private String placeOfBirth;
    private String religion;
    private String ethnicity;
    private String bloodType;
    private String medicalNotes;
    private String homeAddress;
    private String phone;
    private String profilePhoto;    // contoh: uploads/vol_1.jpg

    public VolunteerBean() {
    }

    // ---------- helper: semak profil lengkap ----------
    private static boolean filled(String s) {
        return s != null && !s.trim().isEmpty();
    }

    /** Bilangan medan wajib yang sudah diisi (7 semuanya) */
    public int getRequiredFilled() {
        int n = 0;
        if (filled(fullName)) n++;
        if (filled(icNumber)) n++;
        if (filled(gender)) n++;
        if (filled(dateOfBirth)) n++;
        if (filled(religion)) n++;
        if (filled(phone)) n++;
        if (filled(email)) n++;
        return n;
    }

    public boolean isProfileComplete() {
        return getRequiredFilled() == 7;
    }

    // ---------- getters & setters ----------
    public int getVolunteerId() { return volunteerId; }
    public void setVolunteerId(int volunteerId) { this.volunteerId = volunteerId; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getIcNumber() { return icNumber; }
    public void setIcNumber(String icNumber) { this.icNumber = icNumber; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }

    public String getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(String dateOfBirth) { this.dateOfBirth = dateOfBirth; }

    public String getPlaceOfBirth() { return placeOfBirth; }
    public void setPlaceOfBirth(String placeOfBirth) { this.placeOfBirth = placeOfBirth; }

    public String getReligion() { return religion; }
    public void setReligion(String religion) { this.religion = religion; }

    public String getEthnicity() { return ethnicity; }
    public void setEthnicity(String ethnicity) { this.ethnicity = ethnicity; }

    public String getBloodType() { return bloodType; }
    public void setBloodType(String bloodType) { this.bloodType = bloodType; }

    public String getMedicalNotes() { return medicalNotes; }
    public void setMedicalNotes(String medicalNotes) { this.medicalNotes = medicalNotes; }

    public String getHomeAddress() { return homeAddress; }
    public void setHomeAddress(String homeAddress) { this.homeAddress = homeAddress; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getProfilePhoto() { return profilePhoto; }
    public void setProfilePhoto(String profilePhoto) { this.profilePhoto = profilePhoto; }
}
