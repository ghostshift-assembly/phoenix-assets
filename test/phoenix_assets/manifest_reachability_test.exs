defmodule PhoenixAssets.ManifestReachabilityTest do
  @moduledoc false
  use ExUnit.Case, async: true

  alias PhoenixAssets.Manifest

  defmodule Graph do
    @moduledoc false
    use ExTLA.Spec

    @keys ~w(app vendor extra)
    @base "https://cdn.example"
    constant(:keys)
    variable(:edges)

    init do
      edges = set()
    end

    action :add_import, params: [source: ^keys, target: ^keys] do
      require not MapSet.member?(edges, {source, target})
      edges = MapSet.put(edges, {source, target})
    end

    terminal :complete do
      MapSet.size(edges) == 9
    end

    invariant :served_files do
      matches_paths?(edges)
    end

    defp matches_paths?(edges) do
      for layout <- [:distinct, :alias], order <- [@keys, Enum.reverse(@keys)] do
        files = files(layout)
        manifest = manifest(files, edges, order)

        Enum.all?(@keys, fn root ->
          resolved = Manifest.resolve!(manifest, root, @base)
          expected = reachable(edges, root)

          file = files[root]
          imports = expected |> MapSet.new(&files[&1]) |> MapSet.delete(file)
          styles = MapSet.new(expected, &style/1)
          integrity = Map.new(expected, &{files[&1], hash(files[&1])})

          resolved.file == file and resolved.integrity == integrity and
            exactly_once?(resolved.imports, imports) and exactly_once?(resolved.css, styles)
        end)
      end
      |> Enum.all?()
    end

    # A simple path through three vertices needs at most two edges.
    defp reachable(edges, root) do
      Enum.filter(@keys, fn target ->
        target == root or MapSet.member?(edges, {root, target}) or
          Enum.any?(@keys, fn via ->
            MapSet.member?(edges, {root, via}) and MapSet.member?(edges, {via, target})
          end)
      end)
    end

    defp manifest(files, edges, order) do
      Map.new(@keys, fn key ->
        children = Enum.filter(order, &MapSet.member?(edges, {key, &1}))
        file = if key == "extra", do: files[key], else: key <> ".js"

        {key,
         %{
           "file" => file,
           "css" => ["/" <> key <> ".css", style(key)],
           "integrity" => hash(files[key]),
           "imports" => ["missing" | children],
           "dynamicImports" => @keys
         }}
      end)
    end

    defp files(:distinct), do: Map.new(@keys, &{&1, @base <> "/" <> &1 <> ".js"})
    defp files(:alias), do: Map.put(files(:distinct), "extra", @base <> "/app.js")
    defp hash(url), do: "hash-of-" <> url
    defp style(key), do: @base <> "/" <> key <> ".css"

    defp exactly_once?(actual, expected),
      do: length(actual) == MapSet.size(expected) and MapSet.new(actual) == expected
  end

  test "all directed graphs on three chunks serve precisely the reachable URLs" do
    keys = MapSet.new(~w(app vendor extra))
    result = ExTLA.ModelChecker.run(Graph, %{constants: %{keys: keys}})
    assert %{status: :ok, distinct_states: 512, transitions: 2_304} = result
  end
end
