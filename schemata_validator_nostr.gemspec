Gem::Specification.new do |s|
  s.name = 'schemata_validator_nostr'
  s.version = '0.1.0'
  s.summary = 'Nostr protocol JSON schema validator'
  s.files = Dir['lib/**/*']
  s.require_paths = ['lib']
  s.required_ruby_version = '>= 3.0'
  s.license = 'GPL-3.0-or-later'
  s.add_dependency 'json_schemer', '~> 2.0'
end
