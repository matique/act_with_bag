require_relative "benchmark_helper"

def build_model(size)
  Class.new(ActiveRecord::Base) do
    self.table_name = "bench_records"

    add_to_bag(
      *size.times.map { |i| :"field_#{i}" }
    )
  end
end

models = [1, 10, 100, 1000].to_h do |size|
  [size, build_model(size)]
end

records = models.transform_values(&:new)

records.each do |size, record|
  record.public_send("field_#{size / 2}=", "Alice")
end

BenchmarkHelpers.run("BAG SIZE") do |x|
  records.each do |size, record|
    field = :"field_#{size / 2}"

    x.report("#{size} accessors") do
      record.public_send(field)
    end
  end
end
