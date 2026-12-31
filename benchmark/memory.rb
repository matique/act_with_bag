require_relative "benchmark_helper"

BenchmarkHelpers.memory("ActWithBag") do
  10_000.times do
    record = BagBenchRecord.new

    record.bag_name = "Alice"
    record.quantity = 123
    record.active = true

    record.bag_name
  end
end

BenchmarkHelpers.memory("ActiveRecord store") do
  10_000.times do
    record = StoreBenchRecord.new

    record.bag_name = "Alice"
    record.quantity = 123
    record.active = true

    record.bag_name
  end
end

BenchmarkHelpers.memory("ActiveRecord columns") do
  10_000.times do
    record = ColumnBenchRecord.new

    record.name = "Alice"
    record.quantity = 123
    record.active = true

    record.name
  end
end
