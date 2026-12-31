require_relative "benchmark_helper"

bag = BagBenchRecord.create!(bag_name: "Alice")
store = StoreBenchRecord.create!(bag_name: "Alice")
column = ColumnBenchRecord.create!(name: "Alice")

BenchmarkHelpers.run("SAVE") do |x|
  x.report("ActWithBag") do
    bag.bag_name = "Bob"
    bag.save!
  end

  x.report("ActiveRecord store") do
    store.bag_name = "Bob"
    store.save!
  end

  x.report("ActiveRecord column") do
    column.name = "Bob"
    column.save!
  end
end

BenchmarkHelpers.run("RELOAD") do |x|
  x.report("ActWithBag") { bag.reload }
  x.report("ActiveRecord store") { store.reload }
  x.report("ActiveRecord column") { column.reload }
end
