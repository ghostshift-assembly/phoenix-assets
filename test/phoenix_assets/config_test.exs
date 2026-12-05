defmodule PhoenixAssets.ConfigTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias PhoenixAssets.Config

  doctest PhoenixAssets.Config

  describe "load!/1" do
    test "applies defaults" do
      config = Config.load!(otp_app: :my_app)

      assert config.otp_app == :my_app
      assert config.asset_root == "assets"
      assert config.static_root == "priv/static"
      assert config.static_assets_path == "/assets"
      assert config.spa_fallback == "index.html"
      assert config.generated_dir == "src/lib/generated"
      assert config.package_manager == :pnpm
      assert config.js_runtime == :node
      assert config.ssr_runtime == :node
    end

    test "captures nested sub-configs" do
      config =
        Config.load!(
          otp_app: :my_app,
          dev: [enabled: true],
          build: [fail_on_missing_entry: true],
          env: [expose: [:app_name]],
          dev_intelligence: [tidewave: true]
        )

      assert config.dev == [enabled: true]
      assert config.build == [fail_on_missing_entry: true]
      assert config.env_expose == [expose: [:app_name]]
      assert config.dev_intelligence == [tidewave: true]
    end

    test "requires otp_app" do
      assert_raise NimbleOptions.ValidationError, fn -> Config.load!([]) end
    end

    test "rejects an invalid package_manager" do
      assert_raise NimbleOptions.ValidationError, fn ->
        Config.load!(otp_app: :my_app, package_manager: :yarn)
      end
    end

    test "accepts a custom root HTML filename for the SPA fallback" do
      assert Config.load!(otp_app: :my_app, spa_fallback: "200.html").spa_fallback ==
               "200.html"
    end

    test "refuses SPA fallback filenames outside the static root" do
      for filename <- [
            "",
            "../index.html",
            "/other/index.html",
            "sub/index.html",
            "C:\\index.html"
          ] do
        assert_raise NimbleOptions.ValidationError, ~r/spa_fallback.*HTML filename/, fn ->
          Config.load!(otp_app: :my_app, spa_fallback: filename)
        end
      end
    end
  end

  test "schema/0 exposes the scalar option schema" do
    schema = Config.schema()

    assert Keyword.get(schema, :otp_app)[:required] == true
    assert Keyword.get(schema, :asset_root)[:default] == "assets"
    assert Keyword.get(schema, :package_manager)[:type] == {:in, [:pnpm, :npm, :bun]}
  end
end
