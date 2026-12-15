-- Built with case scripts 24.0.5
-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace icndb1_tbs owner cp4baid location '/pgsqldata/icndb1';
grant create on tablespace icndb1_tbs to cp4baid;

-- create database icndb1
create database icndb1 owner cp4baid tablespace icndb1_tbs template template0 encoding UTF8 ;

\c icndb1;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for icndb1 and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE icndb1 SET search_path TO cp4baid;
revoke connect on database icndb1 from public;