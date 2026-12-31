require_relative "benchmark_helper"
require "memory_profiler"

ITERATIONS = 10_000

OPERATIONS = {
  "changed?" => :changed?,
  "changes" => :changes,
  "changed_attributes" => :changed_attributes,
  "will_save_change_to_attribute?" => :will_save_change_to_attribute?
}

def build_records
  bag = BagBenchRecord.new
  store = StoreBenchRecord.new
  column = ColumnBenchRecord.new

  bag.bag_name = "Alice"
  store.bag_name = "Alice"
  column.name = "Alice"

  bag.bag_name = "Bob"
  store.bag_name = "Bob"
  column.name = "Bob"

  {
    "ActWithBag" => [bag, :bag_name],
    "ActiveRecord store" => [store, :bag_name],
    "ActiveRecord column" => [column, :name]
  }
end

OPERATIONS.each do |operation, method|
  puts "\n=== #{operation.upcase} ==="

  build_records.each do |implementation, (record, attribute)|
    puts "\n--- #{implementation} ---"

    report = MemoryProfiler.report do
      ITERATIONS.times do
        if method == :will_save_change_to_attribute?
          record.public_send(method, attribute)
        else
          record.public_send(method)
        end
      end
    end

    puts "Allocated: #{report.total_allocated_memsize} bytes"
    puts "Objects:   #{report.total_allocated}"

    puts "Per call:"
    puts "  Bytes:   #{report.total_allocated_memsize / ITERATIONS.to_f}"
    puts "  Objects: #{report.total_allocated / ITERATIONS.to_f}"
  end
end
