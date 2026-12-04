# README

## Database setup

The app uses PostgreSQL. In development and test, Rails loads the matching
`.env.development` or `.env.test` file automatically. Copy the corresponding
`.env.*.example` file and adjust the PostgreSQL connection settings for your
machine. Keep the actual `.env` files local; they are git-ignored.

Production connection settings are supplied through deployment environment
variables: set `DB_NAME`, `DB_HOST`, and `DB_USERNAME` in the `env.clear`
section of `config/deploy.yml`, and provide `DB_PASSWORD` through Kamal secrets.
The database role must be allowed to create databases for the initial setup.

Prepare the development database and apply migrations with:

```sh
bin/rails db:prepare
```

The existing SQLite database file in `storage/` is not automatically copied to
PostgreSQL.

## Tests

The project uses RSpec. Run the suite with:

```sh
bundle exec rspec
```

In development, outbound emails are written to `tmp/mails` so password-reset
messages can be inspected without configuring SMTP. Configure a real mail
delivery provider before deploying.

## SaaS implementation

The technical implementation plan and milestone checklist are maintained in
[IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).
