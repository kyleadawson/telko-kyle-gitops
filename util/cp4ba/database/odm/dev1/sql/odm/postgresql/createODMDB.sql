-- create user cp4baid 
--- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD ':odmpassword';

-- create the database:
CREATE DATABASE odmdb WITH OWNER cp4baid ENCODING 'UTF8';
REVOKE CONNECT ON DATABASE odmdb FROM PUBLIC;

-- Connect to your database and create schema
\c odmdb;
CREATE SCHEMA IF NOT EXISTS ODMDB AUTHORIZATION cp4baid;
GRANT ALL ON schema ODMDB to cp4baid;