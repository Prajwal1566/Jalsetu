package com.jalsetu.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** Closes the connection pool when Tomcat stops or the app is redeployed. */
@WebListener
public class DBShutdownListener implements ServletContextListener {
    @Override
    public void contextDestroyed(ServletContextEvent e) {
        DBConnection.shutdown();
    }
}
