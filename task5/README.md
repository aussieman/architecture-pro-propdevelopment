# Управление трафиком внутри кластера Kubernetes

## Описание
Настраиваются сетевые политики для изоляции трафика между сервисами в кластере Kubernetes. Развёрнуты четыре сервиса на базе Nginx с метками ролей, и политики разрешают трафик только между соответствующими парами.

**Примечание:** Для корректной работы NetworkPolicy в Minikube необходимо установить Calico CNI: `minikube start --network-plugin=cni --cni=calico`. По умолчанию Minikube использует kindnet, который не полностью поддерживает NetworkPolicy.

## Сервисы
- `front-end-app`: role=front-end
- `back-end-api-app`: role=back-end-api
- `admin-front-end-app`: role=admin-front-end
- `admin-back-end-api-app`: role=admin-back-end-api

## Команды создания сервисов
Разверните сервисы в namespace `default`:
```
kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80
kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port 80
```

## Применение сетевых политик
Примените политики из файла `non-admin-api-allow.yaml`:
```
kubectl apply -f non-admin-api-allow.yaml
```

Политики:
- Разрешают bidirectional трафик между `front-end` - `back-end-api` и `admin-front-end` - `admin-back-end-api`.
- Разрешают egress к DNS сервису (kube-dns) для всех pods, чтобы обеспечить разрешение имён.
- Блокируют весь остальной трафик (default deny).

## Тестирование
Используйте временные labeled pods для тестирования трафика. Они будут иметь labels, соответствующие ролям, и смогут проверять доступ согласно политикам.

### Разрешённый трафик (должен работать):
- Test pod с role=front-end к back-end-api-app:
  ```
  kubectl run test-frontend --rm -i --image=alpine --labels=role=front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://back-end-api-app"
  ```
- Test pod с role=back-end-api к front-end-app:
  ```
  kubectl run test-backend --rm -i --image=alpine --labels=role=back-end-api --restart=Never -- sh -c "wget -qO- --timeout=2 http://front-end-app"
  ```
- Test pod с role=admin-front-end к admin-back-end-api-app:
  ```
  kubectl run test-admin-frontend --rm -i --image=alpine --labels=role=admin-front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://admin-back-end-api-app"
  ```
- Test pod с role=admin-back-end-api к admin-front-end-app:
  ```
  kubectl run test-admin-backend --rm -i --image=alpine --labels=role=admin-back-end-api --restart=Never -- sh -c "wget -qO- --timeout=2 http://admin-front-end-app"
  ```

### Запрещённый трафик (должен таймаутиться):
- Test pod с role=front-end к admin-back-end-api-app:
  ```
  kubectl run test-frontend-forbidden --rm -i --image=alpine --labels=role=front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://admin-back-end-api-app"
  ```
- Test pod с role=admin-front-end к back-end-api-app:
  ```
  kubectl run test-admin-forbidden --rm -i --image=alpine --labels=role=admin-front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://back-end-api-app"
  ```
- Test pod с role=admin-front-end к front-end-app:
  ```
  kubectl run test-admin-to-frontend --rm -i --image=alpine --labels=role=admin-front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://front-end-app"
  ```
- Test pod с role=front-end к admin-front-end-app:
  ```
  kubectl run test-frontend-to-admin --rm -i --image=alpine --labels=role=front-end --restart=Never -- sh -c "wget -qO- --timeout=2 http://admin-front-end-app"
  ```

Ожидаемый результат: wget возвращает HTML от Nginx для разрешённых, таймаут для запрещённых.

## Файлы
- `non-admin-api-allow.yaml`: Сетевые политики для изоляции трафика.