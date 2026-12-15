connect to adpbase ;
set schema db2inst1 ;

-- Insert the row in TenantInfo table with a placeholder for the schema_version. The version will be updated by a common function
insert into TENANTINFO (tenantid,ontology,tenanttype,dailylimit,rdbmsengine,bacaversion,connstring,dbname,dbuser,tenantdbversion,featureflags) values ( 'proj2', 'ont1', 0, 0, 'DB2', '24.0.1','DSN=proj2;UID=<youruser2>;','proj2','<youruser2>','24.0.1',154366) ;
connect reset ;
