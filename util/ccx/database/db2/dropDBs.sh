#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-22
############################################################
#  This will drop DB2 Database
#   Requirements:
#           db2admin rights and local db2 installed
############################################################
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi
printf "\nDropping GCDDB3\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db gcddb3" 2>/dev/null
printf "\nDropping ICNDB3\n"
echo "##############################################"
su - db2inst1 -c "db2 drop database icndb3" 2>/dev/null
printf "\nDropping OS1CCX\n"
echo "##############################################"
su - db2inst1 -c "db2 drop database os1ccx" 2>/dev/null

