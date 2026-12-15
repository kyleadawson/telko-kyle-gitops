#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-24
############################################################
installPostgresql()
{
    #https://docs.redhat.com/fr/documentation/red_hat_enterprise_linux/9/html/configuring_and_using_database_servers/installing-postgresql_using-postgresql
    echo "Installing postgresql"
    echo "###################################################"
    dnf -y module install postgresql:15/server
    echo ""
    echo ""

    echo "Initialize the database cluster"
    echo "###################################################"
    postgresql-setup --initdb
    echo ""
    echo ""

    echo "Enable remote connections"
    echo "###################################################"
    find /var/lib/pgsql/data/pg_hba.conf -type f | xargs sed -i'' 's|"host    all             all             0.0.0.0/0                md5||g'
    echo "host    all             all             0.0.0.0/0                md5" >> /var/lib/pgsql/data/pg_hba.conf
    find /var/lib/pgsql/data/postgresql.conf -type f | xargs sed -i'' "s|.*listen_addresses.*|listen_addresses = '*'|g"
    echo ""
    echo ""

    echo "Enable Prepared Transactions"
    echo "###################################################"
    find /var/lib/pgsql/data/postgresql.conf -type f | xargs sed -i'' 's|#max_prepared_transactions.*|max_prepared_transactions = 64|g'
    echo ""
    echo ""

    echo "Start postgresql service "
    echo "###################################################"
    systemctl start postgresql.service
    systemctl enable postgresql.service
    echo ""
    echo ""

}    