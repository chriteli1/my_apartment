# README

## Database setup

The app uses PostgreSQL. Install and start PostgreSQL, then set `DB_USERNAME`
and `DB_PASSWORD` in your shell or local environment manager. The username
defaults to `postgres`; `DB_HOST` defaults to `localhost`.

Prepare the development database and apply migrations with:

```sh
bin/rails db:prepare
```

The existing SQLite database file in `storage/` is not automatically copied to
PostgreSQL.
