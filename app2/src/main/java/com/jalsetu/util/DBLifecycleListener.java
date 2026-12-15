package com.jalsetu.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** Prepares Postgres at deployment and closes the pool when the application stops. */
@WebListener
public class DBLifecycleListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent e) {
        DBConnection.initialize();
    }

    @Override
    public void contextDestroyed(ServletContextEvent e) {
        DBConnection.shutdown();
    }
}
