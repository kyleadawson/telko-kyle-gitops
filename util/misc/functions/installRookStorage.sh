#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will install cpeh storage
#   Requirements:
#           git installed
#           oc access to cluster with cluster admin privileges
############################################################
cd /tmp
rm -fR rook
git clone --depth 1 -b v1.16.5 https://github.com/rook/rook.git

uninstall()
{
    ############################################################
    #Remove everything 
    ############################################################
    for CRD in $(kubectl get crd -n rook-ceph | awk '/ceph.rook.io/ {print $1}'); do
        kubectl get -n rook-ceph "$CRD" -o name | \
        xargs -I {} kubectl patch -n rook-ceph {} --type merge -p '{"metadata":{"finalizers": []}}'
    done
    kubectl api-resources --verbs=list --namespaced -o name \
      | xargs -n 1 kubectl get --show-kind --ignore-not-found -n rook-ceph
    kubectl -n rook-ceph patch configmap rook-ceph-mon-endpoints --type merge -p '{"metadata":{"finalizers": []}}'
    kubectl -n rook-ceph patch secrets rook-ceph-mon --type merge -p '{"metadata":{"finalizers": []}}'
    oc delete -f toolbox.yaml
    oc delete -f ./csi/cephfs/pvc.yaml
    oc delete -f ./csi/cephfs/storageclass.yaml
    oc delete -f filesystem.yaml
    oc delete -f ./csi/rbd/pvc.yaml
    oc delete -f ./csi/rbd/storageclass.yaml
    oc delete -f cluster.yaml
    oc delete -f operator-openshift.yaml  
    oc delete -f crds.yaml
    oc delete -f common.yaml
}

if [ "${1}" == "uninstall" ] ; then
    uninstall
    exit 0
fi
if [ "${1}" == "reinstall" ] ; then
    uninstall
fi

#Install
###########################
cd rook/deploy/examples
oc create -f common.yaml
oc create -f crds.yaml
oc create -f operator-openshift.yaml
oc create -f cluster.yaml
oc create -f ./csi/rbd/storageclass.yaml
oc create -f ./csi/rbd/pvc.yaml
oc create -f filesystem.yaml
oc create -f ./csi/cephfs/storageclass.yaml
oc create -f ./csi/cephfs/pvc.yaml
oc create -f toolbox.yaml
oc patch storageclass rook-cephfs -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'







