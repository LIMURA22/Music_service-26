# Melotoria — медиасервис для музыкантов

Rails 8.1, SQLite, Devise, CanCanCan, CarrierWave.

## Запуск

```bash
bundle install
bin/rails db:migrate
bin/rails db:seed   # ВНИМАНИЕ: пересоздаёт базу с тестовыми данными
bin/rails server
```

Тесты: `bin/rails test`

## API для мини-приложения VK (только чтение)

Базовый адрес: `/api/v1`. Ответ: `{ "data": ..., "meta": {...} }`, ошибка: `{ "error": { "status", "message" } }`.
CORS открыт для доменов `*.vk-apps.com`, `vk.com`, `m.vk.com` и `localhost` (дополнительные — через `CORS_ORIGINS`).

| Метод | Адрес | Что отдаёт |
|---|---|---|
| GET | `/api/v1` | список эндпоинтов |
| GET | `/api/v1/posts` | лента одобренных постов |
| GET | `/api/v1/posts/:id` | пост: текст, медиа, «хлебные крошки», дерево комментариев |
| GET | `/api/v1/posts/:post_id/comments` | комментарии с ответами |
| GET | `/api/v1/categories` | дерево разделов с количеством постов |
| GET | `/api/v1/categories/:slug` | раздел (например, `instrumenty`) |
| GET | `/api/v1/tags`, `/api/v1/tags/:id` | теги |
| GET | `/api/v1/users/:id` | публичный профиль музыканта (без email) |
| GET | `/api/v1/collab_boards`, `/:id` | объявления о коллаборациях |
| GET | `/api/v1/communities`, `/:id` | сообщества и участники |

Параметры ленты: `category` (slug или id, с подразделами), `tag`, `type` (`article`, `track`, `video`, `collab`),
`author`, `community`, `q` (поиск), `sort` (`new`, `popular`, `discussed`, `viewed`), `page`, `per_page` (до 50).

Пример: `/api/v1/posts?category=instrumenty&tag=новичкам&sort=popular`
