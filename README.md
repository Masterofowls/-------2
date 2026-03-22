# Деплой Redmine на Fly.io с помощью Ansible

Проект автоматизирует развёртывание [Redmine](https://hub.docker.com/_/redmine) на платформе [Fly.io](https://fly.io) с использованием Ansible.

## Архитектура

```
┌─────────────────────────────────────────────────┐
│                   Fly.io Cloud                  │
│                                                 │
│  ┌──────────────┐       ┌───────────────────┐   │
│  │   Redmine    │──────▶│  Fly Postgres DB  │   │
│  │  (Docker)    │       │   (Managed)       │   │
│  │  port 3000   │       │   port 5432       │   │
│  └──────────────┘       └───────────────────┘   │
│         │                                       │
│  https://redmine-ansible-deploy.fly.dev         │
└─────────────────────────────────────────────────┘
         ▲
         │  flyctl deploy
         │
┌─────────────────────┐
│   Локальная машина   │
│                     │
│  Ansible Playbook   │
│  ─────────────────  │
│  1. flyio_setup     │
│  2. flyio_database  │
│  3. flyio_secrets   │
│  4. flyio_deploy    │
└─────────────────────┘
```

## Предварительные требования

1. **Fly.io CLI** (`flyctl`) — [установка](https://fly.io/docs/flyctl/install/)
2. **Ansible** >= 2.12 — `pip install ansible`
3. **Docker** — для локальной сборки образа
4. **Аккаунт Fly.io** — [регистрация](https://fly.io/app/sign-up)

## Быстрый старт

### 1. Установка зависимостей

```powershell
# Установка flyctl (Windows)
powershell -Command "iwr https://fly.io/install.ps1 -useb | iex"

# Установка Ansible
pip install ansible
```

### 2. Авторизация в Fly.io

```powershell
flyctl auth login
```

### 3. Настройка переменных

Отредактируйте файл `group_vars/all.yml`:

| Переменная | Описание | По умолчанию |
|---|---|---|
| `flyio_app_name` | Имя приложения на Fly.io | `redmine-ansible-deploy` |
| `flyio_region` | Регион развёртывания | `ams` |
| `flyio_org` | Организация Fly.io | `personal` |
| `flyio_db_name` | Имя кластера PostgreSQL | `redmine-ansible-db` |
| `redmine_secret_key` | Секретный ключ Rails | `change_me_...` |

### 4. Деплой

**Linux/macOS:**
```bash
ansible-playbook playbooks/deploy.yml
```

**Windows (через Docker-обёртку):**
```powershell
.\run-ansible.ps1 playbooks/deploy.yml
```

После завершения Redmine будет доступен по адресу:
**https://redmine-ansible-deploy.fly.dev**

## Доступные плейбуки

| Плейбук | Описание | Команда |
|---|---|---|
| `deploy.yml` | Полный деплой (инфра + приложение) | `ansible-playbook playbooks/deploy.yml` |
| `setup.yml` | Только инфраструктура (без деплоя) | `ansible-playbook playbooks/setup.yml` |
| `status.yml` | Проверка статуса | `ansible-playbook playbooks/status.yml` |
| `destroy.yml` | Удаление всех ресурсов | `ansible-playbook playbooks/destroy.yml` |

> **Windows:** замените `ansible-playbook` на `.\run-ansible.ps1`

## Структура проекта

```
.
├── Dockerfile                    # Docker-образ Redmine
├── fly.toml                      # Конфигурация Fly.io
├── Dockerfile.ansible            # Docker-образ для запуска Ansible
├── run-ansible.ps1               # Windows-обёртка для Ansible
├── ansible.cfg                   # Конфигурация Ansible
├── inventory/
│   └── hosts.yml                 # Инвентори (localhost)
├── group_vars/
│   └── all.yml                   # Переменные проекта
├── roles/
│   ├── flyio_setup/              # Создание приложения
│   │   └── tasks/main.yml
│   ├── flyio_database/           # Создание PostgreSQL
│   │   └── tasks/main.yml
│   ├── flyio_secrets/            # Настройка секретов
│   │   └── tasks/main.yml
│   └── flyio_deploy/             # Деплой Docker-образа
│       └── tasks/main.yml
├── playbooks/
│   ├── deploy.yml                # Полный деплой
│   ├── setup.yml                 # Только инфраструктура
│   ├── status.yml                # Проверка статуса
│   └── destroy.yml               # Удаление ресурсов
└── README.md
```

## Роли Ansible

### `flyio_setup`
- Проверяет наличие и авторизацию `flyctl`
- Создаёт приложение на Fly.io

### `flyio_database`
- Создаёт управляемый кластер PostgreSQL
- Привязывает базу данных к приложению (автоматически устанавливает `DATABASE_URL`)

### `flyio_secrets`
- Устанавливает секретные переменные окружения (`SECRET_KEY_BASE`, `RAILS_ENV`)

### `flyio_deploy`
- Собирает Docker-образ и деплоит на Fly.io
- Отображает статус и URL приложения

## Пользовательские настройки

### Смена региона

Доступные регионы Fly.io: `ams` (Амстердам), `fra` (Франкфурт), `waw` (Варшава), `hel` (Хельсинки) и [другие](https://fly.io/docs/reference/regions/).

```yaml
# group_vars/all.yml
flyio_region: "fra"
```

### Масштабирование

```powershell
# Увеличить память VM
flyctl scale memory 1024 --app redmine-ansible-deploy

# Добавить второй инстанс
flyctl scale count 2 --app redmine-ansible-deploy
```

### Привязка домена

```powershell
# Добавить свой домен
flyctl certs create example.com --app redmine-ansible-deploy
```

## Удаление

```powershell
ansible-playbook playbooks/destroy.yml
```

Плейбук запросит подтверждение перед удалением.

## Технологии

- **[Redmine](https://www.redmine.org/)** — система управления проектами
- **[Docker](https://www.docker.com/)** — контейнеризация
- **[Ansible](https://www.ansible.com/)** — автоматизация инфраструктуры
- **[Fly.io](https://fly.io/)** — облачная платформа
- **[PostgreSQL](https://www.postgresql.org/)** — база данных
