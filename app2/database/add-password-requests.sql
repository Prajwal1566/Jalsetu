-- Apply once to installations created before password requests were added.
USE jalsetu2;
ALTER TABLE users ADD COLUMN reset_requested_at TIMESTAMP NULL DEFAULT NULL;
