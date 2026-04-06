# schemata_validator_nostr (Ruby)

[![Test](https://github.com/nostrability/schemata-validator-ruby/actions/workflows/test.yml/badge.svg)](https://github.com/nostrability/schemata-validator-ruby/actions/workflows/test.yml)
[![Ruby 3.0+](https://img.shields.io/badge/ruby-3.0+-red?style=flat-square)](https://ruby-lang.org)
[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square)](LICENSE)

Ruby validator for [Nostr](https://nostr.com/) protocol JSON schemas. Built on [`schemata_nostr`](https://github.com/nostrability/schemata-ruby) and [`json_schemer`](https://github.com/davishmcclurg/json_schemer) (Draft 7).

## Overview

`schemata_validator_nostr` wraps the `schemata_nostr` embedded JSON Schema definitions with json_schemer validation, exposing ready-to-use module methods for common Nostr data structures. It validates Nostr events by kind and NIP-11 relay information documents.

Validation results separate hard errors (schema violations) from soft warnings (missing schemas for unknown kinds).

## When to use this

JSON Schema validation is [not suited for runtime hot paths](https://github.com/nostrability/schemata#what-is-it-not-good-for). Use this in:

- **CI pipelines** catching schema drift during builds
- **Integration tests** for clients and relays
- **Minitest / RSpec suites** verifying event construction correctness

## Installation

Add to your `Gemfile`:

```ruby
gem 'schemata_validator_nostr', git: 'https://github.com/nostrability/schemata-validator-ruby.git'
gem 'schemata_nostr', path: '../schemata-ruby'
```

Then run:

```bash
bundle install
```

Requires Ruby `>=3.0` and `json_schemer ~> 2.0`.

## Quick Start

```ruby
require 'schemata_validator_nostr'

event = {
  'id' => 'a' * 64,
  'pubkey' => 'b' * 64,
  'created_at' => 1700000000,
  'kind' => 1,
  'tags' => [],
  'content' => 'hello world',
  'sig' => 'c' * 128,
}

result = SchemataValidatorNostr.validate_note(event)
raise "Errors: #{result.errors.map(&:message)}" unless result.valid
# result.errors is empty, result.warnings may flag unknown kinds
```

## API

All methods are module methods on `SchemataValidatorNostr`.

### `SchemataValidatorNostr.validate(schema, data)`

```ruby
def self.validate(schema, data) -> ValidationResult
```

Low-level validator. Compiles a JSON Schema with json_schemer (Draft 7) and validates `data` against it. Strips nested `$id`/`$schema` fields from the schema to prevent resolution issues. Use `validate_note` or `validate_nip11` for common cases.

| Parameter | Type | Description |
|-----------|------|-------------|
| `schema` | `Hash` | A JSON Schema document |
| `data` | `Object` | The data to validate |

### `SchemataValidatorNostr.validate_note(event)`

```ruby
def self.validate_note(event) -> ValidationResult
```

Validates a Nostr event against the schema for its `kind`. The schema is looked up from `schemata_nostr` using the key `kind{N}Schema`. Returns a warning (not an error) if no schema exists for the given kind.

| Parameter | Type | Description |
|-----------|------|-------------|
| `event` | `Hash` | A Nostr event hash |

### `SchemataValidatorNostr.validate_nip11(doc)`

```ruby
def self.validate_nip11(doc) -> ValidationResult
```

Validates a NIP-11 relay information document — the metadata object a relay serves at its HTTP endpoint — against the `nip11Schema`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `doc` | `Hash` | A NIP-11 relay info document |

### `SchemataValidatorNostr.get_schema(key)`

```ruby
def self.get_schema(key) -> Hash or nil
```

Looks up a schema by key from the `schemata_nostr` registry. Returns `nil` if the key doesn't exist.

| Parameter | Type | Description |
|-----------|------|-------------|
| `key` | `String` | Schema registry key (e.g., `"kind1Schema"`, `"pTagSchema"`) |

### `ValidationResult`

```ruby
ValidationResult = Struct.new(:valid, :errors, :warnings, keyword_init: true)
```

- `valid` — `true` if the data passes all schema constraints
- `errors` — schema violations (`Array` of `ValidationError`); empty when `valid` is `true`
- `warnings` — unknown kind / missing schema alerts

### `ValidationError`

```ruby
ValidationError = Struct.new(:instance_path, :keyword, :message, :schema_path, keyword_init: true)
```

## Usage Examples

**Event validation:**

```ruby
result = SchemataValidatorNostr.validate_note({
  'id' => 'a' * 64, 'pubkey' => 'b' * 64, 'created_at' => 1700000000,
  'kind' => 1, 'tags' => [], 'content' => 'hello world', 'sig' => 'c' * 128,
})
assert result.valid
```

**NIP-11 validation:**

```ruby
result = SchemataValidatorNostr.validate_nip11({
  'name' => 'My Relay',
  'supported_nips' => [1, 11],
})
assert result.valid
```

**Direct schema lookup:**

```ruby
schema = SchemataValidatorNostr.get_schema('kind1Schema')
refute_nil schema
```

## Known Limitations

- **Partial kind coverage:** Only event kinds with a corresponding schema in `@nostrability/schemata` can be validated. `validate_note` returns a warning (not an error) when no schema exists for the given kind.
- **No `validate_message`:** Protocol message validation is not yet implemented in this gem.
- **No recursive content validation:** The `content` field of events containing stringified JSON (e.g., kind 0 metadata) is not recursively validated.
- **Alpha accuracy:** False positives and negatives are possible. The underlying schemas are in active development.

## Related Packages

- [`schemata_nostr`](https://github.com/nostrability/schemata-ruby) — Ruby data gem containing embedded schemas and registry
- [`@nostrability/schemata`](https://github.com/nostrability/schemata) — canonical language-agnostic schema definitions
- [`@nostrwatch/schemata-js-ajv`](https://github.com/sandwichfarm/nostr-watch/tree/next/libraries/schemata-js-ajv) — JavaScript/TypeScript validator implementation

## License

[GPL-3.0-or-later](LICENSE)
