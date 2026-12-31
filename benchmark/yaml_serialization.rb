require "yaml"

ITERATIONS = 10_000

DATA = {
  name: "Alice",
  age: 30,
  active: true,
  email: "alice@example.com"
}.freeze

YAML_DATA = YAML.dump(DATA).freeze

def measure_allocations(label)
  GC.start

  before = GC.stat(:total_allocated_objects)
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  ITERATIONS.times do
    yield
  end

  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  allocated = GC.stat(:total_allocated_objects) - before

  puts "\n#{label}"
  puts "  Allocations: #{allocated}"
  puts "  Per call:    #{(allocated.to_f / ITERATIONS).round(2)}"
  puts "  Time:        #{elapsed.round(4)} seconds"
end

puts "\n=== YAML SERIALIZATION BENCHMARK ==="
puts "Ruby: #{RUBY_DESCRIPTION}"
puts "Iterations: #{ITERATIONS}"

measure_allocations("YAML.dump") do
  YAML.dump(DATA)
end

measure_allocations("YAML.load") do
  YAML.load(YAML_DATA)
end

measure_allocations("YAML roundtrip") do
  YAML.load(YAML.dump(DATA))
end
