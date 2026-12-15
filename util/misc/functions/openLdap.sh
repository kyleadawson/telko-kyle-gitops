#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-17
############################################################
installOpenLDAP()
{
    echo "Installing OpenLDAP"
    echo "###################################################"
    echo "yum install -y openldap-servers openldap-clients"
    yum install -y openldap-servers openldap-clients
    echo ""
    echo ""

    echo "Start OpenLDAP"
    echo "###################################################"
    echo "systemctl start slapd"
    echo "systemctl enable slapd"
    systemctl start slapd
    systemctl enable slapd
    echo ""
    echo ""

    echo "Open Firewall for OpenLDAP"
    echo "###################################################"
    echo "firewall-cmd --add-service=ldap --permanent"
    echo "firewall-cmd --reload"
    firewall-cmd --add-service=ldap --permanent
    firewall-cmd --reload    
    echo ""
    echo ""

    
    # After installation, you will need to configure the OpenLDAP server, 
    # including setting up the database, defining the base DN, and creating 
    # the root DN and its password. This typically involves modifying LDIF 
    # files in /etc/openldap/slapd.d/cn=config/ and using ldapmodify to apply changes.
    #/etc/openldap/ldap.conf

}    
removeOpenLDAP()
{
    echo "Stop OpenLDAP"
    echo "###################################################"
    echo "systemctl stop slapd"
    echo "systemctl disable slapd"
    systemctl stop slapd
    systemctl disable slapd
    echo ""
    echo ""
    echo "Remove OpenLDAP"
    echo "###################################################"
    echo "yum remove -y openldap-servers openldap-clients"
    yum remove -y openldap-servers openldap-clients
    echo ""
    echo ""
    
    echo "Remove OpenLDAP files"
    echo "###################################################"
    echo "rm -fR /etc/openldap/"
    rem -fR /etc/openldap/
    echo ""
    echo ""

} 