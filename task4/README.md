# Задание 4: Защита доступа к кластеру Kubernetes

## Инструкция по запуску

1. Запустите Minikube:
   ```
   minikube start
   ```

2. Выполните скрипты по порядку для создания пользователей, ролей и привязок:
   ```
   ./create_users.sh
   ./create_roles.sh
   ./bind_users.sh
   ```

3. Для тестирования доступа используйте созданные kubeconfig файлы или команды проверки RBAC. Примеры:
   - Для Igor (dev-client):
     ```
     kubectl --kubeconfig=user_certs/Igor-kubeconfig get pods -n client
     ```
   - Для Olesya (manager-client):
     ```
     kubectl --kubeconfig=user_certs/Olesya-kubeconfig get deployments -n client
     ```
   - Для Pavel (devops):
     ```
     kubectl --kubeconfig=user_certs/Pavel-kubeconfig get nodes
     ```
   - Для Oleg (secops):
     ```
     kubectl --kubeconfig=user_certs/Oleg-kubeconfig get secrets --all-namespaces
     ```

   Проверка ролей и bindings:
   ```
   kubectl get roles -A
   kubectl get rolebindings -A
   kubectl get clusterroles
   kubectl get clusterrolebindings
   ```

   Проверка прав с kubectl auth can-i (используя имена пользователей):
   ```
   # Igor и Olesya могут читать pods в client
   kubectl auth can-i get pods --as Igor -n client
   kubectl auth can-i get pods --as Olesya -n client
   kubectl auth can-i get pods --as Pavel -n client  # Pavel имеет cluster-admin
   kubectl auth can-i get pods --as Oleg -n client   # Oleg не имеет доступа к pods

   # Igor и Olesya могут создавать deployments в client
   kubectl auth can-i create deployments --as Igor -n client
   kubectl auth can-i create deployments --as Olesya -n client

   # Только Pavel может читать nodes (cluster-wide)
   kubectl auth can-i get nodes --as Pavel
   kubectl auth can-i get nodes --as Igor
   ```

## Описание ролей и пользователей

- **Пользователи и группы**:
  - Igor: dev-client
  - Olesya: manager-client
  - Pavel: devops
  - Oleg: secops

- **Роли и полномочия**: См. файл `roles_table.md` для подробностей.

## Файлы
- `roles_table.md`: Таблица ролей, полномочий и групп.
- `create_users.sh`: Скрипт создания пользователей с сертификатами.
- `create_roles.sh`: Скрипт создания namespaces и ролей.
- `bind_users.sh`: Скрипт привязки пользователей к ролям.
- `roles.yaml`: Определения ролей.
- `bindings.yaml`: Привязки ролей к пользователям.
- `user_certs/`: Папка с сертификатами и kubeconfig файлами пользователей.