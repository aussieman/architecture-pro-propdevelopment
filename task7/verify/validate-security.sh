#!/bin/bash

# Script to validate that secure pods can be deployed

echo "Testing secure privileged pod..."
kubectl apply -f ../secure-manifests/01-secure.yaml
if [ $? -eq 0 ]; then
    echo "SUCCESS: Secure privileged pod deployed."
    kubectl delete -f ../secure-manifests/01-secure.yaml --ignore-not-found=true
else
    echo "ERROR: Secure privileged pod failed to deploy."
fi

echo "Testing secure hostPath pod..."
kubectl apply -f ../secure-manifests/02-secure.yaml
if [ $? -eq 0 ]; then
    echo "SUCCESS: Secure hostPath pod deployed."
    kubectl delete -f ../secure-manifests/02-secure.yaml --ignore-not-found=true
else
    echo "ERROR: Secure hostPath pod failed to deploy."
fi

echo "Testing secure root user pod..."
kubectl apply -f ../secure-manifests/03-secure.yaml
if [ $? -eq 0 ]; then
    echo "SUCCESS: Secure root user pod deployed."
    kubectl delete -f ../secure-manifests/03-secure.yaml --ignore-not-found=true
else
    echo "ERROR: Secure root user pod failed to deploy."
fi

echo "Validation complete."