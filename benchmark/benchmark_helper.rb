require "active_record"
require "active_support/all"
require "benchmark/ips"
require "memory_profiler"

require_relative "../lib/act_with_bag"

ActiveRecord::Base.establish_connection(
  adapter: "sqlite3",
  database: ":memory:"
)

ActiveRecord::Schema.define do
  create_table :bench_records do |t|
    t.text :bag
    t.text :data

    t.string :name
    t.integer :quantity
    t.boolean :active

    t.timestamps
  end
end

class BagBenchRecord < ActiveRecord::Base
  self.table_name = "bench_records"

  add_to_bag(
    :bag_name,
    quantity: :integer,
    price: :float,
    active: :boolean
  )
end

class StoreBenchRecord < ActiveRecord::Base
  self.table_name = "bench_records"

  store :data, accessors: [:bag_name, :quantity, :price, :active]
end

class ColumnBenchRecord < ActiveRecord::Base
  self.table_name = "bench_records"
end

module BenchmarkHelpers
  def self.run(title, &block)
    puts "\n=== #{title} ==="

    Benchmark.ips do |x|
      x.config(time: 5, warmup: 2)
      block.call(x)
      x.compare!

    end
  end

  def self.memory(title, &block)
    puts "\n=== #{title} ==="

    report = MemoryProfiler.report(&block)
    report.pretty_print
  end
end
