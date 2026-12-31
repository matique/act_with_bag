require_relative "benchmark_helper"

bag = BagBenchRecord.new
store = StoreBenchRecord.new
column = ColumnBenchRecord.new

BenchmarkHelpers.run("INDIVIDUAL ASSIGNMENT") do |x|
  x.report("ActWithBag") do
    bag.bag_name = "Alice"
  end

  x.report("ActiveRecord store") do
    store.bag_name = "Alice"
  end

  x.report("ActiveRecord column") do
    column.name = "Alice"
  end
end

BenchmarkHelpers.run("BULK ASSIGNMENT") do |x|
  x.report("ActWithBag") do
    bag.assign_attributes(bag_name: "Alice")
  end

  x.report("ActiveRecord store") do
    store.assign_attributes(bag_name: "Alice")
  end

  x.report("ActiveRecord column") do
    column.assign_attributes(name: "Alice")
  end
end
