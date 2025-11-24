#!/bin/bash

# Скрипт для создания пользователей с сертификатами
# Предполагается, что Minikube запущен и kubectl настроен

mkdir -p user_certs
cd user_certs

# Генерировать CA ключ и сертификат
openssl genrsa -out ca.key 2048
openssl req -new -x509 -days 365 -key ca.key -sha256 -out ca.crt -subj "/CN=Kubernetes-CA/O=propdevelopment"

# Список пользователей
users=("Igor" "Olesya" "Pavel" "Oleg")

for user in "${users[@]}"; do
  echo "Создание пользователя: $user"

  # Генерировать приватный ключ пользователя
  openssl genrsa -out ${user}.key 2048

  # Создать CSR
  openssl req -new -key ${user}.key -out ${user}.csr -subj "/CN=${user}/O=propdevelopment"

  # Подписать сертификат с CA
  openssl x509 -req -in ${user}.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out ${user}.crt -days 365 -sha256

  # Создать kubeconfig для пользователя
  kubectl config set-cluster minikube --certificate-authority=ca.crt --embed-certs=true --server=$(kubectl config view --minify --output 'jsonpath={.clusters[0].cluster.server}') --kubeconfig=${user}-kubeconfig
  kubectl config set-credentials ${user} --client-certificate=${user}.crt --client-key=${user}.key --embed-certs=true --kubeconfig=${user}-kubeconfig
  kubectl config set-context ${user}-context --cluster=minikube --user=${user} --kubeconfig=${user}-kubeconfig
  kubectl config use-context ${user}-context --kubeconfig=${user}-kubeconfig

  echo "Kubeconfig для $user создан: user_certs/${user}-kubeconfig"
done

cd ..
echo "Пользователи созданы. Kubeconfig файлы в папке user_certs: Igor-kubeconfig, Olesya-kubeconfig, Pavel-kubeconfig, Oleg-kubeconfig"