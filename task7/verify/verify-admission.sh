#!/bin/bash

# Script to verify that insecure pods are blocked by OPA Gatekeeper

echo "Testing insecure privileged pod..."
kubectl apply -f ../insecure-manifests/01-privileged-pod.yaml
if [ $? -eq 0 ]; then
    echo "ERROR: Privileged pod was allowed!"
    kubectl delete -f ../insecure-manifests/01-privileged-pod.yaml --ignore-not-found=true
else
    echo "SUCCESS: Privileged pod was blocked as expected."
fi

echo "Testing insecure hostPath pod..."
kubectl apply -f ../insecure-manifests/02-hostpath-pod.yaml
if [ $? -eq 0 ]; then
    echo "ERROR: HostPath pod was allowed!"
    kubectl delete -f ../insecure-manifests/02-hostpath-pod.yaml --ignore-not-found=true
else
    echo "SUCCESS: HostPath pod was blocked as expected."
fi

echo "Testing insecure root user pod..."
kubectl apply -f ../insecure-manifests/03-root-user-pod.yaml
if [ $? -eq 0 ]; then
    echo "ERROR: Root user pod was allowed!"
    kubectl delete -f ../insecure-manifests/03-root-user-pod.yaml --ignore-not-found=true
else
    echo "SUCCESS: Root user pod was blocked as expected."
fi

echo "Verification complete."