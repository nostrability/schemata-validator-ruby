require 'json'
require 'json_schemer'
require 'schemata_nostr'

module SchemataValidatorNostr
  ValidationError = Struct.new(:instance_path, :keyword, :message, :schema_path, keyword_init: true)
  ValidationResult = Struct.new(:valid, :errors, :warnings, keyword_init: true)

  module_function

  def validate(schema, data)
    cleaned = strip_nested_ids(JSON.parse(JSON.generate(schema)), 0)
    schemer = JSONSchemer.schema(cleaned, draft: 'draft7')
    errs = schemer.validate(data).to_a
    if errs.empty?
      ValidationResult.new(valid: true, errors: [], warnings: [])
    else
      errors = errs.map { |e| ValidationError.new(instance_path: e['data_pointer'], keyword: e['type'], message: e['error'], schema_path: e['schema_pointer']) }
      ValidationResult.new(valid: false, errors: errors, warnings: [])
    end
  rescue => e
    ValidationResult.new(valid: false, errors: [ValidationError.new(keyword: 'compilation', message: e.message)], warnings: [])
  end

  def validate_note(event)
    kind = event['kind']
    return ValidationResult.new(valid: false, errors: [ValidationError.new(keyword: 'note', message: "Event missing 'kind' field")], warnings: []) if kind.nil?
    schema = SchemataNostr.get("kind#{kind}Schema")
    return ValidationResult.new(valid: false, errors: [], warnings: [ValidationError.new(keyword: 'note', message: "No schema found for kind #{kind}")]) if schema.nil?
    validate(schema, event)
  end

  def validate_nip11(doc)
    schema = SchemataNostr.get('nip11Schema')
    return ValidationResult.new(valid: false, errors: [ValidationError.new(keyword: 'nip11', message: 'nip11Schema not found')], warnings: []) if schema.nil?
    validate(schema, doc)
  end

  def get_schema(key)
    SchemataNostr.get(key)
  end

  def strip_nested_ids(obj, depth)
    case obj
    when Hash
      obj.delete('$id') if depth > 0
      obj.delete('$schema') if depth > 0
      obj.each { |_, v| strip_nested_ids(v, depth + 1) }
    when Array
      obj.each { |v| strip_nested_ids(v, depth + 1) }
    end
    obj
  end
end
