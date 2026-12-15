#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-01-08
############################################################
helpBanner()
{
            echo "Help Menu for node"
            echo "telko Tools"
            echo "###########################################################################################"
            echo "--rebootWorkers                  This will reboot all workers in cluster"
            echo "--rebootMasters                  This will reboot all masters in cluster"
            echo "--reloadCRIO                     This will reload CRIO on each worker node"   
            echo "--clearImageCache                This will clear all image cache on each node" 
            echo "--getNodeDisk                    This will display all disk each node"   
            echo ""
}
ocClearImageCache()
{
    for node in $(oc get nodes -o jsonpath='{.items[*].metadata.name}'); do
        echo "Clearing cache on: $node"
        oc debug node/$node -- chroot /host crictl rmi --prune
    done
    # oc get nodes -o name | xargs -I {} oc debug {} -- chroot /host crictl rmi --prune
}
ocGetNodeDisk()
{
    for node in $(oc get nodes -o jsonpath='{.items[*].metadata.name}'); do
        echo "Disk on: $node"
        oc debug node/$node -- chroot /host lsblk
    done
    # oc get nodes -o name | xargs -I {} oc debug {} -- chroot /host lsblk
}

ocReloadCRIO()
{  
    WORKER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/master' --no-headers | awk '{print $1}')
    for WORKER in ${WORKER_NODES}
    do
        echo "Reload CRIO on: ${WORKER}"
        oc debug node/${WORKER} -- chroot /host systemctl reload crio
    done
    # oc get nodes --selector='!node-role.kubernetes.io/master' -o name | xargs -I {} oc debug {} -- chroot /host systemctl reload crio   
}
ocRebootMasterNodes()
{  
    MASTER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/worker' --no-headers | awk '{print $1}')
    for MASTER in ${MASTER_NODES}
    do
        echo "Reboot Master on: ${MASTER}"
        oc debug node/${MASTER} -- chroot /host systemctl reboot
    done
    # oc get nodes --selector='!node-role.kubernetes.io/worker' -o name | xargs -I {} oc debug {} -- chroot /host systemctl reboot 
}
ocRebootWorkerNodes()
{  
    WORKER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/master' --no-headers | awk '{print $1}')
    for WORKER in ${WORKER_NODES}
    do
        echo "Reboot Worker on: ${WORKER}"
        oc debug node/${WORKER} -- chroot /host systemctl reboot
    done
    # oc get nodes --selector='!node-role.kubernetes.io/master' -o name | xargs -I {} oc debug {} -- chroot /host systemctl reboot  

}

if [ $# ==  0 ]; then
    helpBanner
    exit 0
fi
for arg in "$@"; do
    case ${arg} in
        --rebootWorkers|--rebootworkers)
            ocRebootWorkerNodes
            ;;
        --rebootMasters|--rebootmasters)
            ocRebootMasterNodes
            ;;
        --reloadCRIO|--reloadcrip)
            ocReloadCRIO
            ;;
        --clearImageCache|--clearimagecache)
            ocClearImageCache
            ;;
        --getNodeDisk|--getnodedisk)
            ocGetNodeDisk
            ;;
        --help|--?|?|-?|help|-help|--Help|-Help)
            helpBanner
            ;;
    esac
done