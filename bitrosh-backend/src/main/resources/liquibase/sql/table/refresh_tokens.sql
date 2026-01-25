--liquibase formatted sql

--changeset michael-bill:refresh_tokens_table
create table if not exists refresh_tokens
(
    id bigserial primary key,
    user_id bigint not null references users (id) on delete cascade,
    token text not null unique,
    expires_at timestamptz not null,
    created_at timestamptz not null default current_timestamp
);

create index idx_refresh_tokens_user_id on refresh_tokens(user_id);
create index idx_refresh_tokens_token on refresh_tokens(token);
create index idx_refresh_tokens_expires_at on refresh_tokens(expires_at);

