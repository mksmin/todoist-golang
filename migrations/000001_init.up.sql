CREATE SCHEMA IF NOT EXISTS todoapp;

CREATE TABLE todoapp.users
(
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    version      BIGINT NOT NULL DEFAULT 1,
    full_name    TEXT   NOT NULL,
    phone_number TEXT
);


ALTER TABLE todoapp.users
    ADD CONSTRAINT full_name_max_length
        CHECK (char_length(full_name) BETWEEN 3 AND 100),
    ADD CONSTRAINT phone_number_max_length_start_with_plus
        CHECK (
            char_length(phone_number) BETWEEN 10 AND 15
                AND
            phone_number ~ '^\+[0-9]+$'
            );


CREATE TABLE todoapp.tasks
(
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    version        BIGINT      NOT NULL DEFAULT 1,
    title          TEXT        NOT NULL,
    description    TEXT,
    completed      BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at   TIMESTAMPTZ,

    author_user_id BIGINT      NOT NULL REFERENCES todoapp.users (id)
);

ALTER TABLE todoapp.tasks
    ADD CONSTRAINT title_max_length CHECK (
        char_length(title) BETWEEN 1 AND 100
        ),
    ADD CONSTRAINT description_max_length CHECK (
        char_length(description) BETWEEN 1 AND 1000
        ),
    ADD CONSTRAINT completed_at_is_null_if_not_completed CHECK (
        (completed = FALSE
            AND completed_at is NULL)
            OR
        (completed = TRUE
            AND completed_at is NOT NULL
            AND completed_at >= created_at)
        );