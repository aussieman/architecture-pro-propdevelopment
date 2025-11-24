# Политики безопасности и OPA Gatekeeper

## Шаги
1. **Настройка окружения**
   ```bash
   minikube start
   kubectl apply -f 01-create-namespace.yaml
   
   kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.14/deploy/gatekeeper.yaml
   kubectl apply -f gatekeeper/constraint-templates/
   kubectl apply -f gatekeeper/constraints/
   ```

2. **Небезопасные поды (завершаются ошибкой)**
    ```bash
    kubectl apply -f insecure-manifests/01-privileged-pod.yaml --dry-run=server
    kubectl apply -f insecure-manifests/02-hostpath-pod.yaml --dry-run=server
    kubectl apply -f insecure-manifests/03-root-user-pod.yaml --dry-run=server
    ```

3. **Безопасные поды (завершаются успешно)**
    ```bash
    kubectl apply -f secure-manifests/01-secure.yaml --dry-run=server
    kubectl apply -f secure-manifests/02-secure.yaml --dry-run=server
    kubectl apply -f secure-manifests/03-secure.yaml --dry-run=server
    ```

4. **Запустить верификацию блокировки небезопасных подов:**
   ```bash
   cd verify
   ./verify-admission.sh
   ```

5. **Запустить валидацию развертывания безопасных подов:**
   ```bash
   cd verify
   ./validate-security.sh
   ```