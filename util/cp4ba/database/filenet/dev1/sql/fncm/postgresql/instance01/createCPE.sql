-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace cpe_tbs owner cp4baid location '/pgsqldata/cpe';




grant create on tablespace cpe_tbs to cp4baid;





-- create database cpe
create database cpe owner cp4baid tablespace cpe_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c cpe;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for cpe and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE cpe SET search_path TO cp4baid;
revoke connect on database cpe from public;