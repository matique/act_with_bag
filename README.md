# ActWithBag

[![Gem Version](https://img.shields.io/gem/v/act_with_bag?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/act_with_bag)
[![Downloads](https://img.shields.io/gem/dt/act_with_bag?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/act_with_bag)
[![GitHub Build](https://img.shields.io/github/actions/workflow/status/matique/act_with_bag/rake.yml?logo=github)](https://github.com/matique/act_with_bag/actions/workflows/rake.yml)
[![Ruby Style Guide](https://img.shields.io/badge/code_style-standard-168AFE.svg)](https://github.com/standardrb/standard)
[![MIT License](https://img.shields.io/badge/license-MIT-168AFE.svg)](http://choosealicense.com/licenses/mit/)

Flexible attributes for `ActiveRecord` models.

*ActWithBag* adds dynamically defined accessors for attributes stored
in a single YAML-serialized database column.

It is useful for optional or evolving model attributes
that do not justify individual database columns or migrations.

## Installation

Add to your Gemfile:

~~~ruby
gem "act_with_bag"
~~~

Run `bundle install`.

Add one column to the relevant table:

~~~ruby
class AddBagToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :bag, :text
  end
end
~~~

All bag attributes are stored as YAML in this column.

No further migrations are required when adding or removing bag attributes.

## Usage

Define bag attributes in an ActiveRecord model:

~~~ruby
class Order < ActiveRecord::Base
  add_to_bag(
    :name,
    :color,
    quantity: :integer,
    price: :float,
    active: :boolean,
    birthday: :date
  )
end
~~~

Attributes are stored together in the YAML-backed bag column.
They are accessed through generated getters and setters.

Additional attributes can be defined or removed without database migrations.

### Types

Boolean and Date attributes require explicit typing.

Untyped attributes accept any values supported by YAML serialization:

~~~ruby
order.colors = ["red", "yellow"]
order.settings = {enabled: true, quantity: 10}
~~~

The types `:integer`, `:float` and `:string` convert values
using `to_i`, `to_f` and `to_s`, respectively, before storing them.
These are convenience conversions, not validations.

Boolean attributes return `false` when unset.
Assigning a false value removes the corresponding key from the bag.

Assigning `nil` to any bag attribute removes its key.

### Date attributes

Rails date parameters require additional processing before mass assignment.

Use `Order.merge` to convert the separate date components into Date objects:

~~~ruby
params = Order.merge({}, params)
~~~

Incomplete or invalid dates become `nil`.
Date handling is limited and requires additional care.

### Removing obsolete attributes

Attributes can be removed automatically before saving:

~~~ruby
delete_from_bag :field
~~~

Existing records are not modified automatically.
The attribute is removed when the corresponding record is next saved.

## Existing attributes

Existing database attributes and model methods take precedence
over generated bag accessors.

*ActWithBag* does not intentionally overwrite existing attributes or methods.

## Single Table Inheritance

Bag accessors are inherited by subclasses.

~~~ruby
class User < ActiveRecord::Base
  add_to_bag :name, birthday: :date
end

class Administrator < User
  add_to_bag :access_key
end
~~~

The subclass inherits the parent's accessors
and can define additional attributes.

The parent does not receive accessors defined exclusively by the subclass.

Calling `add_to_bag` in a subclass also configures bag serialization
for that model.

## YAML security

*ActWithBag* uses `ActiveRecord` YAML serialization:

~~~ruby
serialize :bag, type: Hash, coder: YAML
~~~

Modern Rails versions restrict YAML deserialization to permitted classes.

Depending on the values stored, additional classes may need to be permitted:

~~~ruby
config.active_record.yaml_column_permitted_classes = [Symbol, Time, Date]
~~~

Use the minimum set of permitted classes required by your application.

Avoid enabling unrestricted YAML deserialization:

~~~ruby
config.active_record.use_yaml_unsafe_load = true
~~~

Unrestricted YAML deserialization can introduce security risks.

## Limitations

- Bag attributes are not individual database columns.
- SQL queries, indexes and database constraints
  cannot directly access individual bag attributes.
- Individual bag attributes
  do not have independent ActiveRecord dirty tracking.
- ActiveRecord tracks changes through the underlying bag column.
- Untyped attributes depend on the values supported by YAML serialization.
- Integer and float conversions are convenience conversions, not validations.
- Boolean false values are represented by missing keys.
- Date attributes require additional parameter processing.
- `delete_from_bag` removes values when the corresponding record is saved.

For frequently queried attributes
or fields requiring database constraints,
ordinary database columns are generally more appropriate.

## Tests

~~~shgemspec
bundle exec rake
gem "rails"~~~

group :development do## License
  gem "benchmark-ips"
  gem "memory_profiler"Copyright (c) 2009-2026 Dittmar Krall (www.matiq.com),
endreleased under the [MIT license](https://opensource.org/licenses/MIT).

group :test do
  gem "cuco", require: false
  gem "minitest"
  gem "minitest-spec-rails"
  gem "ricecream", require: false
  gem "simplecov", require: false
  gem "sqlite3"
  gem "standard", require: false
end
# see also https://github.com/whitequark/parser/blob/master/.github/workflows/test.yml
name: Rake

on: [push]

jobs:
  test:
    strategy:
      fail-fast: false
      matrix:
        ruby_version: [head, "3.4"]

    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v6

      - name: Set up Ruby
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: ${{ matrix.ruby_version }}
          bundler-cache: true

      - name: Run tests
        run: bundle exec rake
lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "act_with_bag/version"

Gem::Specification.new do |s|
  s.name = "act_with_bag"
  s.version = ActWithBag::VERSION
  s.summary = "Flexible attributes for ActiveRecord models"
  s.description = "Add YAML-backed attributes to ActiveRecord models."
  s.authors = ["Dittmar Krall"]
  s.email = ["dittmar.krall@matiq.com"]
  s.homepage = "https://github.com/matique/act_with_bag"
  s.license = "MIT"

  s.platform = Gem::Platform::RUBY
  s.required_ruby_version = ">= 3"

  s.files = `git ls-files -z`.split("\x0")
  s.require_paths = ["lib"]

  s.add_dependency "activerecord", ">= 7.0"

  s.add_development_dependency "bundler"
  s.add_development_dependency "rake"
  s.add_development_dependency "combustion"
  s.add_development_dependency "minitest"
end
# ActWithBag

[-
[Gem Version](https://img.shields.io/gem/v/act_with_bag?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/act_with_bag)
[-
[Downloads](https://img.shields.io/gem/dt/act_with_bag?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/act_with_bag)
[-
[GitHub Build](https://img.shields.io/github/actions/workflow/status/matique/act_with_bag/rake.yml?logo=github)](https://github.com/matique/act_with_bag/actions/workflows/rake.yml)
[-
[Ruby Style Guide](https://img.shields.io/badge/code_style-standard-168AFE.svg)](https://github.com/standardrb/standard)
[-
[MIT License](https://img.shields.io/badge/license-MIT-168AFE.svg)](http://choosealicense.com/licenses/mit/)

Flexible attributes for `ActiveRecord` models.

*ActWithBag* adds dynamically defined accessors for attributes stored
in a single YAML-serialized database column.

It is useful for optional or evolving model attributes
that do not justify individual database columns or migrations.

## Installation

Add to your Gemfile:

~~~ruby
gem "act_with_bag"
~~~

Run `bundle install`.

Add one column to the relevant table:

~~~ruby
class AddBagToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :bag, :text
  end
end
~~~

All bag attributes are stored as YAML in this column.

No further migrations are required when adding or removing bag attributes.

## Usage

Define bag attributes in an ActiveRecord model:

~~~ruby
class Order < ActiveRecord::Base
  add_to_bag(
    :name,
    :color,
    quantity: :integer,
    price: :float,
    active: :boolean,
    birthday: :date
  )
end
~~~

Attributes are stored together in the YAML-backed bag column.
They are accessed through generated getters and setters.

Additional attributes can be defined or removed without database migrations.

### Types

Boolean and Date attributes require explicit typing.

Untyped attributes accept any values supported by YAML serialization:

~~~ruby
order.colors = ["red", "yellow"]
order.settings = {enabled: true, quantity: 10}
~~~

The types `:integer`, `:float` and `:string` convert values
using `to_i`, `to_f` and `to_s`, respectively, before storing them.
These are convenience conversions, not validations.

Boolean attributes return `false` when unset.
Assigning a false value removes the corresponding key from the bag.

Assigning `nil` to any bag attribute removes its key.

### Date attributes

Rails date parameters require additional processing before mass assignment.

Use `Order.merge` to convert the separate date components into Date objects:

~~~ruby
params = Order.merge({}, params)
~~~

Incomplete or invalid dates become `nil`.
Date handling is limited and requires additional care.

### Removing obsolete attributes

Attributes can be removed automatically before saving:

~~~ruby
delete_from_bag :field
~~~

Existing records are not modified automatically.
The attribute is removed when the corresponding record is next saved.

## Existing attributes

Existing database attributes and model methods take precedence
over generated bag accessors.

*ActWithBag* does not intentionally overwrite existing attributes or methods.

## Single Table Inheritance

Bag accessors are inherited by subclasses.

~~~ruby
class User < ActiveRecord::Base
  add_to_bag :name, birthday: :date
end

class Administrator < User
  add_to_bag :access_key
end
~~~

The subclass inherits the parent's accessors
and can define additional attributes.

The parent does not receive accessors defined exclusively by the subclass.

Calling `add_to_bag` in a subclass also configures YAML serialization
for that model.

## YAML security

*ActWithBag* uses `ActiveRecord` YAML serialization:

~~~ruby
serialize :bag, type: Hash, coder: YAML
~~~

Modern Rails versions restrict YAML deserialization to permitted classes.

Depending on the values stored, additional classes may need to be permitted:

~~~ruby
config.active_record.yaml_column_permitted_classes = [Symbol, Time, Date]
~~~

Use the minimum set of permitted classes required by your application.

Avoid enabling unrestricted YAML deserialization:

~~~ruby
config.active_record.use_yaml_unsafe_load = true
~~~

Unrestricted YAML deserialization can introduce security risks.

## Limitations

- Bag attributes are not individual database columns.
- SQL queries, indexes and database constraints
  cannot directly access individual bag attributes.
- Individual bag attributes
  do not have independent ActiveRecord dirty tracking.
- ActiveRecord tracks changes through the underlying bag column.
- Untyped attributes depend on the values supported by YAML serialization.
- Integer and float conversions are convenience conversions, not validations.
- Boolean false values are represented by missing keys.
- Date attributes require additional parameter processing.
- `delete_from_bag` removes values when the corresponding record is saved.

For frequently queried attributes
or fields requiring database constraints,
ordinary database columns are generally more appropriate.

## Tests

~~~sh
bundle exec rake
~~~

## License

Copyright (c) 2009-2026 Dittmar Krall (www.matiq.com),
released under the [MIT license](https://opensource.org/licenses/MIT).
# ActWithBag &mdash; Quick Reference

Flexible attributes for `ActiveRecord`
without additional database columns or migrations.

## Installation

~~~ruby
# Gemfile
gem "act_with_bag"
~~~

Add one YAML-backed column:

~~~ruby
class AddBagToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :bag, :text
  end
end
~~~

## Define Bag Attributes

~~~ruby
class Order < ActiveRecord::Base
  add_to_bag(
    :name,
    :color,
    quantity: :integer,
    price: :float,
    active: :boolean,
    birthday: :date
  )
end
~~~

Use the generated accessors much like ordinary model attributes:

~~~ruby
order.name = "Example"
order.quantity = "5"  # => 5 (during storage)
order.price = "1.23"  # => 1.23 (during storage)
order.active = true

order.save-

~~~

## Supported types

| Type | Behavior |
| :--- | :------- |
| Untyped  | Any permitted YAML-supported value |
| :integer | .to_i conversion |
| :float   | .to_f conversion |
| :string  | .to_s conversion |
| :boolean | Boolean getter and predicate; false values aren't stored |
| :date    | Date conversion; requires parameter processing |

Integer and float conversions are convenience conversions, not validations.

Boolean attributes return `false` when uninitialized.
Assigning `false` removes the corresponding key from the bag.

## Removing Attributes

Assigning `nil` removes an attribute from the bag:

~~~ruby
order.name = nil
~~~

To permanently remove a bag attribute whenever a record is saved:

~~~ruby
class Order < ActiveRecord::Base
  add_to_bag :name, :color, :obsolete

  delete_from_bag :obsolete
end
~~~

Multiple attributes can be removed:

~~~ruby
delete_from_bag :obsolete, :deprecated_field
~~~

Deletion affects records when they are saved.
Existing records are not modified automatically.

## Existing attributes

Existing database columns and model methods take precedence.
*ActWithBag* does not overwrite them.

## STI

Bag attributes are inherited:

~~~ruby
class User < ActiveRecord::Base
  add_to_bag :name
end

class Administrator < User
  add_to_bag :access_key
end
~~~

The child inherits the parent's accessors,
including those generated by *ActWithBag*,
and can define additional attributes.

`add_to_bag` configures serialization for the model.
Subclasses can call `add_to_bag` to define additional attributes.

Verify serialization and Date handling when using STI.

## Date parameters

Rails submits dates as separate components. Use merge to reconstruct them:

~~~ruby
attributes = Order.merge({}, params.to_unsafe_h)
~~~

Date support is limited and requires additional care.

## YAML security

*ActWithBag* uses `ActiveRecord` YAML serialization:

~~~ruby
serialize :bag, type: Hash, coder: YAML
~~~

Modern Rails may require permitted classes:

~~~ruby
config.active_record.yaml_column_permitted_classes = [Symbol, Time, Date]
~~~

Additional classes may be necessary depending on stored values.

Avoid enabling unrestricted YAML deserialization:

~~~ruby
config.active_record.use_yaml_unsafe_load = true
~~~

This can introduce security risks.

## Limitations

- Bag attributes are not database columns.
- SQL queries, indexes and database constraints cannot directly access them.
- Individual bag attributes have no independent ActiveRecord dirty tracking.
- YAML determines which objects can be stored.
- Boolean and Date attributes require explicit typing.
- Date parameter handling requires merge.
- `delete_from_bag` operates when records are saved.

Changes to individual bag attributes are tracked through the
underlying `bag` column, not as separate ActiveRecord attributes.

Use ordinary database columns for important relational data
and frequently queried attributes.
