defmodule PhoenixAssets.PackageTest do
  @moduledoc false
  use ExUnit.Case, async: true

  test "the Hex package exports the host DSL formatter configuration" do
    files = Mix.Project.config()[:package][:files]
    assert ".formatter.exs" in files
    {formatter, []} = Code.eval_file(".formatter.exs")
    exported = formatter[:export][:locals_without_parens]

    for declaration <- [
          command: 2,
          field: 2,
          field: 3,
          integration: 2,
          shape: 2,
          topic: 2,
          type: 2
        ] do
      assert declaration in exported
    end
  end

  test "the required quality gate runs registry security audits and warns about findings" do
    {config, []} = Code.eval_file(".check.exs")
    assert config[:tools][:mix_audit][:command] == "node scripts/audit.mjs mix deps.audit"
    assert config[:tools][:hex_audit][:command] == "node scripts/audit.mjs mix hex.audit"
    assert config[:tools][:npm_audit][:command] == "node scripts/audit.mjs pnpm audit --prod"
  end

  test "release runs keep registry security audits blocking" do
    assert File.read!(".github/workflows/release.yml") =~ "full_matrix: true"

    assert File.read!(".github/workflows/ci.yml") =~
             "STRICT_AUDIT: ${{ inputs.full_matrix && '1' || '' }}"
  end

  test "the required quality gate builds documentation without warnings" do
    {config, []} = Code.eval_file(".check.exs")
    assert config[:tools][:ex_doc][:command] == "mix docs --warnings-as-errors"
  end

  test "the Ash upgrade bounds combining-mark input with the configured codepoint policy" do
    assert Application.fetch_env!(:ash, :default_string_length_count) == :codepoints

    assert {:error, _} =
             Ash.Type.String.apply_constraints("a" <> String.duplicate("\u0301", 20),
               max_length: 2
             )

    assert {:ok, "ab"} = Ash.Type.String.apply_constraints("ab", max_length: 2)
  end
end
