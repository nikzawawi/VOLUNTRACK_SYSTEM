package com.voluntrack.util;

import com.voluntrack.bean.VolunteerBean;
import javax.servlet.http.HttpServletRequest;

/**
 * Validator - semakan input di sebelah server (server-side validation).
 * JavaScript dalam JSP boleh di-bypass, jadi servlet WAJIB semak juga.
 */
public class Validator {

    public static boolean isEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }

    /** contoh: name@gmail.com */
    public static boolean isEmail(String s) {
        return s != null && s.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    }

    /** contoh: 030512-10-1234 */
    public static boolean isIC(String s) {
        return s != null && s.matches("^\\d{6}-\\d{2}-\\d{4}$");
    }

    /** contoh: 012-3456789 atau 0123456789 */
    public static boolean isPhone(String s) {
        return s != null && s.matches("^01\\d-?\\d{7,8}$");
    }

    /** Baca semua medan profil dari form ke dalam bean */
    public static void readProfile(HttpServletRequest req, VolunteerBean v) {
        v.setFullName(trim(req.getParameter("fullName")));
        v.setIcNumber(trim(req.getParameter("icNumber")));
        v.setGender(trim(req.getParameter("gender")));
        v.setDateOfBirth(trim(req.getParameter("dateOfBirth")));
        v.setPlaceOfBirth(trim(req.getParameter("placeOfBirth")));
        v.setReligion(trim(req.getParameter("religion")));
        v.setEthnicity(trim(req.getParameter("ethnicity")));
        v.setBloodType(trim(req.getParameter("bloodType")));
        v.setMedicalNotes(trim(req.getParameter("medicalNotes")));
        v.setHomeAddress(trim(req.getParameter("homeAddress")));
        v.setPhone(trim(req.getParameter("phone")));
        v.setEmail(trim(req.getParameter("email")));
    }

    /** Semak profil. Return mesej ralat, atau null kalau semua OK. */
    public static String validateProfile(VolunteerBean v) {
        if (isEmpty(v.getFullName())) return "Please enter your full name.";
        if (!isIC(v.getIcNumber())) return "IC number must follow the format xxxxxx-xx-xxxx.";
        if (isEmpty(v.getGender())) return "Please select your gender.";
        if (isEmpty(v.getDateOfBirth())) return "Please enter your date of birth.";
        if (isEmpty(v.getReligion())) return "Please select your religion.";
        if (!isPhone(v.getPhone())) return "Phone number must look like 012-3456789.";
        if (!isEmail(v.getEmail())) return "Please enter a valid email address.";
        return null;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
