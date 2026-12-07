package com.jalsetu.util;

public class Html {
    /** Escapes text before printing it in a page (prevents script injection). */
    public static String esc(Object o) {
        if (o == null) return "";
        return o.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
