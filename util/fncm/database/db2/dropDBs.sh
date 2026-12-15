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
printf "\nDropping GCDDB2\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db gcddb2" 2>/dev/null
printf "\nDropping ICNDB2\n"
echo "##############################################"
su - db2inst1 -c "db2 drop database icndb2" 2>/dev/null
printf "\nDropping OS1FNCM\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db OS1FNCM" 2>/dev/null

