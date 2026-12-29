defmodule PhoenixAssets.ManifestGraphTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias PhoenixAssets.Manifest

  test "integrity values must agree for a reachable file, even under another key" do
    entries = %{
      "app" => %{"file" => "app.js", "integrity" => "one", "dynamicImports" => ["alias"]},
      "alias" => %{"file" => "/app.js", "integrity" => "two"}
    }

    assert Manifest.subresource_integrity(entries, "app") == %{"/app.js" => "one"}

    for {key, other} <- [{"app", "alias"}, {"alias", "app"}] do
      conflict = put_in(entries, [key, "imports"], [other])

      assert_raise ArgumentError, ~r/conflicting integrity/, fn ->
        Manifest.resolve!(conflict, key)
      end

      assert_raise ArgumentError, ~r/conflicting integrity/, fn ->
        Manifest.subresource_integrity(conflict, key)
      end
    end
  end

  test "cyclic imports normalize files and styles before deduplication" do
    entries = %{
      "a" => %{
        "file" => "a.js",
        "imports" => ["b", "missing", "c"],
        "css" => ["a.css"],
        "integrity" => "one"
      },
      "b" => %{"file" => "/b.js", "imports" => ["a", "c"], "css" => ["/a.css", "b.css"]},
      "c" => %{
        "file" => "b.js",
        "imports" => ["b"],
        "css" => ["/b.css", "c.css"],
        "integrity" => "two"
      }
    }

    assert Manifest.imports(entries, "a") == ["/b.js"]
    assert Manifest.css(entries, "a") == ["/a.css", "/b.css", "/c.css"]
    assert Manifest.subresource_integrity(entries, "a") == %{"/a.js" => "one", "/b.js" => "two"}
    assert_raise KeyError, fn -> Manifest.css(entries, "missing") end
  end
end
