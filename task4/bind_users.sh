#!/bin/bash

# Скрипт для связывания пользователей с ролями
kubectl apply -f bindings.yaml

echo "Пользователи связаны с ролями"