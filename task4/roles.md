# Группы пользователей

* secops - специалист по информационной безопасности
* devops - девопс инженер
* dev-client - разработчик приложений для клиентов (namespace client)
* manager-client - менеджер команды разработчиков приложений для клиентов (namespace client)
* dev-tennant - разработчик приложений для собственников (namespace tennant)
* manager-tennant - менеджер команды разработчиков приложений для собственников (namespace tennant)
* data-analyst - бизнес-аналитик (namespace data)
* maintenance - инженер по экспулатации

# Пользователи и группы

* Igor: dev-client
* Olesya: manager-client
* Pavel: devops
* Oleg: secops

# Роли

| Роль              | Полномочия                                                                 | Группы пользователей                          |
|-------------------|-----------------------------------------------------------------------------|-----------------------------------------------|
| SecOps            | Просмотр секретов, аудит логов, управление политиками безопасности (RBAC) | secops                                       |
| DevOps            | Полный доступ к кластеру (cluster-admin)                                   | devops                                       |
| Cluster Viewer    | Только чтение всех ресурсов кластера                                       | maintenance                                   |
| Namespace Admin   | Полный доступ к ресурсам в своем namespace (deploy, delete, manage all)    | manager-client (namespace client), manager-tennant (namespace tennant) |
| Namespace Developer | Развертывание приложений, просмотр логов, управление pods в namespace      | dev-client (namespace client), dev-tennant (namespace tennant) |
| Data Analyst      | Только чтение ресурсов в namespace data                                    | data-analyst (namespace data)                 |