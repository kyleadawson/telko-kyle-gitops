#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-29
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
printf "\nRestarting DB2 Instances\n"
su - db2inst1 -c "db2stop force;db2start"
printf "\nDropping icndb\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db icndb" 2>/dev/null

printf "\nDropping os1db\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db os1db" 2>/dev/null
printf "\nDropping aeos\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db aeos" 2>/dev/null
printf "\nDropping devos1\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db devos1" 2>/dev/null
printf "\nDropping gcddb\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db gcddb" 2>/dev/null


printf "\nDropping BASDB\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db BASDB" 2>/dev/null

printf "\nDropping AE Playback\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db APPDB" 2>/dev/null
printf "\nDropping AE Engine\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db AAEDB" 2>/dev/null

printf "\nDropping ADP Base\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db adpbase" 2>/dev/null

printf "\nDropping ADP Project 1\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db proj1" 2>/dev/null

printf "\nDropping ADP Project 2\n"
echo "##############################################"
su - db2inst1 -c "db2 drop db proj2" 2>/dev/null