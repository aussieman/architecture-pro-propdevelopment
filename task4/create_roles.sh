#!/bin/bash

# Скрипт для создания ролей
# Создать namespaces
kubectl create namespace client --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace tennant --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace data --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f roles.yaml

echo "Namespaces и роли созданы"