require_relative "benchmark_helper"

bag = BagBenchRecord.new
store = StoreBenchRecord.new
column = ColumnBenchRecord.new

bag.bag_name = "Alice"
store.bag_name = "Alice"
column.name = "Alice"

BenchmarkHelpers.run("CHANGED?") do |x|
  x.report("ActWithBag") { bag.changed? }
  x.report("ActiveRecord store") { store.changed? }
  x.report("ActiveRecord column") { column.changed? }
end

BenchmarkHelpers.run("CHANGES") do |x|
  x.report("ActWithBag") { bag.changes }
  x.report("ActiveRecord store") { store.changes }
  x.report("ActiveRecord column") { column.changes }
end

BenchmarkHelpers.run("CHANGED ATTRIBUTES") do |x|
  x.report("ActWithBag") { bag.changed_attributes }
  x.report("ActiveRecord store") { store.changed_attributes }
  x.report("ActiveRecord column") { column.changed_attributes }
end

BenchmarkHelpers.run("CHANGE DETECTION") do |x|
  x.report("ActWithBag") do
    bag.will_save_change_to_attribute?("bag_name")
  end

  x.report("ActiveRecord store") do
    store.will_save_change_to_attribute?("bag_name")
  end

  x.report("ActiveRecord column") do
    column.will_save_change_to_attribute?("name")
  end
end
