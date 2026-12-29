defmodule PhoenixAssets.Manifest do
  @moduledoc """
  Parses and queries a Vite build manifest.

  Vite identifies chunks by source key. The browser requests files by URL.
  Different keys may serve the same URL and still import different chunks.
  Resolution follows each reachable key once in depth-first order, then
  emits each served URL once per list. It never preloads the entry itself.

  An optional asset base applies to local paths. Absolute HTTP and HTTPS
  URLs keep their original origin. An absent entry raises `KeyError`.
  Missing transitive imports are skipped. Conflicting integrity values
  for the same served file raise `ArgumentError` during resolution.
  """

  alias PhoenixAssets.Telemetry

  @type t :: %{optional(String.t()) => map()}
  @type resolved :: %{
          file: String.t(),
          css: [String.t()],
          imports: [String.t()],
          integrity: %{String.t() => String.t()}
        }

  @doc "Loads and decodes a Vite manifest from `path`."
  @spec load(Path.t()) :: {:ok, t()} | {:error, term()}
  def load(path) do
    with {:ok, raw} <- File.read(path),
         {:ok, manifest} when is_map(manifest) <- JSON.decode(raw),
         :ok <- validate(manifest) do
      Telemetry.execute([:manifest, :load], %{entries: map_size(manifest)}, %{path: path})
      {:ok, manifest}
    else
      {:ok, value} -> {:error, {:invalid_manifest, value}}
      error -> error
    end
  end

  defp validate(manifest) do
    case Enum.find(manifest, fn {_, chunk} -> not valid_chunk?(chunk) end) do
      nil -> :ok
      {key, _} -> {:error, {:invalid_manifest_entry, key}}
    end
  end

  defp valid_chunk?(%{"file" => file} = chunk) when is_binary(file) and file != "" do
    Enum.all?(~w(css imports dynamicImports assets), fn key ->
      value = Map.get(chunk, key, [])
      is_list(value) and Enum.all?(value, &is_binary/1)
    end) and
      Enum.all?(~w(isEntry isDynamicEntry), &is_boolean(Map.get(chunk, &1, false))) and
      Enum.all?(~w(integrity src name), &is_binary(Map.get(chunk, &1, "")))
  end

  defp valid_chunk?(_), do: false

  @doc """
  Resolves the entry, stylesheets, static imports and integrity in one walk.

  The optional asset base is applied before comparing URLs. For example,
  with `"https://cdn.example"` as the base, `"app.js"` and
  `"https://cdn.example/app.js"` refer to the same file.
  """
  @spec resolve!(t(), String.t(), String.t() | nil) :: resolved()
  def resolve!(manifest, key, asset_url \\ nil) do
    _ = entry!(manifest, key)
    base = base_url(asset_url)
    initial = {%{}, [], [], %{}}
    {_, files, styles, integrity} = walk([key], manifest, base, initial)
    [file | imports] = ordered_urls(files)
    %{file: file, css: ordered_urls(styles), imports: imports, integrity: integrity}
  end

  @doc """
  Fetches the raw chunk for `key`, raising `KeyError` if it is absent.

  A missing key also emits `[:phoenix_assets, :manifest, :missing_entry]`, so
  production observability catches requests for entries the build no longer
  produces.
  """
  @spec entry!(t(), String.t()) :: map()
  def entry!(manifest, key) do
    case Map.fetch(manifest, key) do
      {:ok, chunk} ->
        chunk

      :error ->
        Telemetry.execute([:manifest, :missing_entry], %{}, %{entry: key})
        raise KeyError, key: key, term: manifest
    end
  end

  @doc ~S"""
  The hashed output file for `key` (prefixed with `/`).

      iex> manifest = %{"src/app.ts" => %{"file" => "assets/app-Cw3Qz1.js"}}
      iex> PhoenixAssets.Manifest.file(manifest, "src/app.ts")
      "/assets/app-Cw3Qz1.js"
  """
  @spec file(t(), String.t(), String.t() | nil) :: String.t()
  def file(manifest, key, asset_url \\ nil) do
    manifest |> entry!(key) |> Map.fetch!("file") |> href(base_url(asset_url))
  end

  @doc """
  All stylesheet hrefs for `key`, including those of its transitive imports.

  Raises `KeyError` when `key` itself is absent (like `file/2` and
  `imports/2`); transitive imports that are missing from the manifest are
  skipped.

      iex> manifest = %{"src/app.ts" => %{"file" => "assets/app.js", "css" => ["assets/app.css"]}}
      iex> PhoenixAssets.Manifest.css(manifest, "src/app.ts")
      ["/assets/app.css"]
  """
  @spec css(t(), String.t()) :: [String.t()]
  def css(manifest, key), do: resolve!(manifest, key).css

  @doc "Transitively imported chunk files for `key`, excluding its own file."
  @spec imports(t(), String.t()) :: [String.t()]
  def imports(manifest, key), do: resolve!(manifest, key).imports

  @doc "Module preload targets for `key` (its transitively imported chunk files)."
  @spec preload_links(t(), String.t()) :: [String.t()]
  def preload_links(manifest, key), do: imports(manifest, key)

  @doc """
  Subresource-integrity hashes for `key`, keyed by served href.

  Returns a map of `href => integrity` for the entry's own file and its
  transitively imported chunk files, for every chunk that carries an `integrity`
  field. Vite emits that field only when an SRI plugin is configured, so the map
  is empty otherwise -- callers render `integrity`/`crossorigin` only when a hash
  is present.

  Raises `KeyError` when `key` itself is absent (like `file/2`, `css/2`, and
  `imports/2`).

      iex> manifest = %{"src/app.ts" => %{"file" => "assets/app.js", "integrity" => "sha384-abc"}}
      iex> PhoenixAssets.Manifest.subresource_integrity(manifest, "src/app.ts")
      %{"/assets/app.js" => "sha384-abc"}
  """
  @spec subresource_integrity(t(), String.t()) :: %{String.t() => String.t()}
  def subresource_integrity(manifest, key), do: resolve!(manifest, key).integrity

  # Prepend the children to a work list so that long import chains
  # preserve depth-first order without keeping earlier states alive.
  defp walk([], _, _, state), do: state

  defp walk([key | rest], manifest, base, {visited, _, _, _} = state)
       when is_map_key(visited, key) or not is_map_key(manifest, key),
       do: walk(rest, manifest, base, state)

  defp walk([key | rest], manifest, base, {visited, files, styles, integrity}) do
    chunk = Map.fetch!(manifest, key)
    file = href(Map.fetch!(chunk, "file"), base)
    styles = Enum.reduce(Map.get(chunk, "css", []), styles, &[href(&1, base) | &2])
    integrity = put_integrity(integrity, file, Map.get(chunk, "integrity"))
    state = {Map.put(visited, key, true), [file | files], styles, integrity}
    walk(Map.get(chunk, "imports", []) ++ rest, manifest, base, state)
  end

  defp put_integrity(integrity, _, nil), do: integrity

  defp put_integrity(integrity, file, hash) do
    case integrity do
      %{^file => ^hash} -> integrity
      %{^file => _} -> raise ArgumentError, "conflicting integrity values for #{inspect(file)}"
      _ -> Map.put(integrity, file, hash)
    end
  end

  defp ordered_urls(reversed), do: reversed |> Enum.reverse() |> Enum.uniq()

  defp base_url(nil), do: ""
  defp base_url(base), do: String.trim_trailing(base, "/")

  defp href("http://" <> _ = url, _), do: url
  defp href("https://" <> _ = url, _), do: url
  defp href("/" <> _ = path, ""), do: path
  defp href(path, ""), do: "/" <> path
  defp href("/" <> _ = path, base), do: IO.iodata_to_binary([base, path])
  defp href(path, base), do: IO.iodata_to_binary([base, ?/, path])
end
