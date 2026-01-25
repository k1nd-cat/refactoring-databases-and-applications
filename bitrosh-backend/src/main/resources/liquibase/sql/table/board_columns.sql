--liquibase formatted sql

--changeset michael-bill:board_columns_table
create table if not exists board_columns
(
    id bigserial primary key,
    workspace_id varchar(128) references workspace (name) not null,
    title varchar(256) check (char_length(title) >= 1) not null,
    level integer not null,
    color varchar(7) not null,
    card_count integer not null default 0,

    unique (workspace_id, level)
);

create index idx_board_columns_workspace_id on board_columns(workspace_id);
