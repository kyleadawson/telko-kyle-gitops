-- create user cp4baid
-- CREATE ROLE :role_name WITH INHERIT LOGIN ENCRYPTED PASSWORD :'role_password';

-- please modify location follow your requirement
create tablespace os3_tbs owner cp4baid location '/pgsqldata/os3';




grant create on tablespace os3_tbs to cp4baid;





-- create database os3
create database os3 owner cp4baid tablespace os3_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c os3;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

CREATE SCHEMA IF NOT EXISTS os3 AUTHORIZATION cp4baid;
GRANT ALL ON schema os3 to cp4baid;

-- create a schema for os3 and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE os3 SET search_path TO cp4baid;
revoke connect on database os3 from public;