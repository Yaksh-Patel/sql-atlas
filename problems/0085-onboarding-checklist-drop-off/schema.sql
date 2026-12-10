CREATE TABLE onboarding_steps (
    step_no   int PRIMARY KEY,
    step_name text NOT NULL
);

CREATE TABLE checklist_events (
    event_id    bigint PRIMARY KEY,
    user_id     int NOT NULL,
    step_no     int NOT NULL,
    action      text NOT NULL,
    occurred_at timestamp NOT NULL
);
