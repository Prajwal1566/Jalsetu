package com.jalsetu.util;

/** Complaint categories: database value and the label shown to the user. */
public class Categories {
    public static final String[][] ALL = {
        {"LEAKAGE", "Pipeline leakage"},
        {"SHORTAGE", "Water shortage"},
        {"QUALITY", "Water quality"},
        {"NO_SUPPLY", "No supply"},
        {"OTHER", "Other"}
    };

    public static boolean isValid(String value) {
        for (String[] c : ALL) if (c[0].equals(value)) return true;
        return false;
    }

    public static String label(String value) {
        for (String[] c : ALL) if (c[0].equals(value)) return c[1];
        return value == null ? "" : value.replace('_', ' ');
    }
}
