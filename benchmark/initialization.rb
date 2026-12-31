require_relative "benchmark_helper"

BenchmarkHelpers.run("INITIALIZATION") do |x|
  x.report("ActWithBag") do
    BagBenchRecord.new
  end

  x.report("ActiveRecord store") do
    StoreBenchRecord.new
  end

  x.report("ActiveRecord column") do
    ColumnBenchRecord.new
  end
end

attributes = {
  bag_name: "Alice"
}

BenchmarkHelpers.run("INITIALIZATION WITH ATTRIBUTES") do |x|
  x.report("ActWithBag") do
    BagBenchRecord.new(attributes)
  end

  x.report("ActiveRecord store") do
    StoreBenchRecord.new(attributes)
  end

  x.report("ActiveRecord column") do
    ColumnBenchRecord.new(name: "Alice")
  end
end
