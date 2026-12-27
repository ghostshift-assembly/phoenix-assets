defmodule PhoenixAssets.ManifestTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias PhoenixAssets.Manifest

  doctest PhoenixAssets.Manifest

  @manifest %{
    "src/app.ts" => %{
      "file" => "assets/app-AAA.js",
      "isEntry" => true,
      "css" => ["assets/app-CSS.css"],
      "imports" => ["_vendor-BBB.js"]
    },
    "_vendor-BBB.js" => %{
      "file" => "assets/vendor-BBB.js",
      "css" => ["assets/vendor-CSS.css"],
      "imports" => ["_shared-CCC.js"]
    },
    "_shared-CCC.js" => %{"file" => "assets/shared-CCC.js"}
  }

  test "file/2 returns the prefixed hashed file" do
    assert Manifest.file(@manifest, "src/app.ts") == "/assets/app-AAA.js"
  end

  test "css/2 collects entry and transitive import stylesheets in order" do
    assert Manifest.css(@manifest, "src/app.ts") ==
             ["/assets/app-CSS.css", "/assets/vendor-CSS.css"]
  end

  test "imports/2 returns transitive chunk files, excluding the entry's own" do
    assert Manifest.imports(@manifest, "src/app.ts") ==
             ["/assets/vendor-BBB.js", "/assets/shared-CCC.js"]
  end

  test "preload_links/2 returns the transitive import chunk files, in order" do
    assert Manifest.preload_links(@manifest, "src/app.ts") ==
             ["/assets/vendor-BBB.js", "/assets/shared-CCC.js"]
  end

  test "subresource_integrity/2 is empty when no chunk declares a hash" do
    assert Manifest.subresource_integrity(@manifest, "src/app.ts") == %{}
  end

  test "subresource_integrity/2 maps hrefs to hashes across transitive imports" do
    manifest = %{
      "src/app.ts" => %{
        "file" => "assets/app-AAA.js",
        "integrity" => "sha384-APP",
        "imports" => ["_vendor-BBB.js"]
      },
      "_vendor-BBB.js" => %{"file" => "assets/vendor-BBB.js", "integrity" => "sha384-VENDOR"}
    }

    assert Manifest.subresource_integrity(manifest, "src/app.ts") == %{
             "/assets/app-AAA.js" => "sha384-APP",
             "/assets/vendor-BBB.js" => "sha384-VENDOR"
           }
  end

  test "entry!/2 raises for an unknown key" do
    assert_raise KeyError, fn -> Manifest.entry!(@manifest, "nope") end
  end

  test "css/2 raises for an unknown root key, like file/2 and imports/2" do
    assert_raise KeyError, fn -> Manifest.css(@manifest, "nope") end
    assert_raise KeyError, fn -> Manifest.file(@manifest, "nope") end
    assert_raise KeyError, fn -> Manifest.imports(@manifest, "nope") end
  end

  test "load/1 decodes a manifest file" do
    path = Path.join(System.tmp_dir!(), "m_#{System.unique_integer([:positive])}.json")
    File.write!(path, JSON.encode!(@manifest))
    on_exit(fn -> File.rm_rf!(path) end)

    assert {:ok, loaded} = Manifest.load(path)
    assert Manifest.file(loaded, "src/app.ts") == "/assets/app-AAA.js"
  end

  test "load/1 errors for a missing file" do
    assert {:error, _} = Manifest.load("/nonexistent/manifest.json")
  end

  test "load/1 errors on a corrupt manifest file" do
    path = Path.join(System.tmp_dir!(), "m_bad_#{System.unique_integer([:positive])}.json")
    File.write!(path, "{ not valid json")
    on_exit(fn -> File.rm_rf!(path) end)

    assert {:error, _} = Manifest.load(path)
  end

  test "load/1 rejects valid JSON that is not a manifest object" do
    path = Path.join(System.tmp_dir!(), "m_array_#{System.unique_integer([:positive])}.json")
    File.write!(path, "[]")
    on_exit(fn -> File.rm_rf!(path) end)

    assert {:error, {:invalid_manifest, []}} = Manifest.load(path)
  end

  test "css/2 de-duplicates a diamond import graph without looping" do
    diamond = %{
      "src/app.ts" => %{
        "file" => "assets/app.js",
        "css" => ["assets/app.css"],
        "imports" => ["_a.js", "_b.js"]
      },
      "_a.js" => %{
        "file" => "assets/a.js",
        "css" => ["assets/shared.css"],
        "imports" => ["_shared.js"]
      },
      "_b.js" => %{"file" => "assets/b.js", "imports" => ["_shared.js"]},
      "_shared.js" => %{"file" => "assets/shared.js", "css" => ["assets/shared.css"]}
    }

    assert Manifest.css(diamond, "src/app.ts") == ["/assets/app.css", "/assets/shared.css"]

    assert Manifest.imports(diamond, "src/app.ts") == [
             "/assets/a.js",
             "/assets/shared.js",
             "/assets/b.js"
           ]
  end

  test "file/2 leaves already-absolute and CDN URLs unprefixed" do
    manifest = %{
      "root" => %{"file" => "/already/absolute.js"},
      "http" => %{"file" => "http://cdn.example/app.js"},
      "https" => %{"file" => "https://cdn.example/app.js"}
    }

    assert Manifest.file(manifest, "root") == "/already/absolute.js"
    assert Manifest.file(manifest, "http") == "http://cdn.example/app.js"
    assert Manifest.file(manifest, "https") == "https://cdn.example/app.js"
  end

  test "resolve! preserves ordering, deduplicates cycles, and carries CDN integrity" do
    manifest = %{
      "app" => %{"file" => "assets/app.js", "css" => ["a.css"], "imports" => ["vendor", "vendor"]},
      "vendor" => %{
        "file" => "https://cdn.example/vendor.js",
        "css" => ["a.css", "b.css"],
        "imports" => ["app", "missing"],
        "integrity" => "sha384-vendor"
      }
    }

    assert Manifest.resolve!(manifest, "app") == %{
             file: "/assets/app.js",
             css: ["/a.css", "/b.css"],
             imports: ["https://cdn.example/vendor.js"],
             integrity: %{"https://cdn.example/vendor.js" => "sha384-vendor"}
           }

    assert_raise KeyError, fn -> Manifest.resolve!(manifest, "absent") end
  end

  test "names every file once, with and without a leading slash" do
    manifest = %{
      "app" => %{
        "file" => "app.js",
        "css" => ["a.css", "/a.css"],
        "imports" => ["same", "chunk", "slash"]
      },
      "same" => %{"file" => "/app.js"},
      "chunk" => %{"file" => "chunk.js"},
      "slash" => %{"file" => "/chunk.js"}
    }

    assert %{file: "/app.js", css: ["/a.css"], imports: ["/chunk.js"]} =
             Manifest.resolve!(manifest, "app")

    assert Manifest.css(manifest, "app") == ["/a.css"]
    assert Manifest.imports(manifest, "app") == ["/chunk.js"]
  end

  test "rejects malformed chunks and relationship fields at the file boundary" do
    path =
      Path.join(
        System.tmp_dir!(),
        "manifest_validation_#{System.unique_integer([:positive])}.json"
      )

    on_exit(fn -> File.rm!(path) end)

    for chunk <- [
          nil,
          [],
          %{},
          %{"file" => 1},
          %{"file" => ""},
          %{"file" => "app.js", "css" => "app.css"},
          %{"file" => "app.js", "imports" => [nil]},
          %{"file" => "app.js", "integrity" => 1},
          %{"file" => "app.js", "isEntry" => "true"}
        ] do
      File.write!(path, JSON.encode!(%{"app" => chunk}))
      assert {:error, {:invalid_manifest_entry, "app"}} = Manifest.load(path)
    end
  end
end
