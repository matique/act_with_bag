require_relative "benchmark_helper"

bag = BagBenchRecord.new
column = ColumnBenchRecord.new

BenchmarkHelpers.run("INTEGER") do |x|
  x.report("ActWithBag") { bag.quantity = "123" }
  x.report("ActiveRecord") { column.quantity = "123" }
end

BenchmarkHelpers.run("FLOAT") do |x|
  x.report("ActWithBag") { bag.price = "12.34" }
end

BenchmarkHelpers.run("BOOLEAN") do |x|
  x.report("ActWithBag") { bag.active = true }
  x.report("ActiveRecord") { column.active = true }
end
