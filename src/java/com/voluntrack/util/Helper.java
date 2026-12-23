package com.voluntrack.util;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * Helper - fungsi kecil yang dipanggil dari JSP
 * (format tarikh, masa, initials nama, escape HTML).
 */
public class Helper {

    private static final DateTimeFormatter DATE_OUT = DateTimeFormatter.ofPattern("d MMM yyyy", Locale.ENGLISH);
    private static final DateTimeFormatter TIME_OUT = DateTimeFormatter.ofPattern("h:mm a", Locale.ENGLISH);

    /** null -> "" */
    public static String nz(String s) {
        return s == null ? "" : s;
    }

    /** Elak HTML injection bila papar data dari database */
    public static String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    /** "2026-11-15" -> "15 Nov 2026" */
    public static String date(String iso) {
        if (iso == null || iso.isEmpty()) {
            return "-";
        }
        try {
            return LocalDate.parse(iso.substring(0, 10)).format(DATE_OUT);
        } catch (Exception e) {
            return iso;
        }
    }

    /** "08:00:00" -> "8:00 AM" */
    public static String time(String t) {
        if (t == null || t.isEmpty()) {
            return "-";
        }
        try {
            return LocalTime.parse(t.length() == 5 ? t : t.substring(0, 8)).format(TIME_OUT);
        } catch (Exception e) {
            return t;
        }
    }

    /** "08:00:00" -> "08:00" (untuk input type=time) */
    public static String timeInput(String t) {
        return (t == null || t.length() < 5) ? "" : t.substring(0, 5);
    }

    /** "Ahmad Hakim Bin Abdullah" -> "AH" */
    public static String initials(String name) {
        if (name == null || name.trim().isEmpty()) {
            return "?";
        }
        String[] parts = name.trim().split("\\s+");
        String result = parts[0].substring(0, 1);
        if (parts.length > 1) {
            result += parts[1].substring(0, 1);
        }
        return result.toUpperCase();
    }

    /** "Ahmad Hakim Bin Abdullah" -> "Ahmad" */
    public static String firstName(String name) {
        if (name == null || name.trim().isEmpty()) {
            return "";
        }
        return name.trim().split("\\s+")[0];
    }

    /** "Pending" from "PENDING" */
    public static String cap(String s) {
        if (s == null || s.isEmpty()) {
            return "";
        }
        return s.substring(0, 1).toUpperCase() + s.substring(1).toLowerCase();
    }

    /** Return " selected" kalau dua nilai sama (untuk <option>) */
    public static String sel(String a, String b) {
        return (a != null && a.equals(b)) ? " selected" : "";
    }

    /** Emoji ikut kategori (kalau program tiada gambar) */
    public static String icon(String category) {
        if (category == null) {
            return "📌";
        }
        switch (category) {
            case "Environment": return "🌿";
            case "Community":   return "🤝";
            case "Charity":     return "💝";
            case "Health":      return "🩸";
            case "Education":   return "📚";
            default:            return "📌";
        }
    }

    /** Tarikh hari ini dalam format yyyy-MM-dd */
    public static String today() {
        return LocalDate.now().toString();
    }
}
