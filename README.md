# schemata_validator_nostr

[![Test](https://github.com/nostrability/schemata-validator-ruby/actions/workflows/test.yml/badge.svg)](https://github.com/nostrability/schemata-validator-ruby/actions/workflows/test.yml)

Ruby validator for [Nostr](https://nostr.com/) JSON schemas. Uses [json_schemer](https://github.com/davishmcclurg/json_schemer).

## When to use this
JSON Schema validation is [not suited for runtime hot paths](https://github.com/nostrability/schemata#what-is-it-not-good-for). Use in **CI and integration tests**.

## License
GPL-3.0-or-later
