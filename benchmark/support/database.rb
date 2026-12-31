require "active_record"
require "sqlite3"
require "benchmark/ips"
require "act_with_bag"

ActiveRecord::Base.establish_connection(
  adapter: "sqlite3",
  database: ":memory:"
)

ActiveRecord::Schema.define do
  create_table :bench_records do |t|
    t.text :data

    t.string :name
    t.integer :age
    t.boolean :active
    t.float :score

    t.timestamps
  end
end
