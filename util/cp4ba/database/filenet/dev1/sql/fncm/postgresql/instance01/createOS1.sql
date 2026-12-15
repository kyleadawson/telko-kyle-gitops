-- create user cp4baid

-- CREATE ROLE :role_name WITH INHERIT LOGIN ENCRYPTED PASSWORD :'role_password';

-- please modify location follow your requirement
create tablespace os1_tbs owner cp4baid location '/pgsqldata/os1';




grant create on tablespace os1_tbs to cp4baid;





-- create database os1
create database os1 owner cp4baid tablespace os1_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c os1;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

CREATE SCHEMA IF NOT EXISTS os1 AUTHORIZATION cp4baid;
GRANT ALL ON schema os1 to cp4baid;


-- create a schema for os1 and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE os1 SET search_path TO cp4baid;
revoke connect on database os1 from public;