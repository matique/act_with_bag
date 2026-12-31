require_relative "benchmark_helper"
require "json"

PAYLOADS = {
  1 => { name: "Alice" },
  10 => (1..10).to_h { |i| ["field_#{i}", "value_#{i}"] },
  50 => (1..50).to_h { |i| ["field_#{i}", "value_#{i}"] },
  100 => (1..100).to_h { |i| ["field_#{i}", "value_#{i}"] }
}.freeze

PAYLOADS.each do |size, payload|
  json = JSON.generate(payload)

  BenchmarkHelpers.run("JSON SERIALIZATION: #{size} attributes") do |x|
    x.report("JSON generate") do
      JSON.generate(payload)
    end

    x.report("JSON parse") do
      JSON.parse(json)
    end

    x.report("JSON roundtrip") do
      JSON.parse(JSON.generate(payload))
    end
  end
end

BenchmarkHelpers.run("ACTIVERECORD STORE SERIALIZATION") do |x|
  store = StoreBenchRecord.new

  x.report("Store assignment") do
    store.bag_name = "Alice"
  end

  x.report("Store read") do
    store.bag_name
  end
end
