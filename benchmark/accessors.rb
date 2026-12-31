require_relative "benchmark_helper"

bag = BagBenchRecord.new
store = StoreBenchRecord.new
column = ColumnBenchRecord.new

bag.bag_name = "Alice"
store.bag_name = "Alice"
column.name = "Alice"

BenchmarkHelpers.run("GETTERS") do |x|
  x.report("ActWithBag") { bag.bag_name }
  x.report("ActiveRecord store") { store.bag_name }
  x.report("ActiveRecord column") { column.name }
end

BenchmarkHelpers.run("SETTERS") do |x|
  x.report("ActWithBag") { bag.bag_name = "Alice" }
  x.report("ActiveRecord store") { store.bag_name = "Alice" }
  x.report("ActiveRecord column") { column.name = "Alice" }
end

BenchmarkHelpers.run("GETTER + SETTER") do |x|
  x.report("ActWithBag") do
    bag.bag_name = "Bob"
    bag.bag_name
  end

  x.report("ActiveRecord store") do
    store.bag_name = "Bob"
    store.bag_name
  end

  x.report("ActiveRecord column") do
    column.name = "Bob"
    column.name
  end
end
