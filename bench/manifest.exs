alias PhoenixAssets.Manifest

# Each chunk points to its successor and back to the root. Repeated
# vendor links and CSS exercise both graph visits and URL deduplication.
inputs =
  for n <- [8, 128, 1_024], into: %{} do
    graph =
      for index <- 0..(n - 1), into: %{} do
        name = Integer.to_string(index)
        next = Integer.to_string(rem(index + 1, n))
        path = "assets/#{name}.js"

        {name,
         %{
           "file" => path,
           "css" => ["style/#{name}.css", "/common.css"],
           "imports" => [next, "0", "1"],
           "integrity" => "value-#{name}"
         }}
      end

    result = Manifest.resolve!(graph, "0", "https://cdn.example")
    true = length(result.imports) == n - 1
    true = length(result.css) == n + 1
    true = map_size(result.integrity) == n
    {"#{n} chunks", graph}
  end

Benchee.run(
  %{
    "local" => &Manifest.resolve!(&1, "0"),
    "CDN" => &Manifest.resolve!(&1, "0", "https://cdn.example")
  },
  inputs: inputs,
  warmup: 1,
  time: 3,
  memory_time: 1
)
