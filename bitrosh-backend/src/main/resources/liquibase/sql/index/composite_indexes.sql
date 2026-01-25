--liquibase formatted sql

--changeset michael-bill:composite_indexes
-- Составной индекс для пагинации сообщений
create index if not exists idx_messages_chat_created_deleted 
on messages(chat_id, created_at desc) 
where is_deleted = false;

-- Составной индекс для поиска непрочитанных сообщений
create index if not exists idx_messages_chat_unread 
on messages(chat_id, created_at) 
where is_read = false and is_deleted = false;

-- Составной индекс для user_workspace (часто используется в запросах)
create index if not exists idx_user_workspace_workspace_user 
on user_workspace(workspace_id, user_id);

-- Составной индекс для chat_user (часто используется)
create index if not exists idx_chat_user_chat_user 
on chat_user(chat_id, user_id);

-- Составной индекс для card (поиск по колонке и workspace)
create index if not exists idx_card_column_workspace 
on card(column_id, created_at desc);

