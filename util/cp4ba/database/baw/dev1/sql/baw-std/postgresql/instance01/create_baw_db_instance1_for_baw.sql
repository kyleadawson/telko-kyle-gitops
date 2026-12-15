-- Built with case scripts 24.0.5
-- create the user
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- create the database:
CREATE DATABASE bawdb WITH OWNER cp4baid ENCODING 'UTF8';

-- Connect to your database and create schema
\c bawdb;
CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;