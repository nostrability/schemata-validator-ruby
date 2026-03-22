require 'minitest/autorun'
require_relative '../lib/schemata_validator_nostr'

class TestValidator < Minitest::Test
  def hex(c, n) = c * n

  def test_get_schema
    refute_nil SchemataValidatorNostr.get_schema('kind1Schema')
    assert_nil SchemataValidatorNostr.get_schema('nonexistent')
  end

  def test_unknown_kind_warning
    event = {'id'=>hex('a',64),'pubkey'=>hex('b',64),'created_at'=>1700000000,'kind'=>99999,'tags'=>[],'content'=>'','sig'=>hex('c',128)}
    r = SchemataValidatorNostr.validate_note(event)
    refute r.valid
    refute_empty r.warnings
  end

  def test_missing_kind
    r = SchemataValidatorNostr.validate_note({'content'=>'hello'})
    refute r.valid
    refute_empty r.errors
  end
end
